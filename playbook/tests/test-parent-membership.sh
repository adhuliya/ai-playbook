#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
WORKSET_TOOL="$REPO_ROOT/.agents/skills/dev-parent/scripts/workset.py"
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
WORKSET_PATH="$(python3 "$WORKSET_TOOL" path --root "$PARENT" --branch "$PARENT_BRANCH")"

python3 - "$WORKSET_PATH" "$PARENT" "$PARENT_BRANCH" "$CHILD" "$CHILD_BRANCH" <<'PY'
import json, subprocess, sys
from pathlib import Path

path = Path(sys.argv[1])
root = Path(sys.argv[2]).resolve()
parent_branch, url, child_branch = sys.argv[3:]
common = subprocess.run(["git", "-C", str(root), "rev-parse", "--git-common-dir"], check=True, text=True, capture_output=True).stdout.strip()
if not Path(common).is_absolute(): common = str((root / common).resolve())
head = subprocess.run(["git", "-C", str(root), "rev-parse", "HEAD"], check=True, text=True, capture_output=True).stdout.strip()
data = {
    "schema_version": 1,
    "feature": {"name": "Membership", "description": "Exercise proposed and applied membership state."},
    "aggregate": {"branch": parent_branch, "base_branch": parent_branch, "worktree_root": str(root), "git_common_dir": common, "head": head},
    "participants": [{"path": ".", "role": "aggregate", "purpose": "", "branch": parent_branch, "base_branch": parent_branch, "changes": ["content"]}],
    "membership_changes": [{
        "owner_path": ".", "child_path": "modules/new", "action": "add",
        "timestamp": "2026-12-31T00:00:00Z", "state": "proposed",
        "url": url, "default_branch": child_branch,
    }],
    "observed": {},
}
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text("# Feature workset: Membership\n\nMembership fixture.\n\n```json\n" + json.dumps(data, indent=2) + "\n```\n", encoding="utf-8")
PY

python3 "$WORKSET_TOOL" validate "$WORKSET_PATH" --root "$PARENT" >/dev/null || fail 'proposed add validation'
before="$(python3 "$WORKSET_TOOL" membership-status "$WORKSET_PATH" --root "$PARENT")"
python3 - "$before" <<'PY'
import json, sys
entry = json.loads(sys.argv[1])[0]
assert entry["action"] == "add" and entry["matches_state"] is True and not entry["configured"]
PY
git -C "$PARENT" -c protocol.file.allow=always submodule add --name new --branch "$CHILD_BRANCH" "$CHILD" modules/new >/dev/null
python3 - "$WORKSET_PATH" <<'PY'
import json, re, sys
from pathlib import Path
path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
match = re.search(r"(?s)```json\s*\n(.*?)\n```", text)
data = json.loads(match.group(1))
data["membership_changes"][0]["state"] = "applied"
path.write_text(text[:match.start(1)] + json.dumps(data, indent=2) + text[match.end(1):], encoding="utf-8")
PY
after_add="$(python3 "$WORKSET_TOOL" membership-status "$WORKSET_PATH" --root "$PARENT")"
python3 - "$after_add" <<'PY'
import json, sys
entry = json.loads(sys.argv[1])[0]
assert entry["matches_state"] is True and entry["configured"] and entry["index_gitlink"]
PY
pass 'membership add proposal and applied state'
git -C "$PARENT" commit -qm 'record added child membership'

python3 - "$WORKSET_PATH" <<'PY'
import json, re, sys
from pathlib import Path
path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
match = re.search(r"(?s)```json\s*\n(.*?)\n```", text)
data = json.loads(match.group(1))
data["membership_changes"].append({
    "owner_path": ".", "child_path": "modules/new", "action": "remove",
    "timestamp": "2026-12-31T00:01:00Z", "state": "proposed",
})
path.write_text(text[:match.start(1)] + json.dumps(data, indent=2) + text[match.end(1):], encoding="utf-8")
PY
before_remove="$(python3 "$WORKSET_TOOL" membership-status "$WORKSET_PATH" --root "$PARENT")"
python3 - "$before_remove" <<'PY'
import json, sys
entries = json.loads(sys.argv[1])
assert entries[0]["superseded"] and entries[0]["matches_state"] is None
assert entries[1]["action"] == "remove" and entries[1]["matches_state"] is True
PY
git -C "$PARENT" rm -- modules/new >/dev/null
python3 - "$WORKSET_PATH" <<'PY'
import json, re, sys
from pathlib import Path
path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
match = re.search(r"(?s)```json\s*\n(.*?)\n```", text)
data = json.loads(match.group(1))
data["membership_changes"][1]["state"] = "applied"
path.write_text(text[:match.start(1)] + json.dumps(data, indent=2) + text[match.end(1):], encoding="utf-8")
PY
after_remove="$(python3 "$WORKSET_TOOL" membership-status "$WORKSET_PATH" --root "$PARENT")"
python3 - "$after_remove" <<'PY'
import json, sys
entries = json.loads(sys.argv[1])
assert entries[0]["superseded"]
assert entries[1]["state"] == "applied" and entries[1]["matches_state"] is True
PY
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
