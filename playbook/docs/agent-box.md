# agent-box

`agent-box.sh` runs Goose, Codex, or another command from the current project folder under a macOS `sandbox-exec` profile. Relative instruction files therefore resolve from the folder where the command starts.

```sh
cd /path/to/project
/path/to/ai-playbook/scripts/agent-box.sh --read-write "$HOME/.local/state/goose" -- goose run -i test32K.txt
/path/to/ai-playbook/scripts/agent-box.sh --read-write "$HOME/.codex" -- codex exec "Summarize this project"
```

The wrapper sets `GOOSE_MODE=auto` for Goose. For Codex it adds `--sandbox workspace-write --ask-for-approval on-request`. The outer box allows writes only in the current directory and paths passed with `--read-write`. Add Goose or Codex state locations explicitly if those tools need to create logs or sessions. Common read commands such as `ls`, `cat`, `head`, and `tail` run within the same policy without interactive approval.

Reads are broad by default, except for `~/.ssh`, `~/.aws`, `~/.gnupg`, and `~/Library/Keychains`. `--deny-read DIR` restricts another path. Paths outside the writable set are read-only; `--read-only DIR` also protects a path nested inside a writable directory. `--no-project-write`, `--read-write`, and `--deny-write` adjust write access.

```sh
# Keep a shared folder read-only.
agent-box.sh --read-only ../shared -- codex

# Permit edits in a shared folder except its private subfolder.
agent-box.sh --read-write ../shared --read-only ../shared/private -- goose session

# Further restrict reads and disable project writes.
agent-box.sh --deny-read ~/Documents/private --no-project-write -- codex
```

`sandbox-exec` is deprecated by Apple. This is a practical host-side guard, not a strict security boundary: reads and networking are otherwise broad, and tools may fail if they need writes to unlisted state paths.

Docker is opt-in with `--docker`. It allows writes to the Docker Desktop socket path under `~/.docker/run`; Docker daemon access can bind-mount other host paths, so it can cross the outer box boundary. The initial fixture test uses only temporary paths and a cached image:

```sh
playbook/scripts/docker-box-smoke.sh
```

The test does not pull an image and removes its temporary container and fixture files.
