# Design

- Keep llama.cpp as the working local runtime and add a small lifecycle manager that only signals a process it started. Keep PID, logs, and generated config in user state outside tracked files.
- Adapt `artifacts/agent-box` into a maintained wrapper under `configs/`. Use the current directory by default, broad reads with explicit sensitive-path denials and additional read-deny options, and writes only to the current project plus repeated user-supplied writable paths. Add CLI write denials and nested read-only overrides. Use the wrapper for Goose and Codex; run Goose in auto mode and Codex with `workspace-write` plus `on-request`.
- Keep Codex delegation simple: a custom agent calls a helper that runs Goose/Muse via agent-box. Do not add an MCP service.
- Provide Docker as explicit opt-in. The smoke test uses a cached image and temporary fixture mounts. Begin with a useful, somewhat permissive policy, document daemon and bind-mount implications, and improve the boundary in later iterations.
- Retain checked M1/M2 evidence as historical. M2 SandVault recipes are superseded for future use by the agent-box approach; uninstall SandVault only after the replacement path passes checks, and preserve profile/workspace data unless cleanup is separately scoped.
- Keep llama.cpp as the selected Muse runtime. Record one reproducible local measurement and upstream notes on alternatives; do not install or download Ollama or Muse Inference.
