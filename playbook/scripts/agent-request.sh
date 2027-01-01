#!/usr/bin/env bash
# Read a prompt from stdin and return the selected agent's final text.
set -euo pipefail
provider="${AGENT_PROVIDER:-auto}"
if [[ "$provider" == auto ]]; then
  provider=''
  for pair in codex:codex claude:claude cursor:agent; do
    candidate="${pair%%:*}"; binary="${pair#*:}"
    if command -v "$binary" >/dev/null 2>&1; then provider="$candidate"; break; fi
  done
  [[ -n "$provider" ]] || { echo 'error: no supported agent CLI found' >&2; exit 127; }
fi
case "$provider" in codex) binary=codex ;; claude) binary=claude ;; cursor) binary=agent ;; *) echo "error: unknown agent provider: $provider" >&2; exit 2 ;; esac
command -v "$binary" >/dev/null 2>&1 || { echo "error: $provider CLI not found: $binary" >&2; exit 127; }
prompt="$(cat)"
model_args=()
[[ -z "${AGENT_MODEL:-}" || "$AGENT_MODEL" == auto ]] || model_args=(--model "$AGENT_MODEL")
case "$provider" in
  codex)
    result="$(mktemp "${TMPDIR:-/tmp}/agent-result.XXXXXX")"
    diagnostics="$(mktemp "${TMPDIR:-/tmp}/agent-diagnostics.XXXXXX")"
    trap 'rm -f "$result" "$diagnostics"' EXIT
    if codex exec --sandbox read-only --skip-git-repo-check --ephemeral --color never -o "$result" ${model_args[@]+"${model_args[@]}"} "$prompt" </dev/null >/dev/null 2>"$diagnostics"; then
      cat "$result"
    else
      code=$?
      cat "$diagnostics" >&2
      exit "$code"
    fi ;;
  claude) claude --print --tools '' --output-format text ${model_args[@]+"${model_args[@]}"} "$prompt" ;;
  cursor) agent --single "$prompt" --permission-mode plan --tools '' --output-format plain ${model_args[@]+"${model_args[@]}"} ;;
esac
