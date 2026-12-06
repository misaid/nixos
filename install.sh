#!/usr/bin/env bash
# Fresh-machine installer for this flake. Run on the target machine:
#   curl -fsSL -o /tmp/install.sh https://nix.msaid.dev
#   sudo bash /tmp/install.sh [hostname] [username]
# That tracks main. To install an exact, reviewable revision instead, fetch
# this script from the same tag or commit, check it, and pin the config to it:
#   curl -fsSL -o /tmp/install.sh https://raw.githubusercontent.com/misaid/nixos/<rev>/install.sh
#   sha256sum /tmp/install.sh        # compare with a checksum you trust
#   sudo NIXOS_REV=<rev> bash /tmp/install.sh <hostname> <username>
# With no arguments it asks (host, username, Flatpak groups, confirmation) using
# gum (Charm), which it bootstraps through nix-shell together with git and
# nix-output-monitor. Pass both arguments, or run without a TTY, for a fully
# non-interactive install.
#
# This only bootstraps. Dotfiles, Flatpaks, nvim/tmux/zsh and secrets are all
# declarative and applied by the rebuild itself (Flatpaks install afterwards
# via a systemd service and need network).
# Branch: main by default; override with NIXOS_BRANCH=<branch>.
# Revision: NIXOS_REV=<tag|commit> checks that out (detached) after the clone
# and refuses to continue if an existing checkout is at a different commit.
# The installed commit is always shown in the review step.
# Flatpak groups: asked interactively, or FLATPAK_GROUPS=essentials,extras|none.
# Regenerate an existing hardware config with REGEN_HW=1.
# Disk setup (no GUI installer), for the live ISO:
#   sudo bash install.sh --disk [hostname] [username]
#   Wipes the chosen whole disk, creates a 5 GiB vfat ESP at /boot and a LUKS2
#   container with ext4 filling the rest, then installs a small stock NixOS and
#   puts this repo (with the host, username, Flatpak and Secure Boot choices
#   already set) in /etc/nixos. The flake is built on first boot, where the live
#   ISO's RAM limit no longer applies. The passphrase is read with gum, so it is
#   never echoed, in argv or in the environment. DISK=/dev/sdX skips the disk
#   chooser; the passphrase and root password still need a terminal.
# Secure Boot (lanzaboote), two modes:
#   install (default): asks "Enable Secure Boot?" (or SECURE_BOOT=1|0) and, when
#     the firmware is already in Setup Mode, turns it on without asking. The
#     choice is stored in hosts/<host>/secure-boot.nix. sbctl is fetched and the
#     signing keys created before the build; the keys are enrolled after it.
#   secureboot: sudo bash install.sh secureboot [hostname] sets Secure Boot up on
#     an already installed machine: fetch sbctl, check the firmware is in Setup
#     Mode, create keys, switch to the signed boot chain, enroll the keys.
set -euo pipefail

REPO="https://github.com/misaid/nixos"
BRANCH="${NIXOS_BRANCH:-main}"
REV="${NIXOS_REV:-}"
DEST="/etc/nixos"

if [ "$EUID" -ne 0 ]; then
  exec sudo --preserve-env=NIXOS_BRANCH,NIXOS_REV,FLATPAK_GROUPS,REGEN_HW,SECURE_BOOT,DISK bash "$0" "$@"
fi

# Bootstrap gum + git only if either is missing; the guard prevents re-exec loops.
# nix-output-monitor (nom) rides along for a nicer build view but stays optional.
if [ -z "${NIXOS_INSTALL_BOOTSTRAPPED:-}" ] && ! { command -v gum >/dev/null && command -v git >/dev/null; }; then
  export NIXOS_INSTALL_BOOTSTRAPPED=1
  args=""
  for a in "$@"; do args+=" $(printf '%q' "$a")"; done
  exec nix-shell -p gum git nix-output-monitor --run "bash $(printf '%q' "$0")$args"
fi

INTERACTIVE=0
[ -t 0 ] && [ -t 1 ] && INTERACTIVE=1
# gum drops colour when its output is captured with $(...); force it on a terminal.
[ "$INTERACTIVE" = 1 ] && export CLICOLOR_FORCE=1

# NixOS brand blues (light, deep). Exported so every gum subcommand picks them up.
LIGHT="#7EBAE4"
DEEP="#5277C3"
export GUM_CHOOSE_CURSOR_FOREGROUND="$LIGHT" GUM_CHOOSE_SELECTED_FOREGROUND="$LIGHT"
export GUM_CHOOSE_HEADER_FOREGROUND="$DEEP"
export GUM_CONFIRM_SELECTED_BACKGROUND="$DEEP" GUM_CONFIRM_SELECTED_FOREGROUND="#FFFFFF"
export GUM_INPUT_CURSOR_FOREGROUND="$LIGHT" GUM_INPUT_PROMPT_FOREGROUND="$LIGHT"
export GUM_SPIN_SPINNER_FOREGROUND="$LIGHT"

# `install.sh secureboot [hostname]` is a separate, shorter mode; `--disk`
# partitions and installs from the live ISO instead of the GUI installer.
MODE=install
case "${1:-}" in
  secureboot | --secureboot)
    MODE=secureboot
    shift
    ;;
  disk | --disk)
    MODE=disk
    shift
    ;;
