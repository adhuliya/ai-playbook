# Codex delegation to Goose/Muse

`muse-goose-delegate.sh` forwards one bounded task to Goose in the current working directory. It selects the local Muse Glimmer OpenAI-compatible endpoint, Goose auto mode, no saved task session, and a 12-turn default cap.

Install the reusable helper links once:

```sh
playbook/scripts/local-agents/install-goose-muse-agent.sh
```

The installer creates `~/.local/bin/agent-box` and `~/.local/bin/muse-goose-delegate` links to this repository. It refuses to replace unrelated existing paths. The Codex agent stays project-local at `.codex/agents/dev-goose-muse.toml` and is discovered when Codex starts in this repository.

Start Codex in a project with the box:

```sh
cd /path/to/project
"$HOME/.local/bin/agent-box" \
  --read-write "$HOME/.codex" \
  --read-write "$HOME/.local/state/goose" \
  --read-write "$HOME/.local/share/goose" \
  -- codex \
  --add-dir "$HOME/.codex" \
  --add-dir "$HOME/.local/state/goose" \
  --add-dir "$HOME/.local/share/goose"
```

The wrapper supplies Codex `workspace-write` and `on-request`; the outer box still limits writes. The additional directories let Codex save its own state and let Goose save its state/data. From Codex, ask the `dev-goose-muse` agent to search, run one bounded tool task, research, or summarize. The helper runs Goose directly inside the inherited Codex sandbox because macOS rejects nested sandbox-exec. It places Goose temporary files under its state folder, uses `GOOSE_MODE=auto`, and does not create a session transcript.

The helper defaults to `http://127.0.0.1:8080`, model `muse-glimmer-1.5`, and 12 turns. `MUSE_GOOSE_HOST`, `MUSE_GOOSE_MODEL`, and `MUSE_GOOSE_MAX_TURNS` can override those values. It forces the local placeholder API key so a shell's unrelated Goose/OpenAI settings do not redirect this delegation. Keep the llama-server running first.
