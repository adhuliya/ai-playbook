#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
BASH_WORKSET="$REPO_ROOT/.agents/skills/dev-parent/scripts/workset.sh"
TEMPLATE="$REPO_ROOT/.agents/skills/dev-parent/templates/PARENT.md"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/dev-parent-workset.XXXXXX")"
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
  local root="$1" kind="$2"
  mkdir -p "$root/playbook/parent"
  python3 - "$TEMPLATE" "$root/playbook/parent/PARENT.md" "$kind" <<'PY'
from pathlib import Path
import sys

template, output, kind = sys.argv[1:]
text = Path(template).read_text(encoding="utf-8").replace("| kind | exclusive |", f"| kind | {kind} |")
Path(output).write_text(text, encoding="utf-8")
PY
}

PROJECT="$TMP/project"
EXCLUSIVE="$TMP/exclusive"
AGGREGATE="$TMP/aggregate"
REMOTE="$TMP/project.git"

init_repo "$PROJECT"
printf '%s\n' 'project fixture' >"$PROJECT/source.txt"
git -C "$PROJECT" add source.txt
git -C "$PROJECT" commit -qm 'project fixture'
PROJECT_BASE="$(git -C "$PROJECT" branch --show-current)"
git init -q --bare "$REMOTE"
git -C "$PROJECT" remote add origin "$REMOTE"
git -C "$PROJECT" push -qu origin "$PROJECT_BASE"
git -C "$PROJECT" switch -qc 'work/42/selector'
printf '%s\n' 'remote feature' >"$PROJECT/remote-feature.txt"
git -C "$PROJECT" add remote-feature.txt
git -C "$PROJECT" commit -qm 'remote feature branch'
git -C "$PROJECT" push -qu origin 'work/42/selector'
git -C "$PROJECT" switch -q "$PROJECT_BASE"

init_repo "$EXCLUSIVE"
cp "$REPO_ROOT/.gitignore" "$EXCLUSIVE/.gitignore"
mkdir -p "$EXCLUSIVE/.dev-notes" "$EXCLUSIVE/modules"
: >"$EXCLUSIVE/.dev-notes/.gitkeep"
: >"$EXCLUSIVE/modules/.gitkeep"
write_manifest "$EXCLUSIVE" exclusive
git -C "$EXCLUSIVE" add .gitignore playbook/parent/PARENT.md .dev-notes modules
git -C "$EXCLUSIVE" commit -qm 'initialize exclusive parent'
git -C "$EXCLUSIVE" -c protocol.file.allow=always submodule add --name project "$PROJECT" modules/project >/dev/null
git -C "$EXCLUSIVE" config -f .gitmodules submodule.project.branch "$PROJECT_BASE"
git -C "$EXCLUSIVE" add .gitmodules modules/project
git -C "$EXCLUSIVE" commit -qm 'add project child'
EXCLUSIVE_BASE="$(git -C "$EXCLUSIVE" branch --show-current)"

init_repo "$AGGREGATE"
cp "$REPO_ROOT/.gitignore" "$AGGREGATE/.gitignore"
mkdir -p "$AGGREGATE/.dev-notes" "$AGGREGATE/modules"
: >"$AGGREGATE/.dev-notes/.gitkeep"
: >"$AGGREGATE/modules/.gitkeep"
write_manifest "$AGGREGATE" aggregate
git -C "$AGGREGATE" add .gitignore playbook/parent/PARENT.md .dev-notes modules
git -C "$AGGREGATE" commit -qm 'initialize aggregate parent'
git -C "$AGGREGATE" -c protocol.file.allow=always submodule add --name exclusive "$EXCLUSIVE" modules/exclusive >/dev/null
git -C "$AGGREGATE" config -f .gitmodules submodule.exclusive.branch "$EXCLUSIVE_BASE"
git -C "$AGGREGATE" -c protocol.file.allow=always submodule update --init --recursive >/dev/null
git -C "$AGGREGATE" add .gitmodules modules/exclusive
git -C "$AGGREGATE" commit -qm 'add exclusive child'
AGGREGATE_BASE="$(git -C "$AGGREGATE" branch --show-current)"
PROJECT_CHILD="$AGGREGATE/modules/exclusive/modules/project"
git -C "$PROJECT_CHILD" config user.name 'dev-parent test'
git -C "$PROJECT_CHILD" config user.email 'dev-parent-test@example.invalid'
git -C "$PROJECT_CHILD" switch -qc 'work/42/selector'
printf '%s\n' 'local feature' >"$PROJECT_CHILD/local-feature.txt"
git -C "$PROJECT_CHILD" add local-feature.txt
git -C "$PROJECT_CHILD" commit -qm 'local divergent feature branch'
git -C "$PROJECT_CHILD" branch --set-upstream-to=origin/work/42/selector 'work/42/selector' >/dev/null