esac

# Disk mode runs on the live ISO: clone into tmpfs (the ISO's /etc/nixos is
# stock and is replaced later), and hand the repo to the new system at the end.
if [ "$MODE" = disk ]; then
  DEST="/run/nixos-install/repo"
fi

STEP=0
TOTAL=8
case "$MODE" in
  secureboot) TOTAL=5 ;;
  disk) TOTAL=9 ;;
esac
START=$SECONDS

phase() {
  STEP=$((STEP + 1))
  printf '\n'
  gum style --foreground "$LIGHT" --bold "[$STEP/$TOTAL] $*"
}
ask() { gum style --foreground "$DEEP" --bold "  ? $*"; }
ok() { gum style --foreground 114 "  ✓ $*"; }
info() { gum style --foreground 245 "  $*"; }
warn() { gum style --foreground 214 "  ! $*"; }
die() {
  gum style --foreground 203 --bold "  ✗ $*" >&2
  exit 1
}
# Set once the new system is live: an interrupt after that point must not claim
# "nothing was switched" (the only thing left undone is the login password).
SWITCHED=0
on_interrupt() {
  printf "\n"
  if [ "$MODE" = secureboot ]; then
    warn "Interrupted. Safe to re-run: sudo bash install.sh secureboot"
  elif [ "$MODE" = disk ]; then
    if [ "$SWITCHED" = 1 ]; then
      warn "Interrupted after NixOS was installed. The disk is written; reboot and continue."
    else
      warn "Interrupted. The disk may be partly set up; re-run: sudo bash install.sh --disk"
    fi
  elif [ "$SWITCHED" = 1 ]; then
    warn "Interrupted after the switch. Set a password before rebooting: sudo passwd $USERNAME"
  else
    warn "Interrupted. Nothing was switched."
  fi
  exit 130
}
trap on_interrupt INT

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

# Device node for partition N of whole disk $1. Disks whose name ends in a
# digit (nvme0n1, mmcblk0) insert a `p`; SATA/virtio (/dev/sda, /dev/vda) do not.
part_path() {
  case "$1" in
    *[0-9]) printf '%sp%s\n' "$1" "$2" ;;
    *) printf '%s%s\n' "$1" "$2" ;;
  esac
}

# True when this disk is (or backs) the live medium or the running system,
# so it must not be offered.
disk_is_live() {
  local mp
  while IFS= read -r mp; do
    case "$mp" in
      / | /boot | /boot/* | /home | /home/* | /iso | /run/iso | /nix/* | /mnt | /mnt/*) return 0 ;;
    esac
  done < <(lsblk -nro MOUNTPOINTS "$1" 2>/dev/null)
  return 1
}

# Whole disks that can be erased, one per line, live medium excluded. The first
# field is always the device path.
list_disks() {
  local dev
  while IFS= read -r dev; do
    [ -b "$dev" ] || continue
    # zram and loop devices are disks to lsblk but cannot hold an install.
    case "${dev##*/}" in zram* | loop* | ram* | sr*) continue ;; esac
    [ "$(lsblk -dno TYPE "$dev" 2>/dev/null)" = disk ] || continue
    disk_is_live "$dev" && continue
    lsblk -dpno NAME,SIZE,MODEL "$dev" 2>/dev/null | sed 's/  */  /g'
  done < <(lsblk -dpno NAME 2>/dev/null)
}

