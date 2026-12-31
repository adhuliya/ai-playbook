# Agent notes

- checkpoint: activity is Active at M7; M1-M7 are checked. llama.cpp is the selected Muse runtime. SandVault removal is left to the user; see `configs/sandvault-removal-notes.md`.
- M3 complete: `configs/agent-box.sh` and docs/tests support broad reads except protected paths, extra read denials, project and explicit writes, nested read-only paths, Goose auto mode, and Codex workspace-write/on-request. macOS `sandbox-exec` could not run the deny-all-then-allow read profile, so that unreliable mode was omitted.
- M4 complete: `configs/muse-server.sh` manages owned process identity, configuration and health; fake-server PID safety and real one-slot start/status/restart/stop passed. The real process was stopped after verification.
- M5 complete: Docker Desktop smoke passed with cached Alpine and temporary RO/RW fixtures; agent-box `--docker` explicitly grants its socket path.
- M6 complete: global agent/helper installed; helper fake checks and real Goose/Muse + Codex subagent handoff passed. Codex handoff reuses its inherited sandbox to avoid rejected nested macOS sandbox creation.
- working: all milestones complete; user can mark the activity complete. SandVault remains installed pending user-led profile removal.
