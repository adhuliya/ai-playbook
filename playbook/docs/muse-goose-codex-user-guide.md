# Using Muse, Goose, Codex, and agent-box

This guide describes the local text, code, and command workflow. Muse runs through `llama.cpp`; Goose can use Muse directly, and Codex can hand a small bounded task to Goose. `agent-box` wraps commands in a configurable macOS sandbox so they can work in the current project folder without copying it into a separate vault.

## What each part does

| Part | Job |
|---|---|
| Muse Glimmer 1.5 | The local language model. Its files stay on this Mac. |
| `llama-server` | Loads Muse and exposes an OpenAI-compatible API on `127.0.0.1:8080`. |
| Goose | Uses that API to reason and run tools such as shell commands in the current project. |
| Codex | Main coding agent. It can call the `goose-muse` subagent for a bounded search, research, command, or summary task. |
| `agent-box` | Starts a command under a host-side macOS sandbox profile with configurable read/write scopes. |

The normal request path is:

```text
You → Codex → (optional goose-muse helper) → Goose → local llama-server → Muse
                                  Goose tools read/write through agent-box policy
```

For direct Goose use, Codex is not in the path. The model generates responses; Goose decides when to call tools. `agent-box` governs filesystem and optional Docker access for those processes. It does not make the model itself more trustworthy.

## One-time setup

If the model and DFlash2 drafter are not already present, download them (about 17 GB total):

```sh
playbook/scripts/fetch-muse-glimmer-1.5.sh
```

The script uses `~/.local/share/models/muse-glimmer-1.5` by default. Set `MUSE_MODEL_DIR` before running it to use a different directory. Install `llama.cpp`, Goose, Codex, and Docker Desktop separately if they are not already installed.

Install the reusable Codex helper and custom agent once:

```sh
playbook/scripts/local-agents/install-goose-muse-agent.sh
```

It creates links at `~/.local/bin/agent-box` and `~/.local/bin/muse-goose-delegate`. Existing unrelated paths are not overwritten. The `dev-goose-muse` agent is project-local under `.codex/agents/`. Ensure `~/.local/bin` is on `PATH` if you want to invoke the commands without full paths.

If you do not install those links or `~/.local/bin` is not on `PATH`, use `playbook/scripts/agent-box.sh` from this repository in the commands below.

## Start and check Muse

Configure one 64K session (the default) and start the server:

```sh
playbook/scripts/local-agents/muse-server.sh configure --slots 1 --port 8080
playbook/scripts/local-agents/muse-server.sh start
playbook/scripts/local-agents/muse-server.sh status
```

For two concurrent 64K sessions, use two slots (128K shared context):

```sh
playbook/scripts/local-agents/muse-server.sh configure --slots 2 --port 8080
playbook/scripts/local-agents/muse-server.sh restart
```

The manager uses the model directory above unless configured otherwise. It saves its config, PID identity, and log under `~/.local/state/muse-server` by default. It only stops a process whose PID and start identity match the process it launched.

## Run Goose in a project

Start in the project directory so relative files and project writes resolve there:

```sh
cd /path/to/project
mkdir -p "$HOME/.local/state/goose" "$HOME/.local/share/goose"
agent-box --read-write "$HOME/.local/state/goose" \
  --read-write "$HOME/.local/share/goose" \
  -- goose run -i test32K.txt
```

For a one-off prompt, Goose supports text mode:

```sh
agent-box --read-write "$HOME/.local/state/goose" \
  --read-write "$HOME/.local/share/goose" \
  -- goose run --text "Summarize the top-level folders and identify the test command. Do not edit files."
```

The wrapper sets Goose to `auto` mode. Goose can run without asking for each ordinary tool call, while the outer box still controls filesystem access. Add explicit `--read-write` paths only for state or work directories Goose needs to update. Check the generated policy without launching a command with `agent-box --print-profile --`.

## Use Codex and delegate to Goose

In a project folder, start Codex through agent-box and allow its own state plus Goose state/data directories:

