#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"

python3 - "$REPO_ROOT" <<'PY'
from pathlib import Path
import sys

root = Path(sys.argv[1])
root_rules = (root / "AGENTS.md").read_text(encoding="utf-8")
parent_template = (root / ".agents/skills/dev-parent/templates/PARENT-AGENTS.md").read_text(encoding="utf-8")
init_card = (root / ".agents/skills/dev-parent/commands/init-parent.md").read_text(encoding="utf-8")
add_card = (root / ".agents/skills/dev-parent/commands/add-child.md").read_text(encoding="utf-8")
update_card = (root / ".agents/skills/dev-parent/commands/update-child.md").read_text(encoding="utf-8")

assert ".gitmodules" in root_rules and "canonical full path and repository role" in root_rules
assert "include each `modules/<name>` layer from the parent root" in root_rules
assert "ask when a phrase matches more than one child" in root_rules
assert "@PARENT_KIND@" in parent_template and "owner maintains this file" in parent_template
assert "if it exists, preserve it" in init_card.lower()
assert "git ls-remote --symref" in add_card and "--branch <confirmed-branch>" in add_card
assert "git ls-remote --symref" in update_card and "write the confirmed value to that same `.gitmodules` section" in update_card
print("PASS: root target guidance, parent scaffold, and branch declaration flows are present")
PY
