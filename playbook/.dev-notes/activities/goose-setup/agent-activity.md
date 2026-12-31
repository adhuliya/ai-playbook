# Goose and local Ollama setup

| Key | Value |
|---|---|
| status | Active |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | ask |
| slug | goose-setup |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | Building. M1 was abandoned before collating; CLI/Ollama changes remain and M1 is unchecked. |

# Goal

Set up the Goose CLI with a local Ollama agent on this Mac. The local agent handles short chores and short log checks. Cursor stays the daily coding agent. Codex and Claude are named in the guide and stay off. The local model stays under 24 GB at a 64K context. A watcher reads a named log and calls the local agent. Web search returns snippets first and fetches a full page only when one source needs verification. Commit the guide and scripts under `tools/goose-setup/`. The guide shows daily Goose CLI use, where to find configuration help, and the settings that fit this local use.

# Scope

Workon records live in this repo. The Goose and Ollama install stays on this Mac and is not a playbook asset. The committed files are `tools/goose-setup/README.md`, `tools/goose-setup/setup.sh`, `tools/goose-setup/watch-log.sh`, and `tools/goose-setup/check-e2e.sh`. The guide includes daily Goose CLI use and the configuration help for this local setup. Product code, a shared skill, Goose Desktop, and `--machine` syncmap are out of scope. The week-old planner notes stay out: no 10-page document workflow, no `~/ai-planner` workspace, and no switch to the `qwen3:8b` profile.

# Background and Special Notes

This host is a MacBook Pro, Apple M4 Pro, 14 cores, 48 GB unified memory. The local ceiling is 24 GB. About 24 GB remains for Docker and other tasks. The first request named 20 GB and 28 GB. Ollama 0.40.21 is installed. The only pulled model is `qwen3.6:35b-a3b-coding-nvfp4` at 21 GB. That model stays unused. The Goose CLI is not on PATH. Docker is installed. The 24 GB and 24 GB figures sum to 48 GB and leave no separate slice for macOS. The model gate is a measured `ollama ps` size, not the library download size.

# Current Design

See `spec-design.md`.

# Current Plan

Build the local runtime first: Homebrew Goose CLI, pinned Ollama context and cache, and a model that passes the 24 GB gate. Then add the non-agent watcher, the short-task instructions, and snippet-first web search. Then write the replication guide and script, including daily Goose CLI use and the configuration help for this local setup. Add the root guide row, and run `tools/goose-setup/check-e2e.sh`. No existing helper in this repo covers Goose or Ollama. The new scripts are the implementation.

# Milestones

- [ ] M1: Local runtime under the memory gate
  Install the Goose CLI and pin Ollama on this Mac. Pull `gemma4:26b` and keep it only if `ollama ps` stays under 24 GB at 64K with Flash Attention and a q8_0 cache. If it misses, fall back near 8B, then near 5B. This milestone touches the local Ollama app, the Homebrew Goose CLI, and the setup notes. It does not write the replication guide yet.
  - reads: RD1, RD3, DD5, DD6, DD7, DD8, DD11, REF1, REF2
  - tests:
    - unit model gate: size under ceiling: a parsed `ollama ps` SIZE under 24 GB passes, and 24 GB or more fails
    - integration runtime: pinned context: `ollama ps` shows CONTEXT 65536 for the kept model
  - evidence:
    - `ollama ps`
    - `command -v goose`

- [ ] M2: Watcher and short local tasks
  Add the non-agent watcher and the short-task instructions. The watcher takes a log path, defaults to 60 seconds, accepts an interval override, and calls the local Goose agent with the last 5 lines or one grep pattern. Short chores stay on the local agent. Repo edits stay in Cursor. Search returns snippets first. A full page is fetched only when one named source needs verification. The short-task hints match the daily CLI use the guide will describe. This milestone touches `tools/goose-setup/`.
  - reads: RD2, RD5, RD6, DD3, DD4, DD10, DD12, DD13, DD14, REF5, REF10
  - tests:
    - unit watcher args: default interval: no interval flag uses 60 seconds, an override flag changes it, and a missing log path fails
    - integration watcher call: log lines to goose: one watcher cycle passes the last 5 lines to the local Goose agent
    - integration search: snippets first: a search returns snippets, and a full page is fetched only for one named source
  - evidence:
    - `tools/goose-setup/watch-log.sh --help`

- [ ] M3: Replication record and end-to-end check
  Write the guide and `setup.sh`. The guide names Cursor as the daily coding agent and names Codex and Claude as later slots, with no provider config and no keys. The guide shows daily Goose CLI use, where to find configuration help, and the settings that fit this local use. Add the root guide row for `tools/goose-setup/`. Run the end-to-end check on this Mac. This milestone touches `tools/goose-setup/` and `dev-guide.md`.
  - reads: RD4, RD6, DD1, DD9, DD11, DD12, DD13, DD14, DD15, REF1, REF2, REF3, REF5, REF6, REF7, REF8, REF9, REF10
  - tests:
    - unit setup script: no secrets: `setup.sh` checks the machine, sets the Ollama limits, prints the Goose steps, and stores no key
    - unit guide text: daily commands and config help: the guide names the daily CLI commands, the config-help locations, and the useful settings for this local use
    - e2e `tools/goose-setup/check-e2e.sh`: the script runs one short chore, one watcher cycle on a sample log, and one snippet search that does not fetch a page, and the guide matches those commands
  - evidence:
    - `tools/goose-setup/check-e2e.sh`
    - `tools/goose-setup/setup.sh --check`
    - `tools/goose-setup/README.md`
    - `ollama ps`

# Next Steps

Next: continue

- Retry M1 after checking the installed Goose CLI and current Ollama/model state; abandonment did not roll back host changes.
- M2 starts only after M1 is checked.
