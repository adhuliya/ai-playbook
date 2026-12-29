# Design Decisions

## DC01: Records and replication stay in this repo
- level: design-choice
- chosen: Keep workon records in this repo. Keep the live Goose and Ollama install on this Mac. Commit a replication document or script to this repo.
- why: The user accepted that fit and added the replication record.
- alternatives:
  - machine syncmap: the user did not choose `--machine` install.
  - shared skill: the user did not choose a playbook skill.
  - another repo: the user kept the work here.

## DC02: Done means local basic tasks, Cursor stays daily, slots stay dark
- level: design-choice
- chosen: Done when Goose runs a local Ollama agent for basic tasks, Cursor stays the daily coding agent, Codex and Claude slots are documented and not live, and the replication record is committed.
- why: The user chose that done condition.
- alternatives:
  - Goose hands tasks to Cursor: not chosen for the first setup.
  - install only: routing for basic tasks is part of done.
  - live router including Codex or Claude: those slots stay dark.

## DC03: Basic tasks are short chores and short log checks
- level: design-choice
- chosen: Local basic tasks are summarize, explain a small file, rename, draft a commit message, tail the last 5 log lines, and grep logs for one pattern. Repo edits stay in Cursor. Log checks use a 32K to 64K context and clear instructions.
- why: The user accepted the short-chore list and added log monitoring because continuous subscription use burns tokens.
- alternatives:
  - any read-only repo question: wider than the chosen list.
  - one-file edits beyond rename: repo edits stay in Cursor.
  - an unnamed task list: the user did not replace the list.

## DC04: Watcher is a non-agent process
- level: design-choice
- chosen: A non-agent process stays up, reads the log, and periodically calls the local Goose agent with the log lines. The watcher does not reason and does not use a model.
- why: The user chose a resident watcher and accepted it only if it is not an agent.
- alternatives:
  - on-demand Goose session: the user chose a resident watcher.
  - watcher that is itself a Goose agent: rejected.
  - manual tail or grep, then paste into Goose: not chosen.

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

## DC09: Replication is a guide plus a script
- level: design-choice
- chosen: Commit a markdown guide and a script. The script checks the machine, sets the Ollama limits, and prints the Goose steps. Secrets stay out of the repo.
- why: The user chose that form.
- alternatives:
  - guide only: not chosen.
  - script only: not chosen.
  - a user-named form: not given. The path is still open.

## DC10: Replication files live under tools/goose-setup
- level: design-choice
- chosen: `tools/goose-setup/README.md` and `tools/goose-setup/setup.sh`.
- why: The user chose that path. It stays out of `scripts/`, which holds the sync script.
- alternatives:
  - activity folder only: not chosen.
  - `scripts/goose-setup.sh`: not chosen.
  - user-named paths: not given.

## DC11: Watcher interval defaults to 60 seconds
- level: design-choice
- chosen: Default interval 60 seconds. The watcher start command accepts an override. The guide shows the flag.
- why: The user asked for 60 seconds unless overridden, and asked for an override even though the control was not yet named.
- alternatives:
  - every 5 minutes: not chosen.
  - only when log lines change: not chosen.
  - a fixed 60 seconds with no override: the user asked for an override.

## DC12: Watcher takes the log path at start
- level: design-choice
- chosen: The start command receives the log path. No fixed log is assumed.
- why: The user chose that path rule.
- alternatives:
  - one fixed log path: not chosen.
  - watch a directory and pick the newest log: not chosen.
  - a user-named path rule: not given.

## DC13: Install the Goose CLI with Homebrew
- level: design-choice
- chosen: `brew install block-goose-cli`. Do not install Goose Desktop in the first setup.
- why: The user chose the Homebrew CLI. The watcher needs the CLI. Homebrew is already on this Mac.
- alternatives:
  - official download script: not chosen.
  - CLI and Desktop: not chosen.
  - a user-named install: not given.

## DC14: Slot notes stay in the guide
- level: design-choice
- chosen: The guide says Cursor stays the daily coding agent and names Codex and Claude as later slots. No provider config is written.
- why: The user chose guide text only.
- alternatives:
  - disabled Goose provider stubs: not chosen.
  - slot notes only in the activity records: not chosen.
  - a user-described slot note: not given.

## DC15: Snippet-first search, full page only for one source
- level: design-choice
- chosen: Web search returns concise snippets first. Fetch a full page only when one named source needs deeper verification.
- why: The user kept the current plan and asked to add this rule from the earlier notes.
- alternatives:
  - fetch every result page: rejected. It spends the local context.
  - snippets only, with no deep fetch: the user asked for selective digging.
  - the rest of the week-old planner notes: the user kept the current plan.

## DC16: Zero-key search through the built-in web-search skill
- level: design-choice
- chosen: Use Goose's built-in `web-search` skill with DuckDuckGo and no API key. If the installed CLI lacks that skill, use a zero-key search tool that returns snippets. Do not use Tavily or Exa in this setup.
- why: The user chose a search path that needs no API key. Goose docs describe that built-in skill. This Mac has Node, and `uv` is not on PATH. The skill needs `uvx`, so the build installs `uv` only if the skill is the path that runs.
- alternatives:
  - Tavily: needs an API key.
  - Exa: needs an API key.
  - a user-named search tool: not given.

## DC17: Guide covers daily CLI use and config help
- level: design-choice
- chosen: `tools/goose-setup/README.md` shows daily Goose CLI use, where configuration help lives, and the settings that fit this local use. Daily commands are `goose configure`, `goose session`, `goose session --resume`, `goose run -t`, `goose info`, `goose info -v`, and `goose skills list`. Config help names `goose configure`, `goose info -v`, `~/.config/goose/config.yaml`, and the Goose docs for config files, environment variables, CLI commands, and the Ollama provider. Useful settings are `active_provider` ollama, the kept model, `OLLAMA_HOST` `http://localhost:11434`, `GOOSE_INPUT_LIMIT` 65536, `GOOSE_CONTEXT_LIMIT` 65536, the developer extension, Skills so `web-search` can load, short `.goosehints`, and no unused extensions or keys. Interactive short chores use `GOOSE_MODE` `smart_approve`, so a rename asks before it writes. A watcher call uses `goose run --no-session`.
- why: The user asked for daily CLI instructions and configuration help, limited to the way this setup is meant to be used.
- alternatives:
  - a second daily-use file: not named. The guide path is already the README.
  - Desktop settings pages: Desktop stays out.
  - every Goose setting: the user asked for the most useful configs for this use.
  - `GOOSE_MODE` `auto` for daily chores: a rename would write with no ask.

## DC18: End-to-end command is check-e2e.sh
- level: design-choice
- chosen: The last milestone names `tools/goose-setup/check-e2e.sh`. That script runs one short chore, one watcher cycle on a sample log, and one snippet search that does not fetch a page. The guide must match those commands.
- why: `approve-plan` needs a named runnable end-to-end command. The user chose this script.
- alternatives:
  - a prose sequence with no command: rejected. The gate needs a runnable name.
  - drop the end-to-end check: not chosen.
