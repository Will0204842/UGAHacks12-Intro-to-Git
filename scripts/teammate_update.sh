#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEAM="$ROOT/case-workspace/teammate"
[ -f "$ROOT/case-workspace/.ugahacks-demo" ] && [ -d "$TEAM/.git" ] || { echo 'Demo is not initialized.' >&2; exit 1; }
cd "$TEAM"
[ "$(git branch --show-current)" = main ] && [ -z "$(git status --porcelain)" ] || { echo 'Teammate must be clean and on main.' >&2; exit 1; }
git fetch origin
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo 'Teammate must be synchronized with origin/main.' >&2; exit 1; }
OLD='data-state="open" id="case-update">INVESTIGATION OPEN'
NEW='data-state="clue" id="case-update">HIDDEN CLUE DISCOVERED'
[ "$(grep -Fc "$OLD" index.html)" = 1 ] || { echo 'Original status not found.' >&2; exit 1; }
sed "s/$OLD/$NEW/" index.html > index.html.tmp
mv index.html.tmp index.html
git add index.html
git commit -m 'Discover hidden clue'
git push origin main
