#!/usr/bin/env bash
# Production builds: obfuscation + split debug info + tree-shake icons.
# Usage: ./tool/build_release.sh apk|appbundle|ipa
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

CMD="${1:-}"
SYMS="$ROOT/build/symbols"
mkdir -p "$SYMS"

FLAGS=(
  --release
  --obfuscate
  --split-debug-info="$SYMS"
  --tree-shake-icons
)

case "$CMD" in
  apk)
    flutter build apk "${FLAGS[@]}"
    ;;
  appbundle|bundle|aab)
    flutter build appbundle "${FLAGS[@]}"
    ;;
  ipa|ios)
    flutter build ipa "${FLAGS[@]}"
    ;;
  *)
    echo "Usage: $0 apk|appbundle|ipa" >&2
    exit 1
    ;;
esac

echo "Debug symbols: $SYMS (store securely; needed for crash de-obfuscation)"