# sbctl: from PATH when already installed, else built from the nixpkgs this
# flake pins (needs network). Flake form, so it works on a fresh ISO where
# NIX_PATH has no nixpkgs; the feature flags are explicit for the same reason.
SBCTL=""
get_sbctl() {
  local out
  SBCTL=$(command -v sbctl || true)
  [ -n "$SBCTL" ] && return 0
  out=$(nix --extra-experimental-features 'nix-command flakes' build \
    --no-link --print-out-paths --inputs-from "$DEST" nixpkgs#sbctl) \
    || die "Could not get sbctl."
  SBCTL="$out/bin/sbctl"
}

# Print sbctl's view of the firmware, e.g.
#   Setup Mode:     ✓ Disabled
#   Secure Boot:    ✓ Enabled
show_sb_status() { "$SBCTL" status 2>&1 | sed 's/^/    /' || true; }

# True when the firmware is in Setup Mode (no platform key: keys can be enrolled).
# Needs sbctl, hence get_sbctl first.
in_setup_mode() { "$SBCTL" status 2>/dev/null | grep -Eq '^Setup Mode:.*Enabled'; }

# lanzaboote signs with these keys while switching, so they must exist first.
create_keys() {
  if [ ! -f /var/lib/sbctl/keys/db/db.pem ]; then
    spin "Creating Secure Boot keys" "$SBCTL" create-keys
    info "Back up /var/lib/sbctl; losing it means re-enrolling."
  fi
}

# Enroll the keys, keeping Microsoft's. Only possible in Setup Mode; firmware
# Secure Boot is still off at this point, so it cannot lock you out. Sets SB_STEP.
SB_STEP=""
enroll_keys() {
  if "$SBCTL" enroll-keys --microsoft >/dev/null 2>&1; then
    ok "Secure Boot keys enrolled (Microsoft keys kept)"
    SB_STEP="Enable Secure Boot in the firmware menu, then check: bootctl status"
  else
    warn "Keys not enrolled: the firmware is not in Setup Mode, or they already are."
    SB_STEP="Put the firmware in Setup Mode, then: sudo bash install.sh secureboot"
  fi
}

# nom (nix-output-monitor) draws the build tree when it is available and we have
# a terminal; otherwise plain nixos-rebuild output.
build_switch() {
  local build=(nixos-rebuild switch --flake "$DEST#$HOST")
  if [ "$INTERACTIVE" = 1 ] && command -v nom >/dev/null 2>&1; then
    # nom prints the text of every download (type 100) activity as a line. Raising
    # its verbosity level past nom's cutoff hides those lines but keeps the
    # Downloads panel counting them.
    "${build[@]}" --log-format internal-json |&
      sed -u '/"type":100/s/"level":3/"level":7/' | nom --json ||
      die "nixos-rebuild failed. Fix the error above and re-run."
  else
    "${build[@]}" || die "nixos-rebuild failed. Fix the error above and re-run."
  fi
}

# Linear blend LIGHT -> DEEP, row i of n.
gradient() {
  local i=$1 n=$2
  printf '#%02X%02X%02X' \
    $((0x7E + (0x52 - 0x7E) * i / (n - 1))) \
    $((0xBA + (0x77 - 0xBA) * i / (n - 1))) \
    $((0xE4 + (0xC3 - 0xE4) * i / (n - 1)))
}

banner() {
  local text
  text="$(gum style --bold --foreground "$LIGHT" 'NixOS')
$(gum style --foreground 245 'installer')

$(gum style --foreground "$DEEP" "$REPO")
$(gum style --foreground 245 "branch $BRANCH")"
  # The Linux virtual console has no braille glyphs; skip the art there.
  if [ "${TERM:-}" = linux ] || ! locale charmap 2>/dev/null | grep -qi 'utf-\?8'; then
    gum style --border rounded --border-foreground "$DEEP" --padding "1 3" --margin "1 0" "$text"
    return
  fi
  local art="" line i=0 rows=12
  while IFS= read -r line; do
    art+="$(gum style --foreground "$(gradient "$i" "$rows")" "$line")"$'\n'
    i=$((i + 1))
  done <<'SNOWFLAKE'
⠀⠀⠀⠀⠀⠀⢴⣿⣿⡄⠀⠀⠀⢻⣿⣿⣄⠀⢠⣾⣿⡆⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠈⢻⣿⣿⣄⠀⠀⠀⠻⣿⣿⣦⣿⣿⡟⠁⠀⠀⠀⠀⠀⠀
⠀⠀⠀⢀⣶⣶⣶⣶⣿⣿⣿⣶⣶⣶⣶⡽⣿⣿⣿⠟⠀⠀⠀⣠⡀⠀⠀⠀
⠀⠀⠀⠚⠛⠛⠛⢛⣛⣛⣛⠛⠛⠛⠛⠛⠚⣿⣿⣧⡀⠀⣰⣿⣷⡄⠀⠀
⠀⠀⠀⠀⠀⠀⢀⣾⣿⡿⠃⠀⠀⠀⠀⠀⠀⠘⢿⣿⡷⣴⣿⣿⠏⠀⠀⠀
⣠⣶⣶⣶⣶⣶⣿⣿⡿⠁⠀⠀⠀⠀⠀⠀⠀⠀⠈⢿⣽⣿⣿⣿⣶⣶⣶⣆
⠙⠿⠿⠿⣿⣿⣿⣟⣷⡀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣾⣿⣿⠿⠿⠿⠿⠿⠏
⠀⠀⠀⣰⣿⣿⠟⢾⣿⣷⡄⠀⠀⠀⠀⠀⠀⢠⣾⣿⡿⠁⠀⠀⠀⠀⠀⠀
⠀⠀⠘⢿⣿⠏⠀⠈⢿⣿⣿⣤⣤⣤⣤⣤⣤⣭⣭⣭⣥⣤⣤⣤⡤⠀⠀⠀
⠀⠀⠀⠈⠃⠀⠀⠀⣼⣿⣿⣿⣞⠿⠿⠿⠿⣿⣿⣿⠿⠿⠿⠿⠁⠀⠀⠀
⠀⠀⠀⠀⠀⠀⢀⣼⣿⣿⠻⣿⣿⣦⠀⠀⠀⠙⣿⣿⣧⡀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠺⣿⣿⠃⠀⠹⣿⣿⣧⡀⠀⠀⠘⢿⣿⠇⠀⠀⠀⠀⠀⠀
SNOWFLAKE
  gum join --horizontal --align center \
    "${art%$'\n'}" \
    "$(gum style --padding "0 3" "$text")"
}

if [ "$INTERACTIVE" = 1 ]; then
  clear
  gum style --margin "1 2" "$(banner)"
else
  gum style --bold --foreground "$LIGHT" "NixOS installer  ($REPO, branch $BRANCH)"
fi

if [ "$MODE" = secureboot ]; then
  phase "Checking this machine"
  [ -d /sys/firmware/efi ] || die "Booted in BIOS mode. Secure Boot needs UEFI."
  [ -e "$DEST/.git" ] || die "No config in $DEST. Run the installer first (without 'secureboot')."
  cd "$DEST"
  HOST="${1:-$(hostname)}"
  [ -f "hosts/$HOST/configuration.nix" ] || die "Unknown host '$HOST'. Pass it: install.sh secureboot <hostname>"
  [ -f "hosts/$HOST/hardware-configuration.nix" ] || die "hosts/$HOST/hardware-configuration.nix is missing; run the installer first."
  ok "Host: $HOST"

  phase "Getting sbctl"
  get_sbctl
  ok "sbctl: $SBCTL"

  phase "Checking the firmware"
  show_sb_status
  if in_setup_mode; then
    ok "Firmware is in Setup Mode"
  else
    warn "Firmware is not in Setup Mode, so the keys cannot be enrolled yet."
    info "Enter the firmware menu, clear or reset the Secure Boot keys (platform key)"
    info "and leave Secure Boot off, then run this again."
    if [ "$INTERACTIVE" = 1 ]; then
      gum confirm --default=false "Sign the boot chain anyway and enroll later?" || {
        info "Aborted. Nothing was changed."
        exit 0
      }
    else
      exit 1
    fi
  fi

  phase "Switching to the signed boot chain"
  create_keys
  printf 'true\n' >"hosts/$HOST/secure-boot.nix"
  git add -N "hosts/$HOST/secure-boot.nix" 2>/dev/null || true
  info "This rebuilds the system with lanzaboote."
  build_switch
  ok "System switched"

  phase "Enrolling the keys"
  if in_setup_mode; then
    enroll_keys
  else
    SB_STEP="Put the firmware in Setup Mode, then: sudo bash install.sh secureboot"
    warn "Keys not enrolled: the firmware is not in Setup Mode."
  fi
  printf '\n'
  gum style --border double --border-foreground 114 --padding "1 3" --margin "0 0 1 0" \
    "1. Reboot." \
    "2. $SB_STEP"
  exit 0
fi

# 1. System checks: UEFI (the shared base uses systemd-boot), network, disk.
phase "Checking this machine"
[ -d /sys/firmware/efi ] || die "Booted in BIOS mode. Enable UEFI firmware and reboot."
ok "UEFI firmware"
spin "Reaching cache.nixos.org" curl -fsS -m 10 -I https://cache.nixos.org/nix-cache-info ||
  die "No network. The build downloads everything from the NixOS cache."
if [ "$MODE" = disk ]; then
  # The disk path writes a real disk and asks for two passwords with gum.
  [ "$INTERACTIVE" = 1 ] ||
    die "The disk installer needs a terminal: it asks for the LUKS passphrase and the root password."
else
  AVAIL_GB=$(df -BG --output=avail "$(dirname "$DEST")" | tail -n1 | tr -dc '0-9')
  # Needed space: ~14 GiB for the system (dry run of the build, unpacked) plus
  # ~2 GiB headroom, then the chosen Flatpaks (apps + runtimes) on top.
  # Not enough space shows in red; interactive runs may still continue.
  SPACE_OVERRIDE=0
  space_check() {
    local need=$1
    [ "${AVAIL_GB:-0}" -ge "$need" ] && return 0
    gum style --foreground 203 --bold "  ✗ Not enough disk space: ${AVAIL_GB:-?} GiB free, about $need GiB needed." >&2
    [ "$SPACE_OVERRIDE" = 1 ] && return 0
    [ "$INTERACTIVE" = 1 ] || exit 1
    gum confirm --default=false "Continue anyway?" || {
      info "Aborted. Nothing was changed."
      exit 1
    }
    SPACE_OVERRIDE=1
  }
  if [ "${AVAIL_GB:-0}" -ge 16 ]; then ok "${AVAIL_GB} GiB free (the system alone needs ~14 GiB, ~4.3 GiB of it downloaded)"; else space_check 16; fi
fi

# 2. Back up the stock config (holds the generated hardware-configuration.nix), clone.
phase "Fetching the config"
if [ "$MODE" = disk ]; then
  mkdir -p "$(dirname "$DEST")"
fi
if [ -d "$DEST" ] && [ ! -e "$DEST/.git" ]; then
  mv "$DEST" "$DEST.bak"
  ok "Backed up stock config to $DEST.bak"
fi
if [ ! -e "$DEST/.git" ]; then
  spin "Cloning $REPO" git clone -b "$BRANCH" "$REPO" "$DEST"
  [ -z "$REV" ] || spin "Checking out $REV" git -C "$DEST" checkout -q --detach "$REV"
else
  info "Using the existing checkout in $DEST."
fi
cd "$DEST"
COMMIT=$(git rev-parse --short=12 HEAD)
if [ -n "$REV" ]; then
  WANT=$(git rev-parse --short=12 "$REV^{commit}" 2>/dev/null) || die "Unknown revision '$REV' in $DEST."
  [ "$WANT" = "$COMMIT" ] || die "$DEST is at $COMMIT, not $REV ($WANT). Check it out first or remove $DEST."
fi
ok "Config revision: $COMMIT"

# 3. Host, username, hardware config.
phase "Setting up this machine"
mapfile -t AVAILABLE < <(find hosts -maxdepth 2 -name configuration.nix -printf '%h\n' | sed 's|^hosts/||' | grep -vx common | sort)
HOST="${1:-}"
if [ -z "$HOST" ]; then
  [ "$INTERACTIVE" = 1 ] || die "usage: install.sh <hostname> [username]  (hosts: ${AVAILABLE[*]})"
  ask "Which machine is this?"
  HOST=$(gum choose --header "Host" "${AVAILABLE[@]}")
fi
[ -f "hosts/$HOST/configuration.nix" ] || die "Unknown host '$HOST'. Available: ${AVAILABLE[*]}"
ok "Host: $HOST"

# The login name is whatever you enter here. It lives in hosts/<host>/username.nix
# (tracked, committed default; this overwrites it for this machine).
UF="hosts/$HOST/username.nix"
[ -s "$UF" ] || die "$UF is missing from the checkout."
CURRENT=$(tr -d '" \n' <"$UF")
USERNAME="${2:-${CURRENT:-nixmo}}"
if [ -z "${2:-}" ] && [ "$INTERACTIVE" = 1 ]; then
  ask "Login username (the account you created in the installer)"
  USERNAME=$(gum input --value "$USERNAME" --placeholder "username")
fi
[ -n "$USERNAME" ] || die "Empty username."
[[ "$USERNAME" =~ ^[a-z_][a-z0-9_-]*$ ]] || die "Invalid username '$USERNAME' (lowercase letters, digits, _ and -)."
case "$USERNAME" in
  root | nobody | daemon | bin | sys | sync | wheel | users | nixbld*)
    die "'$USERNAME' is a reserved system name; use the account you created in the installer."
    ;;
