# `init-parent`

Use when the user explicitly wants to initialize the current repository as an exclusive or aggregate parent.

1. Confirm the current directory is the Git top level. Refuse to initialize a nested directory or a repository that already has either `playbook/parent/PARENT.md` or the legacy root `PARENT.md`; if the legacy marker exists, prompt for `fix-parent`.
2. Get the requested `kind`; ask if it is not clear. Use exactly `exclusive` or `aggregate`.
3. Create `playbook/parent/` and write `PARENT.md` from `templates/PARENT.md` with the selected kind and version `1`.
4. If `playbook/parent/AGENTS.md` does not exist, seed it from `templates/PARENT-AGENTS.md`, replacing `@PARENT_KIND@` with the selected kind. If it exists, preserve it and report that it was kept.
5. Create `.dev-notes/` and `modules/`. Add `.gitkeep` in either directory when it would otherwise be empty, so Git retains the agreed structure.
6. Run `python3 .agents/skills/dev-parent/scripts/check_parent.py` and report the files created or preserved. Leave changes uncommitted.

Do not clone the playbook, choose a project remote, or add children unless the user requested those steps.
