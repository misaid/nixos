#!/usr/bin/env bash
# Starts a throwaway shell in which install.sh believes it is running on a fresh
# UEFI machine, for recording docs/images/demo.gif (see demo.tape). Nothing here
# touches the host: it runs in a user + mount namespace, /etc is an overlay that
# is discarded on exit, and the system commands the installer calls
# (nixos-rebuild, nixos-generate-config, passwd, ...) are the fakes in shims/.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec unshare --user --map-root-user --mount env DEMO_ROOT="$(cd "$HERE/../.." && pwd)" bash "$HERE/inside.sh"