esac
printf '"%s"\n' "$USERNAME" >"$UF"
ok "User: $USERNAME"

# This machine's hardware config (gitignored: UUIDs differ per install).
HW="hosts/$HOST/hardware-configuration.nix"
if [ "$MODE" = disk ]; then
  # It can only be generated once the new root is mounted (phase 8).
  info "The hardware config is generated after the disk is mounted."
elif [ -s "$HW" ] && [ "${REGEN_HW:-0}" != 1 ]; then
  info "Keeping existing $HW (REGEN_HW=1 to regenerate)."
else
  nixos-generate-config --show-hardware-config >"$HW"
  ok "Generated $HW"
fi

if [ "$MODE" != disk ]; then
  # The ESP must be mounted at /boot.
  grep -q 'fileSystems."/boot"' "$HW" || die "No /boot ESP in the hardware config — reinstall with UEFI enabled."

  # Stage it so the flake can see it. Flakes only evaluate git-tracked files,
  # but NEVER commit this file (it would publish your disk UUIDs).
  git add -f "$HW"
fi

# 4. Flatpak apps: yes/no, then which groups. The choice is stored per host in
#    hosts/<host>/flatpak-groups.nix (tracked; this overwrites the default).
#    Non-interactive: FLATPAK_GROUPS="essentials,extras" or "none"; default all.
phase "Choosing Flatpak apps"
FP="hosts/$HOST/flatpak-groups.nix"
[ -f "$FP" ] || die "$FP is missing from the checkout."
# Sizes are from Flathub (download / installed), apps plus the GNOME,
# Freedesktop and KDE runtimes they need. Runtimes are shared, so the
# extras figure is what they add on top of essentials.
# No commas in the labels: gum splits --selected on commas.
ESS_LABEL="essentials  (~2.0 GiB download · ~5.2 GiB disk · incl. runtimes)"
EXT_LABEL="extras  (+~2.3 GiB download · +~5.5 GiB disk · on top of essentials)"
# Default answer: the previous choice on this machine, else everything.
HAVE_PREV=0
if [ -s "$FP" ]; then
  HAVE_PREV=1
  DEFAULT=$(tr -d '[]"' <"$FP" | xargs | tr ' ' ,)
  [ -n "$DEFAULT" ] || DEFAULT="none"
