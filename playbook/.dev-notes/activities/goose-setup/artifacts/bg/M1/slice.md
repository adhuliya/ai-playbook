# Slice M1

## Current Design

The live Goose and Ollama install stays on this Mac. Records stay in this activity folder. The replication files live under `tools/goose-setup/`. Goose CLI comes from `brew install block-goose-cli`. Desktop stays out. The local model is `gemma4:26b` only if `ollama ps` SIZE stays under 24 GB at CONTEXT 65536, with Flash Attention and a q8_0 KV cache. A miss falls back to a tools-capable model near 8B, then near 5B. The pulled 21 GB model stays unused. A non-agent watcher takes a log path, defaults to 60 seconds, and calls the local Goose agent. Cursor stays the daily coding agent. The guide names Codex and Claude and writes no provider config. The same guide shows daily Goose CLI use, where configuration help lives, and the settings that fit this local use. Web search returns snippets first. A full page is fetched only when one named source needs deeper verification. Search uses the built-in `web-search` skill and no API key. The end-to-end command is `tools/goose-setup/check-e2e.sh`. Do not change the machine until `start-building`.


- [ ] M1: Local runtime under the memory gate
  Install the Goose CLI and pin Ollama on this Mac. Pull `gemma4:26b` and keep it only if `ollama ps` stays under 24 GB at 64K with Flash Attention and a q8_0 cache. If it misses, fall back near 8B, then near 5B. This milestone touches the local Ollama app, the Homebrew Goose CLI, and the setup notes. It does not write the replication guide yet.
  - reads: RD1, RD3, DD5, DD6, DD7, DD8, DD11, REF1, REF2
  - tests:
    - unit model gate: size under ceiling: a parsed `ollama ps` SIZE under 24 GB passes, and 24 GB or more fails
    - integration runtime: pinned context: `ollama ps` shows CONTEXT 65536 for the kept model
  - evidence:
    - `ollama ps`
    - `command -v goose`


## RD1: Goose with a local Ollama agent
- kind: internal-behavior
- Goose runs on this Mac and can use a local Ollama model as an agent.
- The Goose CLI is installed with `brew install block-goose-cli`.
- Goose Desktop is not part of the first setup.
- Done on this Mac includes that local run for basic tasks.


## RD3: Memory budget for the local agent
- kind: internal-behavior
- The local agent uses a 24 GB ceiling.
- About 24 GB stays available for Docker and other tasks.
- This setup uses a smaller model than the pulled 21 GB model.
- The 21 GB model stays unused for this setup.
- The candidate model is `gemma4:26b`. Keep it only if `ollama ps` shows SIZE under 24 GB at a 64K context.
- The measurement uses Flash Attention and a `q8_0` KV cache.
- If that measurement misses the ceiling, fall back to a tools-capable model near 8B, then near 5B if needed.
- Each fallback tag uses the same measured gate.


## Cases
- RD1: integration runtime: pinned context (planned for M1)
- RD3: unit model gate: size under ceiling (planned for M1)
- RD3: integration runtime: pinned context (planned for M1)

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


### DD11: Homebrew Goose CLI
- cites: DC13
- After building starts, install the CLI with `brew install block-goose-cli`. Do not install Goose Desktop. Confirm the formula does not collide with another `goose` binary before install.


## DC05: Smaller model; leave the 21 GB model unused
- level: design-choice
- chosen: Pull a smaller model for this setup. Leave `qwen3.6:35b-a3b-coding-nvfp4` unused here.
- why: The user chose a smaller model. The pulled model is 21 GB on disk, over the 20 GB local budget.
- alternatives:
  - use the 21 GB model and shrink the Docker budget: not chosen.
  - use the 21 GB model only when Docker is down: not chosen.
  - a user-named tag: not given. The tag is still open.


## DC06: Try gemma4:26b only if the measured size stays under 20 GB
- level: design-choice
- chosen: Candidate tag `gemma4:26b`. Keep it only when `ollama ps` SIZE stays under 20 GB at a 64K context, with Flash Attention on and `OLLAMA_KV_CACHE_TYPE=q8_0`. If the measurement misses, fall back.
- why: The user chose that gate and the cache settings from the pasted note. The library size is 16-19 GB and is not a loaded measurement.
- alternatives:
  - `qwen3-coder:30b`: library size 19 GB; the pasted note put it near 22-23 GB at 64K.
  - reject both pasted models and start near 8B: the user chose the Gemma gate instead.
  - raise the local budget: not chosen.
  - two models, large only when Docker is idle: not chosen.


## DC07: Fallback near 8B, then near 5B
- level: design-choice
- chosen: If `gemma4:26b` misses the measured ceiling, fall back to a tools-capable model near 8B, then near 5B if needed. Each tag uses the same `ollama ps` gate.
- why: The user chose that fallback.
- alternatives:
  - stay in Gemma 4 and fall back to `gemma4:12b`, then `gemma4:e4b`: not chosen.
  - raise the budget instead of changing the model: not chosen as the fallback.
  - a user-named fallback tag: not given.


## DC08: Local ceiling is 24 GB
- level: design-choice
- chosen: The measured gate uses a 24 GB local ceiling. Docker and other tasks share about 24 GB of this 48 GB Mac.
- why: The user chose to raise the ceiling from 20 GB to 24 GB.
- alternatives:
  - keep 20 GB: the user raised the ceiling.
  - 24 GB only for the Gemma try: the user raised the ceiling for the gate.
  - a different named ceiling: not given.
- replaces: the 20 GB ceiling in DC06. The Gemma candidate and the cache settings in DC06 stay.


## DC13: Install the Goose CLI with Homebrew
- level: design-choice
- chosen: `brew install block-goose-cli`. Do not install Goose Desktop in the first setup.
- why: The user chose the Homebrew CLI. The watcher needs the CLI. Homebrew is already on this Mac.
- alternatives:
  - official download script: not chosen.
  - CLI and Desktop: not chosen.
  - a user-named install: not given.


- REF1: Ollama context length
  - source: https://docs.ollama.com/context-length
  - kept: context-only
  - learned: Default context is 256k at 48 GiB VRAM or more, and 32k from 24 to 48 GiB. Agents should use at least 64000 tokens. This Mac must pin the context and confirm it with `ollama ps`.

- REF2: Ollama local FAQ
  - source: https://docs.ollama.com/faq
  - kept: context-only
  - learned: On the macOS app, set environment variables with `launchctl setenv` and restart Ollama. A quantized KV cache needs Flash Attention. `q8_0` uses about half the `f16` cache memory.
