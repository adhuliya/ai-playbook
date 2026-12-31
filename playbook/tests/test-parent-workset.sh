#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
WORKSET_TOOL="$REPO_ROOT/.agents/skills/dev-parent/scripts/workset.py"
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

PATH_A="$(python3 "$WORKSET_TOOL" path --root "$AGGREGATE" --branch 'work/42/selector')"
PATH_B="$(python3 "$WORKSET_TOOL" path --root "$AGGREGATE" --branch 'work-42-selector')"
[[ "$PATH_A" != "$PATH_B" ]] || fail 'branch slugs that normalize alike collided'
[[ "$PATH_A" == *'/branches/work-42-selector-'*.md ]] || fail 'workset filename is not readable'
DISCOVERY="$(python3 "$WORKSET_TOOL" discover --root "$AGGREGATE")"
python3 - "$DISCOVERY" <<'PY'
import json, sys
items = json.loads(sys.argv[1])
paths = {item["path"]: item["role"] for item in items}
assert paths["."] == "aggregate"
assert paths["modules/exclusive"] == "exclusive-parent"
assert paths["modules/exclusive/modules/project"] == "project"
PY
pass 'workset path and nested participant discovery'

python3 - "$PATH_A" "$AGGREGATE" "$AGGREGATE_BASE" "$EXCLUSIVE_BASE" "$PROJECT_BASE" <<'PY'
import json, subprocess, sys
from pathlib import Path

file = Path(sys.argv[1])
root = Path(sys.argv[2]).resolve()
aggregate_base, exclusive_base, project_base = sys.argv[3:]
common = subprocess.run(["git", "-C", str(root), "rev-parse", "--git-common-dir"], check=True, text=True, capture_output=True).stdout.strip()
if not Path(common).is_absolute(): common = str((root / common).resolve())
head = subprocess.run(["git", "-C", str(root), "rev-parse", "HEAD"], check=True, text=True, capture_output=True).stdout.strip()
data = {
    "schema_version": 1,
    "feature": {"name": "Selector", "description": "Exercise nested workset discovery."},
    "aggregate": {
        "branch": "work/42/selector", "base_branch": aggregate_base,
        "worktree_root": str(root), "git_common_dir": common, "head": head,
    },
    "participants": [
        {"path": ".", "role": "aggregate", "purpose": "", "branch": "work/42/selector", "base_branch": aggregate_base, "changes": ["gitlink"]},
        {"path": "modules/exclusive", "role": "exclusive-parent", "purpose": "", "branch": "work/42/selector", "base_branch": exclusive_base, "changes": ["gitlink"]},
        {"path": "modules/exclusive/modules/project", "role": "project", "purpose": "", "branch": "work/42/selector", "base_branch": project_base, "changes": ["content"]},
    ],
    "membership_changes": [], "observed": {},
}
file.parent.mkdir(parents=True, exist_ok=True)
file.write_text("# Feature workset: Selector\n\nExercise nested workset discovery.\n\n```json\n" + json.dumps(data, indent=2) + "\n```\n", encoding="utf-8")
PY

python3 "$WORKSET_TOOL" validate "$PATH_A" --root "$AGGREGATE" | grep -q 'OK: workset is valid' || fail 'workset validation'
python3 "$WORKSET_TOOL" refresh "$PATH_A" --root "$AGGREGATE" | grep -q 'Refreshed observed state' || fail 'workset refresh'
python3 - "$PATH_A" <<'PY'
import json, re, sys
from pathlib import Path
match = re.search(r"(?s)```json\s*\n(.*?)\n```", Path(sys.argv[1]).read_text(encoding="utf-8"))
data = json.loads(match.group(1))
observed = data["observed"]
assert observed["."]["initialized"]
assert observed["modules/exclusive"]["parent_pinned_commit"]
project = observed["modules/exclusive/modules/project"]
assert project["declared_base_branch"] == data["participants"][2]["base_branch"], project
assert project["parent_pinned_commit"]
assert project["current_branch"] == data["participants"][2]["branch"]
assert project["head"] != project["parent_pinned_commit"]
assert project["dirty"] is False
assert project["base_branch"]["remote_checks"][0]["branch_exists"] is True, project["base_branch"]
assert project["intended_branch"]["local_exists"] is True
assert project["intended_branch"]["remote_checks"][0]["branch_exists"] is True
assert project["intended_branch"]["comparisons"][0]["diverged"] is True
assert project["current_comparison"]["diverged"] is True
PY
pass 'workset validation and refreshed branch/base/gitlink observations'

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
