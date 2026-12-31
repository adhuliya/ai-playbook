# ai-playbook — definition

Vision, scope, and terms for the shared agent and configuration source.
Repository structure lives in `dev-guide.md` at the repository root.

## Vision

Maintain one canonical set of shared agent skills and rules, plus configuration
sources that can be installed through named machine profiles. Keep project
repositories and their activity notes outside sync responsibilities.

## Scope

- Shared rules (`.agents/rules/*.md`) and skills (`.agents/skills/<name>/`).
- Tool-specific agent sources where needed, with Codex as the first fully tested
  user-level destination.
- Machine configuration files selected through `machines/<name>/syncmap.txt`.
- Explicit, one-way installation of shared `dev-` rules, skills, and Codex
  agents into user directories; destination-only assets are preserved by default.
- Parent and project notes scaffolds under `templates/dev-notes-structure/`.

Out of scope: project repository sync, project guides, project `.dev-notes/`,
project registries, and unverified tool user destinations.

## Key terms

| Term | Meaning |
|------|---------|
| Playbook | This source repository for shared agent assets and config files. |
| Shared asset | A `dev-` rule, skill, or tool-specific agent authored in the playbook. |
| User asset sync | Explicit `--user-assets` one-way install into supported user paths. |
| Machine profile | `machines/<name>/syncmap.txt`, mapping source paths to local destinations. |
| Source block | A marked block in a local shell, Vim, tmux, or text config file that points to an installed config. |
| Prune | With `--prune`, remove destination-only `dev-` assets in supported user paths. |

## Principles

- Keep one canonical set of common skills and rules under `.agents/`.
- A bare sync selects the current hostname profile; `--machine <name>` selects
  another named path map without providing remote transport.
- User asset installation is disabled unless `--user-assets` is explicit.
- Source-backed user assets overwrite their installed copies. Destination-only
  `dev-` assets are reported and preserved unless `--prune` is explicit.
- Pruning never removes non-`dev-` assets.
- Keep system configuration files local; machine sync maintains only their
  marked source blocks.
- Codex user-level install is the verified path. Leave other tool destinations
  as placeholders until validated.
