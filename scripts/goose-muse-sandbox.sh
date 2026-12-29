#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${SV_SESSION_ID:-}" ]]; then
  printf 'Start this Goose profile inside a SandVault 2 session.\n' >&2
  exit 1
fi

export GOOSE_PROVIDER=openai
export GOOSE_MODEL=muse-glimmer-1.5
export GOOSE_CONTEXT_LIMIT="${GOOSE_CONTEXT_LIMIT:-65536}"
export GOOSE_MAX_TURNS="${GOOSE_MAX_TURNS:-40}"
export GOOSE_MODE=auto
export OPENAI_HOST=http://127.0.0.1:8080
export OPENAI_BASE_PATH=v1/chat/completions
export OPENAI_API_KEY=local-llama-server

exec goose "$@"
