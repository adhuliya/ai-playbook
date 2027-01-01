#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
SKILL="$REPO_ROOT/.agents/skills/dev-workon/SKILL.md"
PARENT_SKILL="$REPO_ROOT/.agents/skills/dev-parent/SKILL.md"
BRANCH_POLICY="$REPO_ROOT/.agents/skills/dev-workon/policy/parent-branch-context.md"
RESUME_CARD="$REPO_ROOT/.agents/skills/dev-workon/commands/resume-work.md"
SIBLING_CARD="$REPO_ROOT/.agents/skills/dev-workon/commands/create-sibling.md"

python3 - "$SKILL" "$PARENT_SKILL" "$BRANCH_POLICY" "$RESUME_CARD" "$SIBLING_CARD" <<'PY'
from pathlib import Path
import sys

text = Path(sys.argv[1]).read_text(encoding="utf-8")
parent_skill = Path(sys.argv[2]).read_text(encoding="utf-8")
branch_policy = Path(sys.argv[3]).read_text(encoding="utf-8")
resume = Path(sys.argv[4]).read_text(encoding="utf-8")
sibling = Path(sys.argv[5]).read_text(encoding="utf-8")
marker = "playbook/parent/PARENT.md"
parent_gate = parent_skill.find("Before any normal command reads parent structure, inspect the `version` row in the first 16 lines")
kind = text.find("`dev-parent` owns parent/child lifecycle, validation, and repair")
vanilla = text.find(f"`{marker}` does not")
route = text.find("use `playbook/.dev-notes/activities/`")
assert parent_gate >= 0 and "legacy root `PARENT.md`" in parent_skill, "dev-parent must gate marker reads and block the legacy marker"
assert kind >= 0, "workon must route from the validated parent kind"
assert vanilla >= 0 and route > vanilla, "vanilla playbook routing must use playbook/.dev-notes"
assert "If the Git root has `PARENT.md`" not in text, "workon must not use the old root marker as the current path"
assert "Only validated aggregate-parent commands may load `policy/parent-branch-context.md`" in text
assert ".dev-notes/branches/" not in text, "ordinary activity-home guidance must not assume a workset directory"
assert "Load only after the current repository has passed" in branch_policy and "Outside a validated aggregate parent" in branch_policy
assert "In a validated aggregate parent only" in resume and "In a validated aggregate parent only" in sibling
assert "Do not scan for, calculate, create, edit, or require a workset" in branch_policy
print("PASS: workon parent routing and aggregate-only optional branch context")
PY