PATH_A="$(/bin/bash "$BASH_WORKSET" path --root "$AGGREGATE" --branch 'work/42/selector')"
PATH_B="$(/bin/bash "$BASH_WORKSET" path --root "$AGGREGATE" --branch 'work-42-selector')"
[[ "$PATH_A" != "$PATH_B" ]] || fail 'branch slugs that normalize alike collided'
[[ "$PATH_A" == *'/branches/work-42-selector-27dad13b7982.md' ]] || fail 'workset filename digest differs'
BASH_PATH=$PATH_A
mkdir -p "$TMP/hash-fallback"
printf '#!/bin/sh\nexit 1\n' > "$TMP/hash-fallback/sha256sum"
chmod +x "$TMP/hash-fallback/sha256sum"
FALLBACK_PATH="$(PATH="$TMP/hash-fallback:$PATH" /bin/bash "$BASH_WORKSET" path --root "$AGGREGATE" --branch 'work/42/selector')"
[[ "$FALLBACK_PATH" == "$PATH_A" ]] || fail 'Bash SHA-256 fallback differs'
BASH_DISCOVERY="$(/bin/bash "$BASH_WORKSET" discover --root "$AGGREGATE")"
printf '%s\n' "$BASH_DISCOVERY" | grep -Fq $'modules/exclusive\texclusive-parent\tyes' || fail 'Bash exclusive-parent discovery'
printf '%s\n' "$BASH_DISCOVERY" | grep -Fq $'modules/exclusive/modules/project\tproject\tyes' || fail 'Bash project discovery'
pass 'workset path and nested participant discovery'

mkdir -p "$(dirname "$BASH_PATH")"
cat > "$BASH_PATH" <<EOF
# Feature workset: Selector

\`\`\`workset
[workset]
    version = 1
[feature]
    name = Selector
    description = Exercise nested workset discovery.
[aggregate]
    branch = work/42/selector
    baseBranch = $AGGREGATE_BASE
    worktree = $AGGREGATE
    gitCommonDir = $AGGREGATE/.git
    head = $(git -C "$AGGREGATE" rev-parse HEAD)
[participant "1"]
    path = .
    role = aggregate
    branch = work/42/selector
    baseBranch = $AGGREGATE_BASE
    changes = gitlink
[participant "2"]
    path = modules/exclusive
    role = exclusive-parent
    branch = work/42/selector
    baseBranch = $EXCLUSIVE_BASE
    changes = gitlink
[participant "3"]
    path = modules/exclusive/modules/project
    role = project
    branch = work/42/selector
    baseBranch = $PROJECT_BASE
    changes = content
\`\`\`
EOF
/bin/bash "$BASH_WORKSET" validate "$BASH_PATH" --root "$AGGREGATE" >/dev/null || fail 'text workset validation'
/bin/bash "$BASH_WORKSET" refresh "$BASH_PATH" --root "$AGGREGATE" >/dev/null || fail 'Bash refresh'
grep -Fq $'participant\tmodules/exclusive/modules/project\tinitialized=yes' "$BASH_PATH" || fail 'Bash observed project'
grep -Fq $'upstream-comparison\tmodules/exclusive/modules/project\tahead=1\tbehind=1\tdiverged=yes' "$BASH_PATH" || fail 'Bash divergence observation'
grep -Fq $'remote-check\tmodules/exclusive/modules/project\tintended\torigin\tyes' "$BASH_PATH" || fail 'Bash remote observation'
grep -Fq $'parent\tmodules/exclusive/modules/project\tdeclared-base=' "$BASH_PATH" || fail 'Bash parent observation'
/bin/bash "$BASH_WORKSET" refresh "$BASH_PATH" --root "$AGGREGATE" >/dev/null || fail 'Bash repeat refresh'
[[ "$(grep -c '^\`\`\`observed' "$BASH_PATH")" == 1 ]] || fail 'Bash duplicate observation block'
remote_url="$(git -C "$PROJECT_CHILD" remote get-url origin)"
git -C "$PROJECT_CHILD" remote set-url origin "$TMP/no-such-remote"
/bin/bash "$BASH_WORKSET" refresh "$BASH_PATH" --root "$AGGREGATE" >/dev/null || fail 'Bash refresh with unavailable remote'
grep -Fq $'remote-check\tmodules/exclusive/modules/project\tintended\torigin\tunknown' "$BASH_PATH" || fail 'unavailable remote not reported as unknown'
git -C "$PROJECT_CHILD" remote set-url origin "$remote_url"
cp "$BASH_PATH" "$TMP/safe-workset"
printf '\n%s\n%s\n' '```observed' '```' >> "$BASH_PATH"
cp "$BASH_PATH" "$TMP/duplicate-observed"
if /bin/bash "$BASH_WORKSET" refresh "$BASH_PATH" --root "$AGGREGATE" >/dev/null 2>&1; then fail 'duplicate observed block accepted'; fi
cmp -s "$BASH_PATH" "$TMP/duplicate-observed" || fail 'failed refresh modified workset'
cp "$TMP/safe-workset" "$BASH_PATH"


if /bin/bash "$BASH_WORKSET" validate "$BASH_PATH" --root "$EXCLUSIVE" >/dev/null 2>&1; then fail 'wrong aggregate accepted'; fi
# Validation must reject duplicate safety-critical fields.
awk '/^    role = aggregate$/ {print; print; next} {print}' "$BASH_PATH" > "$TMP/duplicate-workset"
cp "$TMP/duplicate-workset" "$BASH_PATH"
if /bin/bash "$BASH_WORKSET" validate "$BASH_PATH" --root "$AGGREGATE" >/dev/null 2>&1; then fail 'duplicate role accepted'; fi
rm "$BASH_PATH"
pass 'Bash text workset validation and identity gates'


python3 - "$REPO_ROOT/.agents/skills/dev-parent/commands/start-feature.md" <<'PY'
from pathlib import Path
import sys

card = Path(sys.argv[1]).read_text(encoding="utf-8")
assert "reuse the old branch while it exists" in card
assert "merged and deleted" in card
assert "missing without both facts confirmed, stop for recovery" in card
assert "Stop on dirty/divergent state" in card
assert "Ask the user to confirm this preview before mutation" in card
assert "Do not commit or push" in card
print("PASS: feature startup includes branch reuse, preflight, preview, and mutation gates")
PY
