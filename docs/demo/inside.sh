#!/usr/bin/env bash
# Runs inside launch.sh's namespaces.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# A clean /tmp (also holds this run's scratch dirs), so the host's is untouched.
mount -t tmpfs tmpfs /tmp
T="$(mktemp -d)"
mkdir -p "$T"/{up,work,home}

# /etc becomes a throwaway overlay, seeded with a "stock" NixOS config so the
# installer's backup step has something to back up.
mount -t overlay overlay -o "lowerdir=/etc,upperdir=$T/up,workdir=$T/work" /etc
mkdir -p /etc/nixos
echo '{ }' >/etc/nixos/configuration.nix
echo '{ }' >/etc/nixos/hardware-configuration.nix

# Fake a UEFI boot.
mount -t tmpfs tmpfs /sys/firmware
mkdir /sys/firmware/efi

export HOME="$T/home" PATH="$HERE/shims:$PATH"
cd "$HOME"
export PS1='\[\e[38;2;126;186;228m\]nixmo@nixos\[\e[0m\]:\[\e[38;2;82;119;195m\]~\[\e[0m\]$ '
exec bash --noprofile --norc -i
