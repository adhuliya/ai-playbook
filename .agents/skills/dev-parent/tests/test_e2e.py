from __future__ import annotations

import os
import re
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[4]
SKILL = ROOT / ".agents/skills/dev-parent"


class ParentWorkflowEndToEnd(unittest.TestCase):
    def run_repo_test(self, name: str) -> None:
        result = subprocess.run(
            ["bash", str(ROOT / "playbook/tests" / name)],
            cwd=ROOT,
            text=True,
            capture_output=True,
            timeout=120,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def test_nested_layout_workset_membership_and_workon_routes(self) -> None:
        for name in (
            "test-parent-layout.sh",
            "test-parent-guidance.sh",
            "test-parent-workset.sh",
            "test-parent-membership.sh",
            "test-workon-parent-routing.sh",
        ):
            with self.subTest(check=name):
                self.run_repo_test(name)

    def test_skill_routes_and_reads_resolve(self) -> None:
        skill_text = (SKILL / "SKILL.md").read_text(encoding="utf-8")
        command_paths = re.findall(r"\]\((commands/[^)]+\.md)\)", skill_text)
        self.assertTrue(command_paths)
        for relative in command_paths:
            card_path = SKILL / relative
            self.assertTrue(card_path.is_file(), relative)
            card_text = card_path.read_text(encoding="utf-8")
            reads = re.search(r"^Reads:\s*(.+)$", card_text, re.MULTILINE)
            if reads:
                for path in re.findall(r"`([^`]+)`", reads.group(1)):
                    self.assertTrue((SKILL / path).is_file(), f"{relative}: {path}")

    def test_user_asset_sync_copies_the_complete_layered_skills(self) -> None:
        with tempfile.TemporaryDirectory(prefix="dev-parent-sync-") as temporary:
            temp_root = Path(temporary)
            home = temp_root / "home"
            codex_home = home / ".codex"
            home.mkdir()
            environment = os.environ.copy()
            environment["HOME"] = str(home)
            environment["CODEX_HOME"] = str(codex_home)
            result = subprocess.run(
                ["bash", str(ROOT / "playbook/scripts/sync-playbook.sh"), "--user-assets"],
                cwd=ROOT,
                env=environment,
                text=True,
                capture_output=True,
                timeout=120,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            for source in (SKILL, ROOT / ".agents/skills/dev-workon"):
                installed = home / ".agents/skills" / source.name
                source_files = {path.relative_to(source) for path in source.rglob("*") if path.is_file()}
                installed_files = {path.relative_to(installed) for path in installed.rglob("*") if path.is_file()}
                self.assertEqual(source_files, installed_files, source.name)
                for relative in source_files:
                    self.assertEqual((source / relative).read_bytes(), (installed / relative).read_bytes(), str(relative))


if __name__ == "__main__":
    unittest.main()
