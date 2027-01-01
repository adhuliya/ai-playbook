#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"

python3 - "$REPO_ROOT" <<'PY'
from pathlib import Path
import sys

root = Path(sys.argv[1])
root_rules = (root / "AGENTS.md").read_text(encoding="utf-8")
templates = root / ".agents/skills/dev-parent/templates"
exclusive = (templates / "PARENT-AGENTS-exclusive.md").read_text(encoding="utf-8")
aggregate = (templates / "PARENT-AGENTS-aggregate.md").read_text(encoding="utf-8")
init_card = (root / ".agents/skills/dev-parent/commands/init-parent.md").read_text(encoding="utf-8")
add_card = (root / ".agents/skills/dev-parent/commands/add-child.md").read_text(encoding="utf-8")
update_card = (root / ".agents/skills/dev-parent/commands/update-child.md").read_text(encoding="utf-8")

assert ".gitmodules" in root_rules and "canonical full path and repository role" in root_rules
assert "include each `modules/<name>` layer from the parent root" in root_rules
assert "ask when a phrase matches more than one child" in root_rules
assert "exclusive parent" in exclusive and "workon activities" in exclusive
assert "aggregate parent" in aggregate and "cross-project activities" in aggregate
assert all("owner maintains this file" in text for text in (exclusive, aggregate))
assert "if it exists, preserve it" in init_card.lower()
assert "git ls-remote --symref" in add_card and "--branch <confirmed-branch>" in add_card
assert "git ls-remote --symref" in update_card and "write the confirmed value to that same `.gitmodules` section" in update_card
print("PASS: root target guidance, parent scaffold, and branch declaration flows are present")
PY
