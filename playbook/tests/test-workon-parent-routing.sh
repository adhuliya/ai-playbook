#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
SKILL="$REPO_ROOT/.agents/skills/dev-workon/SKILL.md"

python3 - "$SKILL" <<'PY'
from pathlib import Path
import sys

text = Path(sys.argv[1]).read_text(encoding="utf-8")
marker = "playbook/parent/PARENT.md"
gate = text.find(f"If it has `{marker}`")
legacy = text.find("legacy root `PARENT.md`", text.find("## Activity home"))
version = text.find("Require exactly one version `1` row", gate)
kind = text.find("read `kind`", gate)
vanilla = text.find(f"without `{marker}`")
route = text.find("use `playbook/.dev-notes/activities/`")
assert legacy >= 0 and gate > legacy and version > gate and kind > version, "legacy and current marker gates must precede kind and routing reads"
assert vanilla >= 0 and route > vanilla, "vanilla playbook routing must use playbook/.dev-notes"
assert "If the Git root has `PARENT.md`" not in text, "workon must not use the old root marker as the current path"
print("PASS: workon checks the nested marker before kind and keeps vanilla activity routing")
PY
