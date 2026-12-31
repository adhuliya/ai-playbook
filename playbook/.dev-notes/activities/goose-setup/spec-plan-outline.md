# Plan Outline

This activity sets up the Goose command-line agent on this Mac so a local Ollama model can do short chores and short log checks. Cursor stays the daily coding agent. Codex and Claude stay off. The local model must measure under 24 GB at a 64K context. A watcher that is not an agent reads a named log and asks the local agent every 60 seconds. Web search returns snippets first. A guide and scripts show how to repeat the setup, use the Goose CLI day to day, and find configuration help for this local use. The last check is `tools/goose-setup/check-e2e.sh`.

- Local runtime (details: `agent-activity.md` M1)
  - M1: Goose CLI and a model under the 24 GB gate — parts: local Ollama, Homebrew Goose; tests: unit, integration
- Local tasks (details: `agent-activity.md` M2)
  - M2: watcher, short-task instructions, and snippet-first search — parts: `tools/goose-setup/`; tests: unit, integration
- Replication and final check (details: `agent-activity.md` M3)
  - M3: guide, setup script, daily CLI use, config help, and the end-to-end check — e2e: `tools/goose-setup/check-e2e.sh`
- Decisions: records stay here; the install stays on this Mac; the first model try is gemma4:26b; a miss falls back near 8B, then 5B; the watcher is not an agent; later slots are guide text only. Search prefers snippets and uses a path with no API key. The guide covers daily CLI use and the useful config for this local setup. Desktop, a machine syncmap, a shared skill, and the week-old planner workflow are out.
- More: `agent-activity.md` `# Current Plan`
