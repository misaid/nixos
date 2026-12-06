# NixOS

<p align="center">
  <img src="docs/images/banner.png" alt="NixOS config for my machines" width="100%">
</p>

<p align="center">
  <a href="https://github.com/misaid/nixos/actions"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/misaid/nixos/check.yml?branch=main&label=CI"></a>
  <img alt="NixOS" src="https://img.shields.io/badge/NixOS-unstable-5277C3">
  <img alt="Flakes" src="https://img.shields.io/badge/flakes-yes-7EBAE4">
</p>

My NixOS flake. Every machine shares a base in `hosts/common/` and keeps only
its differences in `hosts/<name>/`. Home Manager, Hyprland, Neovim (nvf), tmux,
dotfiles, Flatpaks and secrets all come from this repo.

On a fresh UEFI install:

```bash
curl -fsSL -o /tmp/install.sh https://nix.msaid.dev
sudo bash /tmp/install.sh
```

### At a glance

| | |
|---|---|
| **Stack** | NixOS unstable, Home Manager, Hyprland with caelestia-shell, nvf, tmux, zsh, nix-flatpak, sops-nix, systemd-boot. |
| **Hosts** | `vmware` (a VM) and `nixos` (the desktop). Adding one is a table entry plus a directory, see [Add a new machine](#add-a-new-machine). |
| **Checks** | nixfmt, statix, deadnix, shellcheck and `nix flake check`, plus a build of every host in CI. A weekly workflow opens a `flake.lock` update PR. |

### Worth knowing

- **One table lists the hosts.** The hostname comes from the `hosts` table in
  `flake.nix`. The login name lives in `hosts/<name>/username.nix` (a
  committed default); the installer asks for it and overwrites that file.
- **Dotfiles live in their own repo.** By default `~/.config`
  links into a checkout at `~/dotfiles`, so editing a config edits git. A host
  can opt out and get a pinned read-only copy instead.
- **The Flatpak list is the source of truth.** Anything installed by hand and
  not listed is removed on the next rebuild.
- **SSH is key-only.** `hosts/common/ssh.nix` enables sshd with passwords,
  keyboard-interactive and root login off, for the login user only. Put your
  public keys in `hosts/common/authorized-keys.nix` (empty by default, so
  nobody can log in until you add one).
- **Secrets use sops-nix.** They do nothing until `secrets/secrets.yaml`
  exists, so a fresh clone still builds.
- **`hardware-configuration.nix` is never committed.** The installer generates
  it per machine and stages it with `git add -f`. Without it the flake stops
  with a message saying so, rather than a cryptic path error.

> **Heads up.** This is my own config, published for reference. Read `flake.nix`
> and the modules before running it on a machine you care about, and note
> `uninstallUnmanaged = true` for Flatpaks.

## Contents

- [Prerequisites](#prerequisites)
- [Install on a new machine](#install-on-a-new-machine)
- [Everyday use](#everyday-use-run-from-etcnixos)
- [Web development (Node/npm)](#web-development-nodenpm)
- [Dotfiles](#dotfiles-declarative)
- [Flatpaks](#flatpaks-declarative)
- [Secrets](#secrets-sops-nix)
- [Secure Boot](#secure-boot-optional)
- [Add a new machine](#add-a-new-machine)
- [Troubleshooting](#troubleshooting)
- [Layout & checks](#layout--checks)
- [Credits](#credits)

> The `<name>` in `nixos-rebuild switch --flake /etc/nixos#<name>` selects the
> config, and the machine's hostname is set from the same name (flake `hosts`
> table → `networking.hostName`).

## Prerequisites

- NixOS installed from the installer ISO **in UEFI mode** with an EFI
  system partition mounted at `/boot` (the shared base uses
  systemd-boot; a BIOS/MBR install will not boot this config).
- Network access (the first build downloads the flake inputs, and the Flatpaks install afterwards).
- 600MB+ ESP recommended — every generation stores its kernel and initrd there.

## Install on a new machine

One-shot (does every step below, with checks):

![The installer, simulated: banner, prompts, review table, build](docs/images/demo.gif)

_Simulated run: the real `install.sh`, with a fake `nixos-rebuild` and hardware scan around it (`docs/demo/`; re-record with `vhs docs/demo/demo.tape`)._

```bash
curl -fsSL -o /tmp/install.sh https://nix.msaid.dev
sudo bash /tmp/install.sh          # asks for host + username; or: ... <name> [username]
```

`nix.msaid.dev` just redirects to `install.sh` on this repo's `main` branch
(plus a plain info page for browsers), so there is nothing to keep in sync.
The raw URL works too:
`https://raw.githubusercontent.com/misaid/nixos/main/install.sh`.

That tracks `main`. To install an exact revision instead, fetch the script
from that tag or commit, check it against a checksum you trust, and pin the
config to the same revision (the review step prints the commit it installs):

```bash
curl -fsSL -o /tmp/install.sh https://raw.githubusercontent.com/misaid/nixos/<rev>/install.sh
sha256sum /tmp/install.sh
sudo NIXOS_REV=<rev> bash /tmp/install.sh <hostname> <username>
```

The script bootstraps `git` and `gum` itself via `nix-shell` if they are
missing. Hosts are `vmware` (the VM) and `nixos` (the desktop).

Manual equivalent:

```bash
# 1. Back up the stock config (it holds this machine's generated
#    hardware-configuration.nix).
sudo mv /etc/nixos /etc/nixos.bak

# 2. Clone this repo (git isn't installed yet, so run it via nix-shell).
nix-shell -p git --run "sudo git clone -b main https://github.com/misaid/nixos /etc/nixos"

# 3. Generate this machine's hardware config. It is gitignored on purpose:
#    disk UUIDs differ per install and a stale copy will not boot.
#    NOTE: bare `sudo ... > /etc/...` fails (the redirect isn't privileged).
#    Run it under `sudo -i`, or pipe through sudo tee:
sudo nixos-generate-config --show-hardware-config \
  | sudo tee /etc/nixos/hosts/<name>/hardware-configuration.nix > /dev/null
# (or: sudo cp /etc/nixos.bak/hardware-configuration.nix /etc/nixos/hosts/<name>/)

# 4. Sanity check: the file from step 3 must contain a fileSystems."/boot"
#    entry (vfat ESP). If not, reinstall with UEFI enabled.

# 5. Stage the hardware config so the flake can see it. Also put the login
#    name in hosts/<name>/username.nix (e.g. "yourname", quotes included);
#    that file is tracked, so no -f needed. Flakes only evaluate
#    git-tracked files, so this force-add is REQUIRED — but never commit the
#    file (that would publish your disk UUIDs). Like clone, git itself comes
#    via nix-shell until the first rebuild installs it system-wide.
nix-shell -p git --run 'sudo env PATH="$PATH" git -C /etc/nixos add -f hosts/<name>/hardware-configuration.nix'

# 6. Build and switch. <name> matches a hosts/<name>/ directory
#    (today: vmware for the VMware VM, nixos for the physical box).
#    Still wrapped: this first build runs before git exists on the system.
nix-shell -p git --run "sudo nixos-rebuild switch --flake /etc/nixos#<name>"

# 7. Set the login password — usually unnecessary: a password set in the
#    graphical installer survives the rebuild, and install.sh skips this
#    automatically when one exists. Only needed if the login user is
#    brand new (no password yet):
sudo passwd nixmo   # replace nixmo with your login username
```

### Without the GUI installer (encrypted disk)

If the graphical installer is not an option, the same script can partition and
install from the live ISO. It only needs a terminal:

```bash
curl -fsSL -o /tmp/install.sh https://nix.msaid.dev
sudo bash /tmp/install.sh --disk             # asks: host, username, disk, passphrase
# or: sudo DISK=/dev/sda bash /tmp/install.sh --disk vmware yourname
```

It erases the chosen whole disk, creates a **5 GiB vfat ESP at `/boot`** and a
**LUKS2 container with ext4 filling the rest**, then installs a small stock
NixOS and copies this repo to `/etc/nixos` with the host, username, Flatpak and
Secure Boot choices already recorded. The passphrase is read with `gum`, so it
is never echoed, in the process list or in your shell history; it is asked on
every boot afterwards. The disk chooser hides the live medium.

Reboot, log in as `root` (the password `nixos-install` just asked for), and run
the normal installer once more to build the full flake (if there is no wired
network, connect Wi-Fi first with `nmtui`):

```bash
sudo bash /etc/nixos/install.sh vmware yourname
```

The split is deliberate: the live ISO keeps its Nix store in RAM, so a full
~14 GiB system would not fit. The second run does the real build from disk. For
the same reason, give the VM 4 GiB+ of RAM for the first (stock) install — and
prefer the minimal ISO over the graphical one when RAM is tight, since the
desktop takes a large share of it.

## Everyday use (run from /etc/nixos)

```bash
# Rebuild after editing any .nix file:
sudo nixos-rebuild switch --flake .#<name>

# Dry-run first if you're unsure:
sudo nixos-rebuild dry-build --flake .#<name>

# Update all flake inputs, then rebuild:
nix flake update
sudo nixos-rebuild switch --flake .#<name>

# Format nix files:
nix fmt

# Roll back to the previous generation (also available in the boot menu):
sudo nixos-rebuild switch --rollback
```

## Web development (Node/npm)

- **Project deps just work:** `nodejs` (plus `gcc`/`python3` for `node-gyp`)
  is installed, so plain `npm install` inside a project dir behaves like
  any other distro — `node_modules` stays local and impure.
- **Never `npm install -g`** into the store. Need a global tool? Prefer the
  nix package; otherwise set `prefix=$HOME/.npm-global`.
- **Per-project Node versions:** add a `flake.nix` + `.envrc` in the project
  pinning e.g. `nodejs_22` and enter with `nix develop`. `direnv` +
  `nix-direnv` (not installed here) can auto-enter it. No nvm needed.
- **`pnpm`/`yarn`:** same pattern — binary via nix, deps in the workspace.
- **Downloaded binaries fail?** Prisma engines, Playwright browsers, etc.
  die with "No such file or directory" (unpatched interpreter).
  `programs.nix-ld` is enabled in `hosts/common/default.nix`, so they run.
- **Packaging a JS app as a Nix package** is a separate job for
  `dream2nix`/`npmlock2nix` — not daily dev, don't conflate them.

## Dotfiles (declarative)

`github.com/misaid/dotfiles` is a non-flake input, placed by Home Manager
(`hosts/common/dotfiles.nix`). Not taken from it: `nvim`, `zsh`
and `tmux` — the flake owns those (nvf / the omz module /
`hosts/common/tmux.nix`).

- **Static configs** (alacritty, cava, fastfetch, ghostty, hypr, jrnl, kitty,
  lazygit, mpv, neofetch, zathura) have two modes:
  - **Live** (the default, `my.dotfiles.live = "/home/<user>/dotfiles"`
    in `hosts/common/home.nix`): `~/.config/<app>` links into that checkout, which is
    cloned on activation if missing. Edit in place, then `git commit` in
    `~/dotfiles`. No rebuild needed for edits. Not
    reproducible from the flake alone. A brand-new top-level file in a
    config dir appears after a rebuild only if it is a new *directory
    entry* of an app that is linked per entry (alacritty, hypr on hosts with
    an environment override); everything else is one directory link.
  - **Store** (a host sets `my.dotfiles.live = null`, CI has no checkout):
    per-file read-only symlinks to the pinned input. Edit the dotfiles repo, push, then
    `nix flake update dotfiles` and rebuild.
- **Runtime-written config** (caelestia) is copied once if missing and owned
  by the app afterwards. To reset it, delete it and rebuild.
- **Wallpapers** land in `~/Pictures` from the store in both modes (so
  screenshots saved there never end up in the repo).
- **Per-host Hyprland files:** set `my.dotfiles.hyprOverrides."<file>"` in the
  host's `home.nix` to replace a file in `hypr/` (the VMware host replaces
  `environment.lua` to drop the NVIDIA backend and `monitor.lua` because the
  VM has none of the desktop's outputs). Works in both modes; in live mode
  `hypr` is then linked entry by entry so only the replaced files differ.
- Pre-existing files in the way are moved aside with a `.hm-bak` suffix.
- The dotfiles repo tracks some things as submodules without a
  `.gitmodules` (`alacritty/themes`, `hypr/caelestia`, tmux plugins), which
  GitHub archives skip. The Alacritty themes are supplied from nixpkgs;
  tmux plugins are declared in `tmux.nix`.

## Flatpaks (declarative)

`hosts/common/flatpak.nix` (nix-flatpak) holds the apps in two groups:
`essentials` and `extras`. `install.sh` asks yes/no, then which
groups, and stores the answer in `hosts/<host>/flatpak-groups.nix`
(tracked; the committed default installs every group, and the installer
overwrites it for the machine). Non-interactively use
`FLATPAK_GROUPS=essentials,extras` or `none`. An unknown group name is an
evaluation error.
`uninstallUnmanaged = true`, so anything installed by hand and not in the
selected groups is **removed on the next rebuild**. Add or drop an app id in
`flatpak.nix` and rebuild.
Installs run in a systemd service after activation (first run needs network):
`journalctl -u flatpak-managed-install`. Updates are explicit
(`flatpak upgrade`, alias `fu`).

## Secrets (sops-nix)

`hosts/common/secrets.nix` is inert until `secrets/secrets.yaml` exists, so
fresh clones build without it. To enable (once per machine/key):

```bash
nix develop                                   # sops + age
sudo mkdir -p /var/lib/sops-nix
sudo env PATH="$PATH" age-keygen -o /var/lib/sops-nix/key.txt   # prints the public key
# .sops.yaml:  creation_rules: [{ path_regex: secrets/.*\.yaml$, age: <public key> }]
mkdir secrets && sops secrets/secrets.yaml    # add:  name: value
git add secrets .sops.yaml && sudo nixos-rebuild switch --flake .#<name>
```

Declare each secret in `hosts/common/secrets.nix`. It is then available as
`/run/secrets/<name>`. The private age key never enters git; the encrypted
`secrets.yaml` can.

## Secure Boot (optional)

Off by default: the stock setup boots unsigned systemd-boot, so Secure Boot
must be disabled in firmware. `hosts/common/secureboot.nix` adds
[lanzaboote](https://github.com/nix-community/lanzaboote) (signed UKIs) behind
`my.secureBoot.enable`, which defaults to the value in
`hosts/<name>/secure-boot.nix` (`true` or `false`).

**With the installer:** two modes.

- *Install* (`install.sh`): before the build it fetches `sbctl` and shows
  `sbctl status`. If the firmware is already in Setup Mode it turns Secure Boot
  on by itself (`SECURE_BOOT=0` to skip); otherwise it asks "Enable Secure
  Boot?" (or set `SECURE_BOOT=1`/`0`). If on, it creates the keys before the
  build and enrolls them after the switch with `sbctl enroll-keys --microsoft`
  (when the firmware is in Setup Mode; otherwise it says what to do).
- *Set up later* (`sudo bash install.sh secureboot [hostname]`): on an already
  installed machine. Fetches `sbctl`, checks the firmware is in Setup Mode,
  creates the keys, switches to the signed boot chain and enrolls the keys.

Either way, turn Secure Boot on in the firmware after the reboot.

**By hand:** do the steps in this order; switching on before the keys exist
makes the rebuild fail.

1. Create keys (once per machine): `sudo sbctl create-keys`. They live in
   `/var/lib/sbctl`; back that directory up and never commit it.
2. Put the firmware's Secure Boot into **Setup Mode** (clear or reset the
   platform key in the UEFI menu). Leave Secure Boot itself off for now.
3. Write `true` to `hosts/<name>/secure-boot.nix` (or set
   `my.secureBoot.enable = true;` in `hosts/<name>/configuration.nix`) and
   run `sudo nixos-rebuild switch --flake /etc/nixos#<name>`.
4. Check that every entry is signed: `sudo sbctl verify`. (The
   `*.efi` entries and the loader should show ✓; ignore the unsigned
   `bzImage` lines for generations that are no longer bootable.)
5. Enroll the keys, keeping Microsoft's so option ROMs and firmware still
   load: `sudo sbctl enroll-keys --microsoft`.
6. Reboot, enable Secure Boot in the firmware, and confirm with
   `bootctl status` (`Secure Boot: enabled (user)`).

On VMware the VM needs UEFI firmware with Secure Boot (`firmware = "efi"` and
`uefi.secureBoot.enabled = "TRUE"` in the `.vmx`); setup mode is entered
through the VM's firmware menu. Losing the keys or enrolling without them
signed locks you out of booting; keep the old generation's loader around by
doing the first switch with Secure Boot still off in firmware.

## Add a new machine

1. `mkdir hosts/<name>` with `configuration.nix`, `home.nix`,
   `username.nix` (`"yourname"`), `flatpak-groups.nix` (`[ "essentials" "extras" ]`)
   and a locally generated `hardware-configuration.nix` (manual install step 3
   above; never copy one from another machine, never commit it).
2. Add one entry to the `hosts` table in `flake.nix`:
   `<name>.system = "x86_64-linux";` (or `"aarch64-linux"` for ARM).
   `install.sh` asks for the login name and writes it to
   `hosts/<name>/username.nix`. Use the name you create in the graphical
   installer, or that installer user lingers unmanaged.
3. The hostname is set automatically from the table key — don't set
   `networking.hostName` in the host config.
4. `sudo nixos-rebuild switch --flake .#<name>`.

## Troubleshooting

- **"No space left on device" on /boot:** old generations pile up kernels and initrds.
  `sudo nix-collect-garbage -d` and rebuild (`configurationLimit` is already capped at 10).
- **Boots to the wrong entry / won't boot:** you switched disk layouts
  without regenerating `hardware-configuration.nix` (manual install step 3). The file
  must match the machine it's on.
- **Login loop / no password:** run `sudo passwd <your-username>`.
- **Stray installer-made user:** if the username you created in the
  graphical installer differs from the one you gave `install.sh`, the
  installer one lingers unmanaged (wrong shell, no Home Manager). Re-run
  `install.sh` with the right name, or remove it with `sudo userdel -r <name>`.
- **Flake input errors after months away:** `nix flake update`, then rebuild.
- **"hardware-configuration.nix is missing (or not staged in git)":** covered by
  manual install step 5 (`git add -f`, never commit). The same goes for a rebuild
  that says the file "is not tracked by Git".
- **`git pull` complains about `username.nix` / `flatpak-groups.nix`:** machines
  installed before these were tracked have them staged as new files. Run
  `git rm --cached hosts/<name>/{username,flatpak-groups}.nix` (keeps your
  copies), pull, then restore your values over the committed defaults.

## Layout & checks

- `hosts/common/{default,home}.nix` — shared system and Home Manager config;
  `hosts/<name>/{configuration,home}.nix` hold only per-machine deltas.
- `hosts/common/nvf/` — Neovim (nvf), split by concern; the `keymaps-*`
  files are order-sensitive (see `nvf/default.nix`).
- `hosts/common/{dotfiles,flatpak,secrets,tmux}.nix` — see the sections above.
- `hosts/common/ssh.nix` (key-only sshd; add keys in `authorized-keys.nix`),
  `hardening.nix` (sysctls, blacklisted modules), `secureboot.nix` (optional
  lanzaboote), `zsh.nix` (system-wide zsh),
  `spicetify.nix`, `caelestia.nix` and `hypr-seam.nix` (Hyprland shell and
  plugin wiring).
- `nix develop` gives git, nixfmt, shellcheck, statix, deadnix, sops, age, jq and python3.
- CI (`.github/workflows/check.yml`, actions pinned to commit SHAs, read-only
  token) runs nixfmt, statix, deadnix, shellcheck and `nix flake check`, then
  builds every host in `flake.nix` (the matrix is read from the flake) with a stub hardware config. `update-lock.yml` opens a
  weekly `flake.lock` PR and dispatches the checks on it (PRs opened with
  `GITHUB_TOKEN` do not trigger CI by themselves).
- After editing `flake.nix` inputs run `nix flake lock` and commit
  `flake.lock`.

## Credits

The snowflake in `docs/images/banner.png` is the official NixOS logo from
[NixOS/nixos-artwork](https://github.com/NixOS/nixos-artwork), by the NixOS
Foundation and licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
The banner itself is an unofficial composition: this repository is a personal
configuration and is not affiliated with or endorsed by the NixOS Foundation.
