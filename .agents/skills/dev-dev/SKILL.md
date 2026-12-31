---
name: dev-dev
description: Create and check shared agent skills and rules, plus Codex agents for project or explicit user-level installation, in the vanilla playbook layout.
---

# dev-dev

Use the repository root as the asset root. Keep common skills and rules in one shared set under `.agents/`. Codex agents use the native project path `.codex/agents/`. Other tool directories are placeholders until their formats and discovery behavior are tested.

## Shared asset rules

- Name every skill, rule, and agent with the `dev-` prefix.
- Keep a skill's `name` equal to its directory name and provide a concise, non-empty `description` in `SKILL.md` frontmatter.
- Put common rules in `.agents/rules/<dev-name>.md`; `.dev-notes/dev-guides/.agents/dev-guide.md` is the common entry point that tells agents to read every rule.
- Do not copy common skills or rules into tool-specific directories. Add a native copy only when a verified discovery or format requirement makes it necessary.
- Add Codex agents as `.codex/agents/<dev-name>.toml`, with a matching `name` field. The explicit `sync-playbook.sh --user-assets` mode installs them under `$CODEX_HOME/agents/` (default `~/.codex/agents/`).
- Treat user directories as installation targets, not authoring locations; edit the canonical playbook source rather than an installed copy.
- Keep tool placeholders concise and label untested paths as untested. Do not infer support from a placeholder.

## Commands

Read only the selected command card:

- `add-skill` — [`commands/add-skill.md`](commands/add-skill.md)
- `add-rule` — [`commands/add-rule.md`](commands/add-rule.md)
- `add-agent` — [`commands/add-agent.md`](commands/add-agent.md)
- `check-assets` — [`commands/check-assets.md`](commands/check-assets.md)