```sh
cd /path/to/project
mkdir -p "$HOME/.codex" "$HOME/.local/state/goose" "$HOME/.local/share/goose"
agent-box \
  --read-write "$HOME/.codex" \
  --read-write "$HOME/.local/state/goose" \
  --read-write "$HOME/.local/share/goose" \
  -- codex \
  --add-dir "$HOME/.codex" \
  --add-dir "$HOME/.local/state/goose" \
  --add-dir "$HOME/.local/share/goose"
```

Codex runs with `workspace-write` and `on-request` approval settings inside agent-box. Ask it to delegate a self-contained task to `goose-muse`, for example: “Ask goose-muse to inspect the test layout and report the command for the unit tests. Do not change files.” The helper runs Goose with local Muse, auto mode, and a 12-turn default cap, then returns its output to Codex. Keep delegated tasks narrow; the subagent is meant for searches, research, bounded commands, and summaries.

Codex’s custom agent calls the installed helper. The helper uses the already-running Codex sandbox rather than opening a nested agent-box: macOS rejected nested `sandbox-exec` during setup. The parent command must therefore grant the listed state directories as writable and pass them to Codex using `--add-dir`.

## Adjust the box for a project

By default, agent-box permits broad reads except for `~/.ssh`, `~/.aws`, `~/.gnupg`, and `~/Library/Keychains`; writes are denied except in the current project. Use the command-line options to adjust scope for one run:

```sh
# Add a shared output folder as writable.
agent-box --read-write ../generated -- goose run --text "Write the report to ../generated/summary.md"

# Keep a nested folder read-only even though the project is writable.
agent-box --read-only vendor -- codex

# Deny another sensitive directory and disable all project writes.
agent-box --deny-read "$HOME/Documents/private" --no-project-write -- goose

# Deny writes to a path that would otherwise be writable.
agent-box --deny-write build -- codex
```

Paths passed to scope options must already exist. Reads are broad by default, and networking is available. Apple has deprecated `sandbox-exec`; agent-box is a practical local boundary, not a hardened security product. A tool may also need additional state paths to be writable; grant only the paths it needs.

## Docker projects

Docker is opt-in. Use `--docker` when the command needs Docker Desktop:

```sh
agent-box --docker -- docker compose up
```

The flag allows access to the Docker Desktop socket. The daemon can create containers with host bind mounts, so Docker access can reach host paths beyond the ordinary agent-box write scope. Review compose files and mount paths before running them. The smoke test uses a cached Alpine image, a read-only input fixture, and a temporary writable output directory:

```sh
playbook/scripts/docker-box-smoke.sh
```

It does not pull an image and removes its temporary container and files.

## Stop services and understand the old vault

Stop Muse when finished:

```sh
playbook/scripts/local-agents/muse-server.sh stop
```

Here, **agent-box is the current “vault” or work boundary**: it runs tools from the actual project directory under a generated policy. It does not create a separate account or copy the project. SandVault (`sv2`) is the older setup and is no longer part of the workflow. It remains installed until its profiles are manually removed; see `playbook/docs/sandvault-removal-notes.md` if you want to remove it.

## Quick troubleshooting

- `connection refused` from Goose: start the server and check `playbook/scripts/local-agents/muse-server.sh status`; the default endpoint is `127.0.0.1:8080`.
- “Instruction file not found”: start in the folder containing the file and use `goose run -i test32K.txt`. For a plain prompt, use `goose run --text "..."`.
- Agent cannot save state: add the needed state directory with `--read-write` when starting agent-box. Codex also needs the corresponding `--add-dir` entries shown above.
- Agent cannot see another project folder: reads are broad by default, but verify it is not covered by a sensitive-path denial or a `--deny-read` option.
- Docker cannot connect: start Docker Desktop and use `--docker`. Review the Docker daemon caveat before granting access.

Related details: `playbook/docs/muse-server.md`, `playbook/docs/agent-box.md`, `playbook/docs/goose-codex-muse.md`, and `playbook/docs/muse-runtime-comparison.md`.