else
  DEFAULT="essentials,extras"
fi
CHOSEN="${FLATPAK_GROUPS:-$DEFAULT}"
if [ -z "${FLATPAK_GROUPS:-}" ] && [ "$INTERACTIVE" = 1 ]; then
  [ "$HAVE_PREV" = 1 ] && info "Previous choice on this machine: ${DEFAULT}"
  ask "Install Flatpak apps?"
  CONFIRM_ARGS=()
  [ "$DEFAULT" = none ] && CONFIRM_ARGS=(--default=false)
  if gum confirm "${CONFIRM_ARGS[@]}" "Install Flatpak apps?"; then
    PRESEL="$ESS_LABEL,$EXT_LABEL"
    if [ "$DEFAULT" != none ]; then
      PRESEL=""
      case ",$DEFAULT," in *,essentials,*) PRESEL="$ESS_LABEL" ;; esac
      case ",$DEFAULT," in *,extras,*) PRESEL="${PRESEL:+$PRESEL,}$EXT_LABEL" ;; esac
    fi
    ask "Which groups? (x to toggle, enter to confirm)"
    CHOSEN=$(gum choose --no-limit --header "Groups" \
      --selected "$PRESEL" \
      "$ESS_LABEL" "$EXT_LABEL" | awk '{print $1}' | paste -sd, -) || CHOSEN=""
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
FP_LABEL=$(tr -d '[]"' <"$FP" | xargs)
FP_LABEL="${FP_LABEL// / + }"
ok "Flatpaks: ${FP_LABEL:-none}"

