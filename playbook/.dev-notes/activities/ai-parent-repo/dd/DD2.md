# DD2: Keep machine configs default and user asset install explicit

The sync script defaults to machine configuration sync for the current machine/user profile; `--machine <name>` selects another named path map. Global `AGENTS.md` remains part of the config map and tells agents to read user-level rules when installed. User-level asset install uses a separate explicit `--user-assets` mode and reads playbook `.agents/`, `.codex/`, `.claude/`, and `.cursor/` source trees. Codex skills and rules install under `~/.agents/`; Codex agents install under `~/.codex/agents/`. Source-backed assets are overwritten; unmatched destination assets are reported and preserved unless `--prune` is supplied. Project repositories, project guides, and `.dev-notes/` are outside the sync script's scope.

- cites: DC07, REF2
