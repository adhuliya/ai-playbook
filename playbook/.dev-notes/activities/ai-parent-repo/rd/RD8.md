# RD8: Vanilla and module-enabled parent layouts are distinct

kind: software-interface
- The `marshal` implementation branch is based on `main` and keeps the vanilla playbook under `playbook/`, with root `.agents/`, `AGENTS.md`, and `.gitignore`, plus `.codex/` for Codex agents and `.claude/` and `.cursor/` with README placeholders. `machines/` and all other playbook-owned files move under `playbook/`; the unused top-level `artifacts/` is removed and its sync scaffold moves to `playbook/templates/dev-notes-structure/`. A module-enabled parent adds root `.dev-notes/` and `modules/`, plus `playbook/parent/` for parent metadata; vanilla playbook repos have no `playbook/parent/`. Parent-level `docs/` and `scripts/` are added only when needed. An exclusive parent has a project repo submodule under `modules/`; an aggregate parent has exclusive-parent submodules under `modules/`, with project repos nested under their canonical exclusive parents.
DD: DD1
TC: TC1 (M1), TC6 (M5), TC9 (M7)
Revision: Updated parent metadata location per RU1.2.