# 5. Secure Boot (optional, lanzaboote). Stored per host in
#    hosts/<host>/secure-boot.nix (tracked; this overwrites the default).
#    Firmware in Setup Mode (per `sbctl status`) means the keys can be enrolled
#    right away, so that turns it on without asking.
#    Otherwise: asked, or SECURE_BOOT=1|0; default is the previous choice.
phase "Secure Boot"
if [ "$MODE" = disk ]; then
  # The stock install ignores this; the first-boot run of install.sh creates
  # and enrolls the keys (it re-checks Setup Mode then).
  SETUP_MODE=false
  info "Keys are created and enrolled on first boot, by install.sh."
else
  # sbctl first (also needed for the keys if you say yes): it is what reports
  # whether the firmware is in Setup Mode.
  get_sbctl
  show_sb_status
  SETUP_MODE=false
  in_setup_mode && SETUP_MODE=true
fi
SBF="hosts/$HOST/secure-boot.nix"
SB_PREV=false
[ -s "$SBF" ] && [ "$(tr -d ' \n' <"$SBF")" = true ] && SB_PREV=true
case "${SECURE_BOOT:-}" in
  "") if [ "$SETUP_MODE" = true ]; then SB=true; else SB=$SB_PREV; fi ;;
  1 | true | yes | on) SB=true ;;
  0 | false | no | off) SB=false ;;
  *) die "SECURE_BOOT must be 1 or 0 (got '$SECURE_BOOT')." ;;
esac
if [ "$SETUP_MODE" = true ]; then
  ok "Firmware is in Setup Mode: Secure Boot keys can be enrolled right away"
  [ -n "${SECURE_BOOT:-}" ] || info "Enabling Secure Boot (SECURE_BOOT=0 to skip)."
elif [ -z "${SECURE_BOOT:-}" ] && [ "$INTERACTIVE" = 1 ]; then
  info "Signs the boot chain so firmware with Secure Boot on will accept it."
  info "Creates keys on this machine; enrolling them needs the firmware in Setup Mode (not the case now)."
  CONFIRM_ARGS=()
  [ "$SB_PREV" = false ] && CONFIRM_ARGS=(--default=false)
  ask "Enable Secure Boot?"
  if gum confirm "${CONFIRM_ARGS[@]}" "Enable Secure Boot?"; then SB=true; else SB=false; fi
fi
printf '%s\n' "$SB" >"$SBF"
git add -N "$SBF" 2>/dev/null || true
if [ "$SB" = true ]; then
  ok "Secure Boot: on"
else
  ok "Secure Boot: off"
fi

