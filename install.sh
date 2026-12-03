#!/usr/bin/env bash
# Fresh-machine installer for this flake. Run on the target machine:
#   sudo curl -o /tmp/install.sh https://raw.githubusercontent.com/misaid/nixos/main/install.sh
#   sudo bash /tmp/install.sh [hostname] [username]
# With no arguments it asks (host list, username, confirmation) using gum
# (Charm), which it bootstraps through nix-shell. Pass both arguments, or run
# without a TTY, for a fully non-interactive install.
#
# This only bootstraps. Dotfiles, Flatpaks, nvim/tmux/zsh and secrets are all
# declarative and applied by the rebuild itself (Flatpaks install afterwards
# via a systemd service and need network).
# Branch: main by default; override with NIXOS_BRANCH=<branch>.
# Flatpak groups: asked interactively, or FLATPAK_GROUPS=essentials,extras|none.
set -euo pipefail

REPO="https://github.com/misaid/nixos"
BRANCH="${NIXOS_BRANCH:-main}"
DEST="/etc/nixos"

if [ "$EUID" -ne 0 ]; then exec sudo bash "$0" "$@"; fi

# Bootstrap gum + git only if either is missing; the guard prevents re-exec loops.
if [ -z "${NIXOS_INSTALL_BOOTSTRAPPED:-}" ] && ! { command -v gum >/dev/null && command -v git >/dev/null; }; then
  export NIXOS_INSTALL_BOOTSTRAPPED=1
  args=""
  for a in "$@"; do args+=" $(printf '%q' "$a")"; done
  exec nix-shell -p gum git --run "bash $(printf '%q' "$0")$args"
fi

INTERACTIVE=0
[ -t 0 ] && [ -t 1 ] && INTERACTIVE=1

# Theme (Catppuccin-ish). Exported so every gum subcommand picks it up.
export GUM_CHOOSE_CURSOR_FOREGROUND="212" GUM_CHOOSE_SELECTED_FOREGROUND="212"
export GUM_CONFIRM_SELECTED_BACKGROUND="212"
export GUM_INPUT_CURSOR_FOREGROUND="212" GUM_INPUT_PROMPT_FOREGROUND="212"
export GUM_SPIN_SPINNER_FOREGROUND="212"

step() { gum style --foreground 212 --bold "▸ $*"; }
ok() { gum style --foreground 114 "  ✓ $*"; }
info() { gum style --foreground 245 "  $*"; }
die() {
  gum style --foreground 203 --bold "  ✗ $*" >&2
  exit 1
}
# Run a short command behind a spinner; show its output only if it fails.
spin() {
  local title="$1"
  shift
  local log
  log=$(mktemp)
  if [ "$INTERACTIVE" = 1 ]; then
    # shellcheck disable=SC2016
    gum spin --spinner dot --title "$title" -- bash -c '"$@" >"$0" 2>&1' "$log" "$@" || {
      cat "$log" >&2
      die "$title failed"
    }
  else
    "$@" >"$log" 2>&1 || {
      cat "$log" >&2
      die "$title failed"
    }
  fi
  ok "$title"
}

gum style --border rounded --border-foreground 212 --padding "1 3" --margin "1 0" \
  "$(gum style --bold --foreground 212 'NixOS install')" \
  "$(gum style --foreground 245 "$REPO ($BRANCH)")"

# 0. UEFI required (the shared base uses systemd-boot).
[ -d /sys/firmware/efi ] || die "Booted in BIOS mode. Enable UEFI firmware and reboot."
ok "UEFI firmware detected"

# 1. Back up the stock config (holds the generated hardware-configuration.nix).
if [ -d "$DEST" ] && [ ! -e "$DEST/.git" ]; then
  mv "$DEST" /etc/nixos.bak
  ok "Backed up stock config to /etc/nixos.bak"
fi

# 2. Clone.
if [ ! -e "$DEST/.git" ]; then
  spin "Cloning $REPO" git clone -b "$BRANCH" "$REPO" "$DEST"
fi
cd "$DEST"

# 3. Pick the host from the real host directories.
mapfile -t AVAILABLE < <(find hosts -maxdepth 2 -name configuration.nix -printf '%h\n' | sed 's|^hosts/||' | grep -vx common | sort)
HOST="${1:-}"
if [ -z "$HOST" ]; then
  [ "$INTERACTIVE" = 1 ] || die "usage: install.sh <hostname> [username]  (hosts: ${AVAILABLE[*]})"
  step "Which machine is this?"
  HOST=$(gum choose --header "Host" "${AVAILABLE[@]}")
fi
[ -f "hosts/$HOST/configuration.nix" ] || die "Unknown host '$HOST'. Available: ${AVAILABLE[*]}"
ok "Host: $HOST"

