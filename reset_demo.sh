#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
WORKSPACE="$ROOT/case-workspace"
if [ -e "$WORKSPACE" ] || [ -L "$WORKSPACE" ]; then
  [ ! -L "$WORKSPACE" ] && [ -d "$WORKSPACE" ] && [ ! -L "$WORKSPACE/.ugahacks-demo" ] && [ -f "$WORKSPACE/.ugahacks-demo" ] && [ "$(cat "$WORKSPACE/.ugahacks-demo")" = 'ugahacks12-git-demo-v2' ] || { echo 'Refusing to move an unrecognized workspace.' >&2; exit 1; }
  ARCHIVE="$(mktemp -d "$ROOT/.demo-archive.XXXXXXXX")"
  mv "$WORKSPACE" "$ARCHIVE/case-workspace"
  printf 'Previous demo preserved at %s\n' "$ARCHIVE/case-workspace"
fi
bash "$ROOT/setup_demo.sh"
