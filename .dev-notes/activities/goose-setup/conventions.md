# Conventions

## CONV1: No live install before start-building
- Planning writes records only.
- Do not install Goose, pull models, or change Ollama or Docker until `start-building`.
- Isolated checks, if any, stay off the system install unless the user asks.

## CONV2: No secrets in the repo
- Subscription tokens and API keys stay out of committed files.
- The replication record names where a secret is read. It does not store the secret.

## CONV3: Model gate is a measured load
- Keep a model only when `ollama ps` SIZE stays under 24 GB at CONTEXT 65536.
- Require PROCESSOR 100% GPU.
- Do not treat the library download size as the gate.

## Setup, build, test and install notes
- setup: planned, not applied. Host facts: `ollama --version` reports 0.40.21; `ollama list` shows one model; `command -v goose` is empty; `npx` is present; `uv` is not on PATH. After building starts: `launchctl setenv OLLAMA_FLASH_ATTENTION 1`, `launchctl setenv OLLAMA_KV_CACHE_TYPE q8_0`, and context 65536. Restart the Ollama app. Check with `ollama ps`. After the CLI is installed, check settings with `goose info -v` and skills with `goose skills list`. If the built-in `web-search` skill is the search path, install `uv` so `uvx` can run.
- build: none beyond the scripts under `tools/goose-setup/`. The README also covers daily CLI use and config help.
- test: `ollama ps`; `tools/goose-setup/setup.sh --check`; `tools/goose-setup/check-e2e.sh`.
- install: `brew install block-goose-cli`. Candidate pull: `ollama pull gemma4:26b`, only after building starts, and only if the measured gate passes. Do not install Goose Desktop.
