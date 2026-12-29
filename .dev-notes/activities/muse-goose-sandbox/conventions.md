# Conventions

- CONV1: Preserve the existing Goose/Ollama entry points where practical; update their model naming and comments together.
- CONV2: Do not store credentials, tokens, or account-specific paths in tracked files.
- CONV3: Use a text-only Goose/agent workflow. Do not configure image, video, audio, or speech input extensions.
- CONV4: Target 64K context per loaded session and validate concurrency empirically; report model/runtime versions and measured memory.
- CONV5: Agent-box must make read/write scopes and Docker host-path access clear; do not run destructive cleanup against the user's real workspace.
- CONV6: Configure `GOOSE_MODE=auto` only for Goose launched through the configured agent-box; keep the runtime server local and verify box-to-server connectivity.
- setup: Apple M4 Pro, 48 GB unified memory; Ollama client 0.40.22 is installed but no running server is currently reachable in this environment; Goose and Homebrew are on PATH; `sv2` is absent. Existing `configs/ollama.sh` sets Flash Attention, q8_0 KV cache, one loaded model, and one parallel slot. The model inventory and server settings need checking when Ollama is available.
- build: `bash -n configs/ollama.sh configs/goose-ollama-gemma4.sh`; validate any Modelfile by creating/showing the selected model with the chosen runtime.
- test: check the Goose provider and model with `goose info -v`; run a short tool-call smoke task; inspect runtime memory and concurrency with `ollama ps` (or the selected runtime's equivalent).
- install: No SandVault install is required for the new design. Remove the existing SandVault host integration and package only after agent-box, Goose, Codex, and Docker checks pass; preserve profile/workspace data until explicitly reviewed.
