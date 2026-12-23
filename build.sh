#!/bin/bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")" && pwd)"
cd "$ROOT"
THEOS="${THEOS:-/var/minis/shared/toolchains/theos}"
export THEOS
SCHEME="${1:-rootless}"
case "$SCHEME" in
  rootless) export THEOS_PACKAGE_SCHEME=rootless ;;
  rootful) export THEOS_PACKAGE_SCHEME=rootful ;;
  roothide) export THEOS_PACKAGE_SCHEME=roothide ;;
  *) printf 'Usage: %s [rootless|rootful|roothide]\n' "$0" >&2; exit 2 ;;
esac
LDID_DIR="/var/minis/shared/toolchains/ld64-arm64e/bin"
if [ -x "$LDID_DIR/ldid" ]; then PATH="$LDID_DIR:$PATH"; export PATH; fi
[ -f "$THEOS/makefiles/common.mk" ] || { echo "Theos not found at $THEOS" >&2; exit 2; }
make clean
make package
printf '\nPackages produced:\n'
for package in packages/*.deb; do [ -f "$package" ] && printf '%s\n' "$package"; done