# 6. Disk and encryption (disk mode only): choose the disk and the passphrase,
#    then review and confirm before anything is written. The target layout is
#    5 GiB vfat ESP at /boot plus a LUKS2 container with ext4 filling the rest.
if [ "$MODE" = disk ]; then
  phase "Disk and encryption"
  for tool in parted cryptsetup mkfs.fat mkfs.ext4 wipefs udevadm nixos-generate-config nixos-install; do
    command -v "$tool" >/dev/null || die "$tool is missing; run this from the NixOS installer ISO."
  done
  if [ -n "${DISK:-}" ]; then
    [ -b "$DISK" ] || die "DISK=$DISK is not a block device."
    [ "$(lsblk -dno TYPE "$DISK" 2>/dev/null)" = disk ] ||
      die "DISK=$DISK is not a whole disk (pass /dev/sda, not /dev/sda1)."
    disk_is_live "$DISK" && die "DISK=$DISK holds the live medium or the running system."
    # Resolve /dev/disk/by-id/... so the partition names below are right.
    DISK=$(readlink -f "$DISK")
    ok "Disk: $DISK"
  else
    mapfile -t DISKS < <(list_disks)
    [ "${#DISKS[@]}" -gt 0 ] || die "No installable disks found."
    if [ "${#DISKS[@]}" -eq 1 ]; then
      DISK="${DISKS[0]%% *}"
      info "Only one installable disk."
    else
      ask "Which disk will be erased?"
      DISK=$(gum choose --header "Disk" "${DISKS[@]}") || die "No disk chosen."
      DISK="${DISK%% *}"
      [ -n "$DISK" ] || die "No disk chosen."
    fi
    ok "Disk: $DISK"
  fi
  info "Layout: 5 GiB ESP (vfat, /boot) + LUKS2 root filling the rest (ext4)."

  # gum input is a raw terminal prompt: no echo, no argv, no environment. The
  # passphrase only ever reaches cryptsetup through a pipe on stdin.
  ask "LUKS passphrase for the new encrypted root"
  while :; do
    PASS=$(gum input --password --placeholder "Passphrase") || die "No passphrase entered."
    [ -n "$PASS" ] || {
      warn "Empty passphrase."
      continue
    }
    PASS2=$(gum input --password --placeholder "Repeat passphrase") || die "No passphrase entered."
    [ "$PASS" = "$PASS2" ] && break
    warn "Passphrases do not match. Try again."
  done
  unset PASS2
  ok "Passphrase set (it is asked on every boot)."

  # 7. Review the destructive step.
  phase "Review"
  DISK_SIZE=$(lsblk -dno SIZE "$DISK" | xargs)
  DISK_MODEL=$(lsblk -dno MODEL "$DISK" | xargs)
  DISK_SERIAL=$(lsblk -dno SERIAL "$DISK" | xargs)
  printf '%s\n' \
    "Host|$HOST" \
    "User|$USERNAME" \
    "Branch|$BRANCH" \
    "Commit|$COMMIT" \
    "Disk|$DISK ($DISK_SIZE)" \
    "Model|${DISK_MODEL:-unknown}" \
    "Serial|${DISK_SERIAL:-unknown}" \
    "Layout|5 GiB ESP (vfat) + LUKS2 root (ext4)" \
    "Encryption|LUKS2, passphrase" \
    "Flatpaks|${FP_LABEL:-none}" \
    "Secure Boot|$SB" \
    "Config|this repo, written to /etc/nixos" |
    gum table --print --separator "|" --columns "Setting,Value" --widths 16,52 \
      --border rounded --border.foreground "$DEEP"
  printf '\n'
  gum confirm --default=false "Erase $DISK and install NixOS?" || {
    info "Aborted. Nothing was changed."
    exit 0
  }

  # 8. Write the disk, install a small stock NixOS, then hand over this repo.
  phase "Installing NixOS"
  EFI=$(part_path "$DISK" 1)
  ROOT=$(part_path "$DISK" 2)

  # Undo anything an earlier attempt left attached; a mounted or open disk
  # makes the wipe and the partition re-read fail.
  umount -R /mnt 2>/dev/null || true
  while IFS= read -r line; do
    name=${line%% *}
    type=${line##* }
    if [ "$type" = crypt ]; then
      cryptsetup close "$name" 2>/dev/null || true
    fi
  done < <(lsblk -nlo NAME,TYPE "$DISK" 2>/dev/null)

  spin "Wiping $DISK" wipefs -a "$DISK"
  # parted is part of the installer profile, so it is on every NixOS ISO.
  # 1MiB start is aligned, 5 GiB ESP, the rest one Linux partition for LUKS.
  spin "Creating the partition table" parted --script "$DISK" -- \
    mklabel gpt \
    mkpart ESP fat32 1MiB 5GiB \
    set 1 esp on \
    mkpart cryptroot 5GiB 100%
  # udev can lag behind the new table; wait for both nodes instead of letting
  # luksFormat run against a device that is not there yet.
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    [ -b "$EFI" ] && [ -b "$ROOT" ] && break
    udevadm settle
    sleep 1
  done
  [ -b "$ROOT" ] || die "Partition $ROOT did not appear; the disk may be in use."
  spin "Clearing old signatures" wipefs -a "$ROOT"
  spin "Formatting the ESP" mkfs.fat -F 32 -n BOOT "$EFI"

  # Defaults on purpose: no --sector-size, --use-random, --key-size or --hash.
  printf '%s' "$PASS" | cryptsetup --batch-mode --type luks2 --key-file - luksFormat "$ROOT" ||
    die "cryptsetup luksFormat failed (the error is above)."
  ok "Created the LUKS2 container"
  printf '%s' "$PASS" | cryptsetup --key-file - open "$ROOT" cryptroot ||
    die "cryptsetup open failed."
  unset PASS
  ok "Opened /dev/mapper/cryptroot"
  spin "Formatting the encrypted root" mkfs.ext4 -L nixos /dev/mapper/cryptroot
  spin "Mounting the new system" mount /dev/mapper/cryptroot /mnt
  mkdir -p /mnt/boot
  spin "Mounting the ESP at /boot" mount -o umask=0077 "$EFI" /mnt/boot

  # This machine's hardware config, now that the real root and ESP are mounted.
  spin "Scanning the new system" nixos-generate-config --root /mnt
  HW="hosts/$HOST/hardware-configuration.nix"
  cp /mnt/etc/nixos/hardware-configuration.nix "$HW"
  grep -q 'fileSystems."/boot"' "$HW" || die "No /boot ESP in the generated hardware config."
  git add -f "$HW"
  ok "Generated $HW"

  # Bootstrap config for the first boot only. Written here rather than kept
  # from nixos-generate-config so the bootloader, network and flakes are known
  # to work in this LUKS/UEFI layout.
  STATE=$(nixos-version | cut -d. -f1,2)
  cat >/mnt/etc/nixos/configuration.nix <<EOF
# Throwaway bootstrap config: the first boot runs install.sh, which points
# /etc/nixos at this flake and switches to the real system.
{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # git and gum let the first-boot install.sh run without bootstrapping
  # anything through nix-shell (which needs a <nixpkgs> channel).
  environment.systemPackages = [ pkgs.git pkgs.gum ];

  system.stateVersion = "$STATE";
}
EOF
  ok "Wrote the bootstrap config"

  info "Installing the stock system only: the live ISO runs in RAM, so the"
  info "full flake is built on first boot instead. It asks for a root password."
  nixos-install || die "nixos-install failed (the error is above)."
  ok "NixOS installed on $DISK"

  # Replace the stock config with the repo clone, choices included, so the
  # first-boot run of install.sh does not clone or regenerate anything. Copy
  # beside it first, so a failed copy leaves the stock config intact.
  rm -rf /mnt/etc/nixos.new
  cp -a "$DEST" /mnt/etc/nixos.new
  rm -rf /mnt/etc/nixos
  mv /mnt/etc/nixos.new /mnt/etc/nixos
  ok "Config in /mnt/etc/nixos"
  spin "Unmounting" umount -R /mnt
  cryptsetup close cryptroot
  SWITCHED=1
  ok "Unmounted"

  # 9. Hand back to the installed system.
  phase "Finishing up"
  ELAPSED=$((SECONDS - START))
  printf '\n'
  gum style --bold --foreground 114 "✓ Installed in $((ELAPSED / 60))m $((ELAPSED % 60))s"
  NEXT=(
    "1. Reboot and remove the installation media."
    "2. Log in as root, with the password nixos-install just set."
    "3. Finish the setup with the full flake:"
    "     sudo bash /etc/nixos/install.sh $HOST $USERNAME"
    "4. The LUKS passphrase is required at every boot."
  )
  gum style --border double --border-foreground 114 --padding "1 3" --margin "0 0 1 0" "${NEXT[@]}"
  if [ "$INTERACTIVE" = 1 ] && gum confirm --default=false "Reboot now?"; then
    systemctl reboot
  fi
  exit 0
fi

# 6. Review, then confirm. Estimates: a from-scratch dry run of the system
#    (~4.3 GiB download, ~14 GiB unpacked) plus the chosen Flatpak groups.
case "${FP_LABEL// + /,}" in
  "essentials,extras") FP_SIZE="~4.3 GiB download, ~10.7 GiB disk"; NEED_GB=27 ;;
  essentials) FP_SIZE="~2.0 GiB download, ~5.2 GiB disk"; NEED_GB=22 ;;
  extras) FP_SIZE="~3.6 GiB download, ~9.0 GiB disk"; NEED_GB=25 ;;
  *) FP_SIZE=""; NEED_GB=16 ;;