# 4. Username must match the flake's hosts table (and the installer user).
FLAKE_USER=$(sed -n "/^ *$HOST *= *{/,/};/s/.*username *= *\"\([^\"]*\)\".*/\1/p" flake.nix | head -n1)
USERNAME="${2:-${FLAKE_USER:-nixmo}}"
if [ -z "${2:-}" ] && [ "$INTERACTIVE" = 1 ]; then
  step "Username (must match the flake and the user you created in the installer)"
  USERNAME=$(gum input --value "$USERNAME" --placeholder "username")
fi
[ -n "$USERNAME" ] || die "Empty username."
if [ -n "$FLAKE_USER" ] && [ "$USERNAME" != "$FLAKE_USER" ]; then
  gum style --foreground 214 "  ! flake.nix says '$FLAKE_USER' for $HOST but you chose '$USERNAME'."
  gum style --foreground 214 "    Edit the hosts table in flake.nix first, or Home Manager will target a different user."
  if [ "$INTERACTIVE" = 1 ]; then
    gum confirm "Continue anyway?" || exit 1
  fi
fi
ok "User: $USERNAME"

# 5. This machine's hardware config (gitignored: UUIDs differ per install).
HW="hosts/$HOST/hardware-configuration.nix"
if [ -s "$HW" ] && [ "${REGEN_HW:-0}" != 1 ]; then
  info "Keeping existing $HW (REGEN_HW=1 to regenerate)."
else
  nixos-generate-config --show-hardware-config >"$HW"
  ok "Generated $HW"
fi

# 6. Sanity check: the ESP must be mounted at /boot.
grep -q 'fileSystems."/boot"' "$HW" || die "No /boot ESP in the hardware config — reinstall with UEFI enabled."

# 7. Stage it so the flake can see it. Flakes only evaluate git-tracked
#    files — but NEVER commit this file (it would publish your disk UUIDs).
git add -f "$HW"

# 7b. Flatpak apps: yes/no, then which groups. The choice is stored per host in
#     a gitignored file that flatpak.nix reads (staged like the hardware config).
#     Non-interactive: FLATPAK_GROUPS="essentials,extras" or "none"; default all.
FP="hosts/$HOST/flatpak-groups.nix"
if [ -s "$FP" ] && [ -z "${FLATPAK_GROUPS:-}" ]; then
  info "Keeping existing $FP (set FLATPAK_GROUPS to change it)."
else
  CHOSEN="${FLATPAK_GROUPS:-essentials,extras}"
  if [ -z "${FLATPAK_GROUPS:-}" ] && [ "$INTERACTIVE" = 1 ]; then
    step "Install Flatpak apps?"
    if gum confirm "Install Flatpak apps?"; then
      step "Which groups? (space to select, enter to confirm)"
      CHOSEN=$(gum choose --no-limit --header "Groups" \
        --selected "essentials,extras" \
        "essentials" "extras" | paste -sd, -) || CHOSEN=""
    else
      CHOSEN="none"
    fi
  fi
  [ -n "$CHOSEN" ] || CHOSEN="none"
  [ "$CHOSEN" = none ] && CHOSEN=""
  {
    printf '[ '
    IFS=, read -ra GS <<<"$CHOSEN"
    for g in "${GS[@]}"; do
      case "$g" in essentials | extras) printf '"%s" ' "$g" ;; *) die "Unknown Flatpak group '$g' (essentials, extras, none)." ;; esac
    done
    printf ']\n'
  } >"$FP"
  ok "Flatpaks: ${CHOSEN:-none}"
fi
git add -f "$FP"

# 8. Confirm, then build and switch.
if [ "$INTERACTIVE" = 1 ]; then
  gum style --margin "1 0" --foreground 245 "About to run: nixos-rebuild switch --flake $DEST#$HOST"
  gum confirm "Build and switch now?" || {
    info "Aborted. Nothing was switched."
    exit 0
  }
fi
step "Building $HOST (this takes a while; output below)"
nixos-rebuild switch --flake "$DEST#$HOST" || die "nixos-rebuild failed. Fix the error above and re-run."
ok "System switched"

# 9. Login password — only if the user has none yet. A password set in the
#    graphical installer survives the rebuild (mutableUsers keeps /etc/shadow).
if passwd --status "$USERNAME" 2>/dev/null | grep -q " P "; then
  ok "User $USERNAME already has a password — keeping it."
else
  step "Set a login password for $USERNAME"
  passwd "$USERNAME"
fi

gum style --border double --border-foreground 114 --padding "1 3" --margin "1 0" \
  "$(gum style --bold --foreground 114 'Done')" \
  "Reboot and pick the newest generation." \
  "Remove /etc/nixos.bak when you're happy." \
  "Flatpaks install in the background:" \
  "  journalctl -u flatpak-managed-install"
