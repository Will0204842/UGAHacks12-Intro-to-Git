#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
WORKSPACE="$ROOT/case-workspace"
command -v git >/dev/null 2>&1 || { echo 'Git is not installed.' >&2; exit 1; }
[ ! -e "$WORKSPACE" ] && [ ! -L "$WORKSPACE" ] || { echo 'case-workspace already exists.' >&2; exit 1; }
[ -f "$ROOT/starter_site/index.html" ] && [ -f "$ROOT/starter_site/assets/detective-mascot.png" ] || { echo 'Starter site is incomplete.' >&2; exit 1; }
# Only this setup process ignores personal Git configuration.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
TMP="$(mktemp -d "$ROOT/.setup.XXXXXXXX")"
trap 'rm -rf -- "$TMP"' EXIT
configure() {
  local repo="$1" name="$2" email="$3"
  git -C "$repo" config user.name "$name"
  git -C "$repo" config user.email "$email"
  git -C "$repo" config commit.gpgsign false
  git -C "$repo" config core.hooksPath .git/hooks
  git -C "$repo" config core.fileMode false
  git -C "$repo" config core.autocrlf false
  git -C "$repo" config pull.rebase false
  git -C "$repo" config pull.ff true
  git -C "$repo" config merge.ff true
  git -C "$repo" config merge.conflictStyle merge
  git -C "$repo" config core.pager cat
  git -C "$repo" remote set-url origin ../central.git
}
git -c init.templateDir= init --bare --initial-branch=main "$TMP/central.git" >/dev/null
git -c init.templateDir= clone "$TMP/central.git" "$TMP/presenter"
configure "$TMP/presenter" 'UGAHacks Presenter' 'presenter@ugahacks.example'
cp -R "$ROOT/starter_site/." "$TMP/presenter/"
git -C "$TMP/presenter" add .
git -C "$TMP/presenter" commit -m 'Start the investigation'
git -C "$TMP/presenter" push -u origin main
git -c init.templateDir= clone "$TMP/central.git" "$TMP/teammate"
configure "$TMP/teammate" 'UGAHacks Teammate' 'teammate@ugahacks.example'
printf '%s\n' 'ugahacks12-git-demo-v2' > "$TMP/.ugahacks-demo"
[ ! -e "$WORKSPACE" ] && [ ! -L "$WORKSPACE" ] || { echo 'case-workspace appeared during setup.' >&2; exit 1; }
mv "$TMP" "$WORKSPACE"
trap - EXIT
printf '\nREADY: %s\n' "$WORKSPACE"
