#!/usr/bin/env bash
# hardware-configuration.nix is generated per machine and gitignored. CI has no
# machine, so give every host a minimal stand-in (staged with -f, because flakes
# only see tracked files) so its configuration can evaluate and build.
# Outside CI a real hardware-configuration.nix is left alone.
set -euo pipefail

for d in hosts/*/; do
  [ -f "$d/configuration.nix" ] || continue
  if [ -z "${CI:-}" ] && [ -f "$d/hardware-configuration.nix" ]; then
    echo "keeping existing $d/hardware-configuration.nix (not in CI)" >&2
    continue
  fi
  cat >"$d/hardware-configuration.nix" <<'STUB'
{ ... }: {
  fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "ext4"; };
  fileSystems."/boot" = { device = "/dev/disk/by-label/BOOT"; fsType = "vfat"; };
  nixpkgs.hostPlatform = "x86_64-linux";
}
STUB
  git add -f "$d/hardware-configuration.nix"
done
