#!/usr/bin/env bash
# Run the shared agent request for Vim. Usage: ask|edit PROMPT_FILE OUT_FILE
set -euo pipefail
mode="${1:?mode required}"; prompt_file="${2:?prompt file required}"; out_file="${3:?output file required}"
case "$mode" in ask|edit) ;; *) echo 'error: expected ask or edit' >&2; exit 2 ;; esac
runner="$(dirname "$0")/agent-request.sh"
[[ -f "$runner" ]] || { echo "error: shared agent runner not found: $runner" >&2; exit 1; }
if command -v timeout >/dev/null 2>&1; then
  timeout "${AGENT_TIMEOUT:-180}" bash "$runner" < "$prompt_file" > "$out_file"
elif command -v gtimeout >/dev/null 2>&1; then
  gtimeout "${AGENT_TIMEOUT:-180}" bash "$runner" < "$prompt_file" > "$out_file"
else
  bash "$runner" < "$prompt_file" > "$out_file"
fi
cat "$out_file"
