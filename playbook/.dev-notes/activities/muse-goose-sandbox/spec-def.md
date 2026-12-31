# Problem

The local setup runs Muse Glimmer 1.5 30B through llama.cpp, and Goose can use it. Gaps are managed server lifecycle, direct host-project use, configurable access boundaries, Codex delegation, and a Docker smoke test.

# Scope

- Measure the selected local Muse runtime and document a recommendation for up to two 64K sessions; summarize alternatives without installing them.
- Restrict the agent-facing profile to text/code/tooling workflows; do not enable image, video, or audio inputs or workflows.
- Add a maintainable llama-server manager for start, status, basic configuration, restart, and stop.
- Adapt `artifacts/agent-box` for direct project-folder use with Goose or Codex. Default to broad reads except protected sensitive paths, with additional CLI read denials. Limit writes to the project plus explicit locations, with CLI grants, denials, and read-only overrides; common inspection commands are prompt-free.
- Run Goose in auto mode through this box so relative prompt files resolve in the current project folder.
- Configure a simple Codex custom agent/helper to delegate bounded tasks to Goose/Muse; do not add a separate MCP service.
- Add an opt-in Docker Desktop smoke test using temporary mounts and a cached image. Start with a permissive baseline for iterative tightening; explain Docker daemon host-path access.
- Remove SandVault from the intended setup after the replacement path is verified; preserve user project/workspace data unless a cleanup step is explicitly scoped.
- Keep credentials and machine-specific state out of tracked config files.

# Success

- A documented Muse Glimmer 1.5 setup supports 64K per session and up to two concurrent sessions.
- The server manager starts, checks, reconfigures, restarts, and stops only the llama-server process it owns.
- Goose launched from a host project reads a relative instruction file directly; the project is not staged or copied.
- Users can restrict reads and adjust write locations from the command line, and inspection commands run without repeated approval.
- Codex delegates a bounded task to Goose/Muse and receives its concise result.
- The Docker smoke test reads a read-only fixture, writes to a temporary writable mount, and cleans up.
- Runtime/model choice is supported by current upstream guidance and local measurements.
- The agent-box and Docker recipes explain configured host access and cleanup.
- Goose runs in auto permission mode within the selected box.
- Relevant focused checks and a live smoke check show the configuration works without exposing multimodal features to the agent workflow.
