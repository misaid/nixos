#!/usr/bin/env bash
# Bump pkgs/t3code-nightly.nix to the newest T3 Code nightly prerelease.
# The hash comes from the SHA-256 digest GitHub lists for the AppImage asset,
# so nothing is downloaded. Rebuild afterwards to fetch and verify it.
set -euo pipefail

cd "$(dirname "$0")/.."
file=pkgs/t3code-nightly.nix
asset=T3-Code-Nightly-x86_64.AppImage

# Pick by asset, not by "first prerelease": other prerelease channels would
# otherwise shadow the nightly and fail the lookup.
release=$(curl -fsSL "https://api.github.com/repos/pingdotgg/t3code/releases?per_page=30" \
  | jq -c --arg a "$asset" '[.[] | select(.prerelease and any(.assets[]; .name == $a))][0]')
tag=$(jq -r '.tag_name' <<<"$release")
version=${tag#v}
digest=$(jq -r --arg a "$asset" '.assets[] | select(.name == $a) | .digest' <<<"$release")

[[ $tag != null && ${digest:-null} != null ]] || { echo "no nightly with $asset found" >&2; exit 1; }
hash="sha256-$(python3 -c 'import base64,sys; print(base64.b64encode(bytes.fromhex(sys.argv[1])).decode())' "${digest#sha256:}")"

sed -i -E \
  -e "s|^(  version = \")[^\"]*(\";)|\1${version}\2|" \
  -e "s|^(    hash = \")[^\"]*(\";)|\1${hash}\2|" \
  "$file"

echo "t3code-nightly -> $version"
git --no-pager diff --stat -- "$file"
