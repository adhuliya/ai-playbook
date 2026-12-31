#!/usr/bin/env bash
# Run one bounded Goose task with the local Muse endpoint in the current project.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: muse-goose-delegate.sh TASK
       printf '%s' TASK | muse-goose-delegate.sh

The task runs in the current directory; Goose uses local Muse and auto mode.
USAGE
}

task=${*:-}
if [[ -z "$task" && ! -t 0 ]]; then task=$(cat); fi
[[ -n "$task" ]] || { usage >&2; exit 2; }

script_dir=$(cd "$(dirname "$0")" && pwd -P)
agent_box=${AGENT_BOX_BIN:-"$script_dir/../agent-box.sh"}
goose_bin=${GOOSE_BIN:-goose}
goose_state=${GOOSE_STATE_DIR:-"$HOME/.local/state/goose"}
goose_data=${GOOSE_DATA_DIR:-"$HOME/.local/share/goose"}
[[ -x "$agent_box" ]] || { printf 'agent-box not executable: %s\n' "$agent_box" >&2; exit 1; }
[[ -d "$goose_state" ]] || { printf 'Goose state directory missing: %s\n' "$goose_state" >&2; exit 1; }
[[ -d "$goose_data" ]] || { printf 'Goose data directory missing: %s\n' "$goose_data" >&2; exit 1; }
export TMPDIR="$goose_state"

export GOOSE_PROVIDER=${MUSE_GOOSE_PROVIDER:-openai}
export GOOSE_MODEL=${MUSE_GOOSE_MODEL:-muse-glimmer-1.5}
export GOOSE_CONTEXT_LIMIT=${MUSE_GOOSE_CONTEXT_LIMIT:-65536}
export GOOSE_MODE=auto
export OPENAI_HOST=${MUSE_GOOSE_HOST:-http://127.0.0.1:8080}
export OPENAI_BASE_PATH=v1/chat/completions
export OPENAI_API_KEY=local-llama-server

goose_args=(run --text "$task" --no-session --quiet --max-turns "${MUSE_GOOSE_MAX_TURNS:-12}")
if [[ "${MUSE_GOOSE_INHERITED_SANDBOX:-0}" == 1 ]]; then
  # Codex subagents already run under the parent workspace-write sandbox;
  # nesting sandbox-exec there is rejected by macOS.
  exec "$goose_bin" "${goose_args[@]}"
fi
exec "$agent_box" --read-write "$goose_state" --read-write "$goose_data" -- "$goose_bin" "${goose_args[@]}"
