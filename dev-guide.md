# repository root -- Dev-Guide

Shared agent assets and per-project overlays, synced into target repos. Vision,
scope and terms: `.dev-notes/definition.md`.

Run `./scripts/sync-playbook.sh --project <name>` from this root; from a target
repo, use the script’s absolute path. Use `--machine` for the machine syncmap
and `--stats` for read-only state.
See `README.md` for options. Portable assets must work in Claude Code, Codex,
and Cursor; maintain matching `.claude/agents/` and `.codex/agents/` subagents.

## Artifacts

| Name | Description |
|------|-------------|
| `.agents/` | Shared rules and skills; see its guide |
| `scripts/sync-playbook.sh` | Sync entry point for target repos and machines |
| `machines/` | Machine-specific project registry and sync configuration |
| `artifacts/` | Live notes, project overlays, and scaffold |
| `tests/` | Sync smoke tests |
