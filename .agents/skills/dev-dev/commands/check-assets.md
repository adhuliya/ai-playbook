# `check-assets`

Check the shared layout from the repository root:

1. Every `.agents/skills/*/SKILL.md` has one `name` matching its directory and a non-empty `description`.
2. Every filename under `.agents/rules/` begins with `dev-` and ends in `.md`.
3. Every `.codex/agents/*.toml` has a `name` matching its filename stem and beginning with `dev-`; parse each TOML file with Python's `tomllib` when available.
4. `.dev-notes/dev-guides/.agents/dev-guide.md` directs agents to the common skills and rules. Tool placeholders identify unsupported or untested behavior.

Report failures with paths and the relevant next command (`add-skill`, `add-rule`, or `add-agent`). This check is read-only.

