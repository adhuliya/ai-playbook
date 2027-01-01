#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
BASH_WORKSET="$REPO_ROOT/.agents/skills/dev-parent/scripts/workset.sh"
TEMPLATE="$REPO_ROOT/.agents/skills/dev-parent/templates/PARENT.md"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/dev-parent-membership.XXXXXX")"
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

PARENT="$TMP/aggregate"
CHILD="$TMP/new-child"
init_repo "$PARENT"
cp "$REPO_ROOT/.gitignore" "$PARENT/.gitignore"
mkdir -p "$PARENT/.dev-notes" "$PARENT/modules" "$PARENT/playbook/parent"
: >"$PARENT/.dev-notes/.gitkeep"
: >"$PARENT/modules/.gitkeep"
python3 - "$TEMPLATE" "$PARENT/playbook/parent/PARENT.md" <<'PY'
from pathlib import Path
import sys
text = Path(sys.argv[1]).read_text(encoding="utf-8").replace("| kind | exclusive |", "| kind | aggregate |")
Path(sys.argv[2]).write_text(text, encoding="utf-8")
PY
git -C "$PARENT" add .gitignore .dev-notes modules playbook/parent/PARENT.md
git -C "$PARENT" commit -qm 'initialize aggregate fixture'
PARENT_BRANCH="$(git -C "$PARENT" branch --show-current)"

init_repo "$CHILD"
printf '%s\n' 'child' >"$CHILD/child.txt"
git -C "$CHILD" add child.txt
git -C "$CHILD" commit -qm 'child fixture'
CHILD_BRANCH="$(git -C "$CHILD" branch --show-current)"
WORKSET_PATH="$(/bin/bash "$BASH_WORKSET" path --root "$PARENT" --branch "$PARENT_BRANCH")"
TEXT_WORKSET="$TMP/text/$(basename "$WORKSET_PATH")"
mkdir -p "$(dirname "$TEXT_WORKSET")"
write_text_workset() {
  local add_state=$1 remove_state=${2:-}
  cat > "$TEXT_WORKSET" <<EOF
# Feature workset: Membership
\`\`\`workset
[workset]
    version = 1
[feature]
    name = Membership
    description = Membership fixture
[aggregate]
    branch = $PARENT_BRANCH
    baseBranch = $PARENT_BRANCH
    worktree = $PARENT
    gitCommonDir = $PARENT/.git
    head = $(git -C "$PARENT" rev-parse HEAD)
[participant "1"]
    path = .
    role = aggregate
    branch = $PARENT_BRANCH
    baseBranch = $PARENT_BRANCH
    changes = content
[membership "1"]
    owner = .
    child = modules/new
    action = add
    timestamp = 2026-12-31T00:00:00Z
    state = $add_state
    url = $CHILD
    defaultBranch = $CHILD_BRANCH
EOF
  if [[ -n "$remove_state" ]]; then
    cat >> "$TEXT_WORKSET" <<EOF
[membership "2"]
    owner = .
    child = modules/new
    action = remove
    timestamp = 2026-12-31T00:01:00Z
    state = $remove_state
EOF
  fi
  printf '%s\n' '```' >> "$TEXT_WORKSET"
}
write_text_workset proposed
bash_before="$(/bin/bash "$BASH_WORKSET" membership-status "$TEXT_WORKSET" --root "$PARENT")"
printf '%s\n' "$bash_before" | awk -F '\t' 'NR==2 {exit !($3=="add" && $5=="no" && $10=="yes")}' || fail 'Bash proposed add'

git -C "$PARENT" -c protocol.file.allow=always submodule add --name new --branch "$CHILD_BRANCH" "$CHILD" modules/new >/dev/null
write_text_workset applied
bash_after="$(/bin/bash "$BASH_WORKSET" membership-status "$TEXT_WORKSET" --root "$PARENT")"
printf '%s\n' "$bash_after" | awk -F '\t' 'NR==2 {exit !($5=="yes" && $8!="-" && $10=="yes")}' || fail 'Bash applied add'
pass 'membership add proposal and applied state'
git -C "$PARENT" commit -qm 'record added child membership'

write_text_workset applied proposed
bash_before_remove="$(/bin/bash "$BASH_WORKSET" membership-status "$TEXT_WORKSET" --root "$PARENT")"
printf '%s\n' "$bash_before_remove" | awk -F '\t' 'NR==2 && $11!="yes" {exit 1} NR==3 {exit !($3=="remove" && $10=="yes")}' || fail 'Bash proposed removal'
git -C "$PARENT" rm -- modules/new >/dev/null
write_text_workset applied applied
bash_removed="$(/bin/bash "$BASH_WORKSET" membership-status "$TEXT_WORKSET" --root "$PARENT")"
printf '%s\n' "$bash_removed" | awk -F '\t' 'NR==2 && $11!="yes" {exit 1} NR==3 {exit !($3=="remove" && $10=="yes")}' || fail 'Bash applied removal'
pass 'membership removal history and applied state'

python3 - "$REPO_ROOT/.agents/skills/dev-parent/commands/update-membership.md" "$REPO_ROOT/.agents/skills/dev-parent/commands/integrate-feature.md" <<'PY'
from pathlib import Path
import sys

membership = Path(sys.argv[1]).read_text(encoding="utf-8")
integration = Path(sys.argv[2]).read_text(encoding="utf-8")
assert "UTC timestamp" in membership and "ask to confirm it" in membership
assert "git rm -- <path>" in membership and "membership-status" in membership
assert "deepest participant path to `.`" in integration
assert "published or the child’s integration workflow is complete" in integration
assert "confirm the complete safe set" in integration
assert "Do not push" in integration and "Stop on a merge conflict" in integration
print("PASS: membership and integration cards preserve preview and conflict gates")
PY
