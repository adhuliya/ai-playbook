# Design

## Current Design

The live Goose and Ollama install stays on this Mac. Records stay in this activity folder. The replication files live under `tools/goose-setup/`. Goose CLI comes from `brew install block-goose-cli`. Desktop stays out. The local model is `gemma4:26b` only if `ollama ps` SIZE stays under 24 GB at CONTEXT 65536, with Flash Attention and a q8_0 KV cache. A miss falls back to a tools-capable model near 8B, then near 5B. The pulled 21 GB model stays unused. A non-agent watcher takes a log path, defaults to 60 seconds, and calls the local Goose agent. Cursor stays the daily coding agent. The guide names Codex and Claude and writes no provider config. The same guide shows daily Goose CLI use, where configuration help lives, and the settings that fit this local use. Web search returns snippets first. A full page is fetched only when one named source needs deeper verification. Search uses the built-in `web-search` skill and no API key. The end-to-end command is `tools/goose-setup/check-e2e.sh`. Do not change the machine until `start-building`.

## Decisions

### DD1: Repo records, local install, committed replication
- cites: DC01, DC10, DC18
- Workon records stay under `.dev-notes/activities/goose-setup/`. The live install is machine-local. The committed files are `tools/goose-setup/README.md`, `tools/goose-setup/setup.sh`, `tools/goose-setup/watch-log.sh`, and `tools/goose-setup/check-e2e.sh`.

### DD2: First setup done condition
- cites: DC02
- Done on this Mac means Goose can run a local Ollama agent for basic tasks, Cursor remains the daily coding agent, Codex and Claude slots are written down and not connected, and the replication record is in the repo. Goose does not hand tasks to Cursor in this first setup.

### DD3: Basic task set
- cites: DC03
- The local agent handles summarize, explain a small file, rename, draft a commit message, tail the last 5 log lines, and grep logs for one pattern. Other repo edits stay in Cursor. A log check uses a 32K to 64K context and clear instructions. The model gate uses 64K.

### DD4: Non-agent log watcher
- cites: DC04
- A local process, not an agent, stays up. It tails the last 5 lines or greps one pattern. On a timer it calls the local Goose agent with those lines. The process does not use a model.

### DD5: Smaller local model
- cites: DC05
- This setup does not use the 21 GB model. The kept tag is the first candidate that passes the measured gate.

### DD6: Gemma candidate and cache gate
- cites: DC06
- After building starts, pull `gemma4:26b`. Measure `ollama ps` at a 64K context with Flash Attention and `q8_0` KV cache. Keep the tag only if SIZE stays under 24 GB and PROCESSOR is 100% GPU. On macOS, set those Ollama app values with `launchctl setenv`, then restart the app.

### DD7: Measured fallback ladder
- cites: DC07
- If the candidate misses the ceiling, try a tools-capable model near 8B. If that misses, try one near 5B. Each try uses the same `ollama ps` gate. The exact fallback tags are chosen at build time from models that pass.

### DD8: 24 GB local ceiling
- cites: DC08
- The `ollama ps` gate is SIZE under 24 GB. About 24 GB remains for Docker and other tasks. The earlier 20 GB ceiling is replaced.

### DD9: Guide and script
- cites: DC09
- The committed replication record is a markdown guide plus a script. `setup.sh` checks the machine, sets the Ollama limits, and prints the Goose steps. It stores no secrets.

### DD10: 60 second watcher default
- cites: DC11, DC12
- The watcher calls the local Goose agent every 60 seconds. A start flag overrides the interval. The guide documents that flag. The start command takes the log path.

### DD11: Homebrew Goose CLI
- cites: DC13
- After building starts, install the CLI with `brew install block-goose-cli`. Do not install Goose Desktop. Confirm the formula does not collide with another `goose` binary before install.

### DD12: Guide text for later slots
- cites: DC14
- The guide says Cursor stays the daily coding agent. It names Codex and Claude as later slots. It writes no provider config and stores no keys.

### DD13: Snippet-first search
- cites: DC15
- Goose search returns snippets first. The agent fetches a full page only for one named source that needs verification. The first path is the built-in `web-search` skill with DuckDuckGo and no API key. If that skill is missing, the build uses a zero-key snippet search. Tavily and Exa stay unused. Keys stay out of the repo.

### DD14: Daily CLI use and config help
- cites: DC17
- The guide shows daily Goose CLI use. Interactive chores use `goose session`, and `goose session --resume` continues a session. One short chore or one watcher call uses `goose run -t`. The watcher call adds `--no-session`. `goose configure` sets the provider and extensions. `goose info` shows the config location. `goose info -v` shows the active settings. `goose skills list` checks that `web-search` is available.
- Config help lives in `goose configure`, `goose info -v`, `~/.config/goose/config.yaml`, and the Goose docs for config files, environment variables, CLI commands, and the Ollama provider. `permission.yaml` and `secrets.yaml` sit beside that config. Secrets stay out of the repo.
- Useful settings are `active_provider` ollama, the kept model, and `OLLAMA_HOST` `http://localhost:11434`. `GOOSE_PROVIDER` and `GOOSE_MODEL` override the config for one process. `GOOSE_INPUT_LIMIT` 65536 maps to Ollama `num_ctx`. `GOOSE_CONTEXT_LIMIT` 65536 matches that pinned context. Keep the developer extension, so `.goosehints` load. Keep Skills enabled, so `web-search` can load. Leave unused extensions off. Interactive short chores use `GOOSE_MODE` `smart_approve`. Global hints say short chores only, repo edits stay in Cursor, search returns snippets first, and a full page is fetched only for one named source. Write the kept model name after the memory gate.

### DD15: Named end-to-end command
- cites: DC18
- M3 runs `tools/goose-setup/check-e2e.sh`. The script checks one short chore, one watcher cycle on a sample log, and one snippet search that does not fetch a page. It also checks that the guide matches those commands.

## Test Plan

- TC1 (RD1, Goose CLI and local model): integration runtime: pinned context
- TC2 (RD2, local short chores): e2e `tools/goose-setup/check-e2e.sh`
- TC3 (RD3, 24 GB gate): unit model gate: size under ceiling; integration runtime: pinned context
- TC4 (RD4, replication files): unit setup script: no secrets; unit guide text: daily commands and config help; e2e `tools/goose-setup/check-e2e.sh`
- TC5 (RD5, watcher and log checks): unit watcher args: default interval; integration watcher call: log lines to goose; e2e `tools/goose-setup/check-e2e.sh`
- TC6 (RD6, snippet-first search): integration search: snippets first; e2e `tools/goose-setup/check-e2e.sh`
- Interface fakes: none. The local Goose CLI and Ollama are run live on this Mac. Search runs live with no API key.

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | integration runtime: pinned context (planned for M1) | TBD |
| RD2 | TC2 | e2e `tools/goose-setup/check-e2e.sh` (planned for M3) | TBD |
| RD3 | TC3 | unit model gate: size under ceiling (planned for M1); integration runtime: pinned context (planned for M1) | TBD |
| RD4 | TC4 | unit setup script: no secrets (planned for M3); unit guide text: daily commands and config help (planned for M3); e2e `tools/goose-setup/check-e2e.sh` (planned for M3) | TBD |
| RD5 | TC5 | unit watcher args: default interval (planned for M2); integration watcher call: log lines to goose (planned for M2); e2e `tools/goose-setup/check-e2e.sh` (planned for M3) | TBD |
| RD6 | TC6 | integration search: snippets first (planned for M2); e2e `tools/goose-setup/check-e2e.sh` (planned for M3) | TBD |
