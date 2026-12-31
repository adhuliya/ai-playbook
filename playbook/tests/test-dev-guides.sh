#!/usr/bin/env bash
set -eu
repo=$(cd "$(dirname "$0")/../.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/dev-guides-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
script=$repo/.agents/skills/dev-guides/scripts/find-guides.sh
parent=$tmp/parent
module=$parent/modules/project
mkdir -p "$parent/.dev-notes/dev-guides/modules/project/src" "$module/.dev-notes/dev-guides/src" "$module/src/deep" "$module/other" "$tmp/install/dev-guides"
printf 'PARENT ROOT CONTENT\n' > "$parent/.dev-notes/dev-guides/dev-guide.md"
printf 'PARENT SRC CONTENT\n' > "$parent/.dev-notes/dev-guides/modules/project/src/dev-guide.md"
printf 'MODULE SRC CONTENT\n' > "$module/.dev-notes/dev-guides/src/dev-guide.md"
cp -R "$repo/.agents/skills/dev-guides/." "$tmp/install/dev-guides/"
installed=$tmp/install/dev-guides/scripts/find-guides.sh
bash -n "$script"
output=$(cd "$parent" && bash "$installed" modules/project/src/deep/a.txt "$module/src/deep/b.txt" modules/project/other/x.txt)
case $output in *'MODULE SRC CONTENT'*'PARENT ROOT CONTENT'*) ;; *) printf 'Missing or wrong guides:\n%s\n' "$output" >&2; exit 1;; esac
[ "$(printf '%s\n' "$output" | grep -c '^MODULE SRC CONTENT$')" -eq 1 ]
[ "$(printf '%s\n' "$output" | grep -c '^PARENT ROOT CONTENT$')" -eq 1 ]
printf '%s\n' "$output" | grep -Fq 'modules/project/src/deep/a.txt'
printf '%s\n' "$output" | grep -Fq "$module/src/deep/b.txt"
if printf '%s\n' "$output" | grep -q 'PARENT SRC CONTENT'; then printf 'Closer guide home did not win tie\n' >&2; exit 1; fi
rm "$module/.dev-notes/dev-guides/src/dev-guide.md"
output=$(bash "$installed" "$module/src/deep/a.txt")
printf '%s\n' "$output" | grep -q '^PARENT SRC CONTENT$'
mkdir -p "$module/.git"
output=$(cd "$module" && bash "$installed" src/deep/a.txt)
printf '%s\n' "$output" | grep -q '^PARENT SRC CONTENT$'
if [ ! -r /.dev-notes/dev-guides/dev-guide.md ]; then
  output=$(bash "$installed" /__dev_guides_test_missing__/file)
  printf '%s\n' "$output" | grep -q '^No guide: /__dev_guides_test_missing__/file$'
fi
mkdir -p "$module/locked"
chmod 000 "$module/locked"
if [ ! -r "$module/locked" ]; then
  output=$(bash "$installed" "$module/locked/file" 2>"$tmp/errors")
  [ ! -s "$tmp/errors" ]
  printf '%s\n' "$output" | grep -q '^PARENT ROOT CONTENT$'
fi
chmod 700 "$module/locked"
if bash "$installed" >/dev/null 2>&1; then printf 'Missing arguments accepted\n' >&2; exit 1; fi
printf 'dev-guides lookup tests passed\n'