esac
phase "Review"
printf '%s\n' \
  "Host|$HOST" \
  "User|$USERNAME" \
  "Branch|$BRANCH" \
  "Commit|$COMMIT" \
  "Flatpaks|${FP_LABEL:-none}" \
  "Secure Boot|$SB" \
  "Free disk|${AVAIL_GB:-?} GiB" \
  "System size|~4.3 GiB download, ~14 GiB disk" \
  "Flatpak size|${FP_SIZE:-none}" \
  "Command|nixos-rebuild switch --flake $DEST#$HOST" |
  gum table --print --separator "|" --columns "Setting,Value" --widths 13,52 \
    --border rounded --border.foreground "$DEEP"
space_check "$NEED_GB"
if [ "$INTERACTIVE" = 1 ]; then
  printf '\n'
  gum confirm "Build and switch now?" || {
    info "Aborted. Nothing was switched."
    exit 0
  }
fi

# 7. Build and switch.
phase "Building $HOST"
[ "$SB" != true ] || create_keys
info "This takes a while: it downloads and builds the whole system."
build_switch
SWITCHED=1
ok "System switched"

# 8. Login password, only if the user has none yet. A password set in the
#    graphical installer survives the rebuild (mutableUsers keeps /etc/shadow).
phase "Finishing up"
if passwd --status "$USERNAME" 2>/dev/null | grep -q " P "; then
  ok "User $USERNAME already has a password, keeping it."
else
  if [ "$INTERACTIVE" = 1 ]; then
    ask "Set a login password for $USERNAME"
    # A typo or mismatch must not abort the script (set -e) after the switch.
    until passwd "$USERNAME"; do
      warn "Password not set, try again."
    done
  else
    warn "No terminal to prompt on. Set a password before rebooting: sudo passwd $USERNAME"
  fi
fi

# Secure Boot: enroll the keys now that the signed entries exist.
if [ "$SB" = true ]; then
  if in_setup_mode; then
    enroll_keys
  else
    SB_STEP="Put the firmware in Setup Mode, then: sudo bash install.sh secureboot"
    warn "Keys not enrolled: the firmware is not in Setup Mode."
  fi
fi

ELAPSED=$((SECONDS - START))
printf '\n'
gum style --bold --foreground 114 "✓ Installed in $((ELAPSED / 60))m $((ELAPSED % 60))s"
NEXT=(
  "1. Reboot and pick the newest generation."
  "2. Remove $DEST.bak when you're happy."
  "3. Flatpaks install in the background:"
  "     journalctl -u flatpak-managed-install"
)
[ -z "$SB_STEP" ] || NEXT+=("4. Secure Boot: $SB_STEP")
gum style --border double --border-foreground 114 --padding "1 3" --margin "0 0 1 0" "${NEXT[@]}"

if [ "$INTERACTIVE" = 1 ] && gum confirm --default=false "Reboot now?"; then
  systemctl reboot
fi
