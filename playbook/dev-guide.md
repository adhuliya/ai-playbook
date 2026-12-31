# playbook/ — Dev-Guide

Playbook-owned documentation, configuration sources, sync scripts, machine
profiles, templates, tests, and notes. Shared agent rules and skills remain at
repository root under `.agents/`; Codex agent sources live under `.codex/agents/`.

From the repository root, run `./playbook/scripts/sync-playbook.sh` to sync the
current machine profile, or add `--machine <name>` to select another local path
map. Run `--user-assets` to explicitly install shared user-level rules, skills,
and Codex agents. Add `--prune` only when destination-only `dev-` assets should
be removed. Project repositories, guides, and `.dev-notes/` are not synced.

## Artifacts

| Name | Description |
|------|-------------|
| `configs/` | Shared machine configuration source files, including global `AGENTS.md` |
| `machines/<name>/syncmap.txt` | Machine or user path map for configuration sync |
| `scripts/sync-playbook.sh` | Machine configuration and opt-in user-asset sync entry point |
| `templates/dev-notes-structure/` | New parent/project notes scaffold |
| `tests/` | Focused sync and workspace checks |
