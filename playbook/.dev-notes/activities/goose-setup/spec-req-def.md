# Requirement Definition

## Problem: Local Goose setup with a committed replication record

This Mac should run Goose against a local Ollama agent. Cursor stays the daily coding agent. Codex and Claude stay later slots. Basic tasks prefer the local agent. The local agent stays under a 24 GB ceiling, and about 24 GB remains for Docker and other work. The playbook does not own product applications. This activity keeps its records here and commits a guide and a script. The guide also shows daily Goose CLI use and where to find configuration help. The live install stays on this Mac.

## RD1: Goose with a local Ollama agent
- kind: internal-behavior
- Goose runs on this Mac and can use a local Ollama model as an agent.
- The Goose CLI is installed with `brew install block-goose-cli`.
- Goose Desktop is not part of the first setup.
- Done on this Mac includes that local run for basic tasks.

## RD2: Prefer the local agent for basic tasks
- kind: internal-behavior
- Basic tasks prefer the local agent.
- A basic task is a short chore: summarize, explain a small file, rename, or draft a commit message.
- Repo edits stay in Cursor.
- Cursor stays the daily coding agent on the current subscription.
- Codex and Claude slots are documented. They are not live in the first setup.
- The guide says Cursor stays the daily coding agent. It names Codex and Claude as later slots.
- The first setup writes no Codex or Claude provider config.

## RD5: Local log checks with a short context
- kind: internal-behavior
- Tool monitoring is a basic local task when it is a log tail of the last 5 lines, or a grep of logs for one pattern.
- Those checks use a small local agent with a 32K to 64K token context and clear instructions.
- The point is to keep continuous log checks off the subscription agents, which spend tokens quickly on that work.
- A non-agent watcher stays up, reads the log, and periodically calls the local Goose agent with the last lines or the grep hits.
- The watcher does not reason and does not use a model.
- The default call interval is 60 seconds.
- The start command can override that interval. The guide documents the override.
- The watcher takes the log path on the start command. No fixed log path is assumed.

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

## RD4: Committed replication record
- kind: end-user-interface
- A markdown guide and a script in this repo record how to repeat the setup on another machine.
- The script checks the machine, sets the Ollama limits, and prints the Goose steps.
- Secrets stay out of the repo.
- That record is committed with this repo.
- The files are `tools/goose-setup/README.md`, `tools/goose-setup/setup.sh`, `tools/goose-setup/watch-log.sh`, and `tools/goose-setup/check-e2e.sh`.
- The end-to-end command is `tools/goose-setup/check-e2e.sh`. It runs one short chore, one watcher cycle on a sample log, and one snippet search that does not fetch a page.
- The guide shows how to use the Goose CLI for daily chores and log checks in this setup.
- The guide says where to find configuration help: `goose configure`, `goose info -v`, `~/.config/goose/config.yaml`, and the Goose docs for config files, environment variables, CLI commands, and the Ollama provider.
- The guide lists the configurations most useful for this use: local Ollama, the kept model, a 64K context, short chores, the watcher, snippet-first search, and later slots that stay off.

## RD6: Snippet-first web search
- kind: internal-behavior
- The local Goose agent can search the web.
- A search returns concise snippets first.
- A full page is fetched only when one named source needs deeper verification.
- The search path needs no API key.
- The first path is the Goose built-in `web-search` skill, using DuckDuckGo.
- If the installed CLI lacks that skill, the build uses a zero-key search tool that returns titles, URLs, and snippets.
- Tavily and Exa stay unused unless a key is added later outside this setup.
