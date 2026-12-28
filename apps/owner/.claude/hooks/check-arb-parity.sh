#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
AR_FILE="$ROOT_DIR/lib/l10n/app_ar.arb"
EN_FILE="$ROOT_DIR/lib/l10n/app_en.arb"

if [[ ! -f "$AR_FILE" || ! -f "$EN_FILE" ]]; then
  exit 0
fi

extract_keys() {
  local file="$1"
  jq -r 'keys[] | select(. != "@@locale" and (startswith("@") | not))' "$file" \
    | sort -u
}

AR_KEYS="$(extract_keys "$AR_FILE" || true)"
EN_KEYS="$(extract_keys "$EN_FILE" || true)"

MISSING_IN_EN="$(comm -23 <(printf "%s\n" "$AR_KEYS") <(printf "%s\n" "$EN_KEYS") || true)"
MISSING_IN_AR="$(comm -13 <(printf "%s\n" "$AR_KEYS") <(printf "%s\n" "$EN_KEYS") || true)"

if [[ -n "${MISSING_IN_EN// }" || -n "${MISSING_IN_AR// }" ]]; then
  {
    echo "WARNING: ARB key mismatch detected between app_ar.arb and app_en.arb."
    if [[ -n "${MISSING_IN_EN// }" ]]; then
      echo ""
      echo "Keys present in app_ar.arb but missing in app_en.arb:"
      printf "%s\n" "$MISSING_IN_EN"
    fi
    if [[ -n "${MISSING_IN_AR// }" ]]; then
      echo ""
      echo "Keys present in app_en.arb but missing in app_ar.arb:"
      printf "%s\n" "$MISSING_IN_AR"
    fi
    echo ""
    echo "Please sync both ARB files before finishing the task."
  } >&2
  exit 1
fi

exit 0
