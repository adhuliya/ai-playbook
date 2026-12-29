# Agent notes

- working: 24 GB plus 24 GB equals 48 GB and leaves no stated room for macOS. The gate is the local model size, not free memory after Docker starts.
- working: `gemma4:26b` library size is 16-19 GB. Loaded size at 64K is not measured on this Mac.
- working: root `dev-guide.md` needs a `tools/goose-setup/` row when those files ship.
- working: watcher override flag name is a build detail. The start command takes the log path.
- working: search path is the built-in `web-search` skill with DuckDuckGo and no API key. Build must confirm the installed CLI lists that skill. `uv` is not on PATH. If the skill is missing, use a zero-key snippet search.
- working: week-old planner notes stay out of this plan.
