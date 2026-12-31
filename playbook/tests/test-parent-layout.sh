#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEMPLATE="$REPO_ROOT/.agents/skills/dev-parent/templates/PARENT.md"
CHECKER="$REPO_ROOT/.agents/skills/dev-parent/scripts/check_parent.py"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/dev-parent-layout.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
pass() { printf 'PASS: %s\n' "$*"; }

init_repo() {
  local root="$1"
  mkdir -p "$root"
  git -C "$root" init -q
  git -C "$root" config user.name 'dev-parent test'
  git -C "$root" config user.email 'dev-parent-test@example.invalid'
}

write_manifest() {
  local root="$1" kind="$2" version="$3"
  python3 - "$TEMPLATE" "$root/playbook/parent/PARENT.md" "$kind" "$version" <<'PY'
from pathlib import Path
import sys

template = Path(sys.argv[1])
output = Path(sys.argv[2])
kind, version = sys.argv[3:5]
text = template.read_text(encoding="utf-8")
text = text.replace("| dev-parent | 1 |", f"| dev-parent | {version} |")
text = text.replace("| kind | exclusive |", f"| kind | {kind} |")
Path(output).write_text(text, encoding="utf-8")
PY
}

[[ ! -e "$REPO_ROOT/playbook/parent" ]] || fail 'vanilla playbook contains parent metadata directory'
pass 'vanilla playbook has no parent metadata directory'

PROJECT="$TMP/project"
EXCLUSIVE="$TMP/exclusive"
AGGREGATE="$TMP/aggregate"

init_repo "$PROJECT"
printf '%s\n' 'project fixture' >"$PROJECT/source.txt"
git -C "$PROJECT" add source.txt
git -C "$PROJECT" commit -qm 'project fixture'

init_repo "$EXCLUSIVE"
cp "$REPO_ROOT/.gitignore" "$EXCLUSIVE/.gitignore"
mkdir -p "$EXCLUSIVE/.dev-notes" "$EXCLUSIVE/modules" "$EXCLUSIVE/playbook/parent"
: >"$EXCLUSIVE/.dev-notes/.gitkeep"
: >"$EXCLUSIVE/modules/.gitkeep"
write_manifest "$EXCLUSIVE" exclusive 1
git -C "$EXCLUSIVE" add .gitignore playbook/parent/PARENT.md .dev-notes modules
git -C "$EXCLUSIVE" commit -qm 'initialize exclusive parent'
git -C "$EXCLUSIVE" -c protocol.file.allow=always submodule add "$PROJECT" modules/project >/dev/null
python3 "$CHECKER" --root "$EXCLUSIVE" | grep -q 'OK: parent layout is valid' || fail 'exclusive parent check'
git -C "$EXCLUSIVE" submodule status | grep -q 'modules/project' || fail 'exclusive project child missing'
git -C "$EXCLUSIVE" add .gitmodules modules/project
git -C "$EXCLUSIVE" commit -qm 'add project child'
pass 'exclusive parent contains project submodule'

init_repo "$AGGREGATE"
cp "$REPO_ROOT/.gitignore" "$AGGREGATE/.gitignore"
mkdir -p "$AGGREGATE/.dev-notes" "$AGGREGATE/modules" "$AGGREGATE/playbook/parent"
: >"$AGGREGATE/.dev-notes/.gitkeep"
: >"$AGGREGATE/modules/.gitkeep"
write_manifest "$AGGREGATE" aggregate 1
git -C "$AGGREGATE" add .gitignore playbook/parent/PARENT.md .dev-notes modules
git -C "$AGGREGATE" commit -qm 'initialize aggregate parent'
git -C "$AGGREGATE" -c protocol.file.allow=always submodule add "$EXCLUSIVE" modules/exclusive >/dev/null
git -C "$AGGREGATE" -c protocol.file.allow=always submodule update --init --recursive >/dev/null
python3 "$CHECKER" --root "$AGGREGATE" | grep -q 'OK: parent layout is valid' || fail 'aggregate parent check'
git -C "$AGGREGATE" submodule status | grep -q 'modules/exclusive' || fail 'aggregate exclusive child missing'
test -f "$AGGREGATE/modules/exclusive/modules/project/source.txt" || fail 'nested project not reachable'
pass 'aggregate parent contains exclusive parent and nested project'

child_status_before="$(git -C "$AGGREGATE/modules/exclusive" status --porcelain)"
write_manifest "$AGGREGATE" aggregate 2
set +e
unsupported="$(python3 "$CHECKER" --root "$AGGREGATE" 2>&1)"
unsupported_status=$?
set -e
[[ "$unsupported_status" -ne 0 ]] || fail 'unsupported parent version was accepted'
[[ "$unsupported" == *'unsupported dev-parent version'* ]] || fail 'version gate did not report unsupported version'
[[ "$(git -C "$AGGREGATE/modules/exclusive" status --porcelain)" == "$child_status_before" ]] || \
  fail 'version check changed the exclusive child'
pass 'unsupported parent version stops before child writes'
