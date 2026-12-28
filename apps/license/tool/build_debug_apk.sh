#!/usr/bin/env bash
# Smaller debug APK: tree-shake icons (Dart tree-shaking still limited vs release AOT).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
flutter build apk --debug --tree-shake-icons "$@"
