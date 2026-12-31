#!/usr/bin/env bash
set -euo pipefail

model_dir="${MUSE_MODEL_DIR:-${HOME}/.local/share/models/muse-glimmer-1.5}"
model="$model_dir/Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf"
draft="$model_dir/dflash-Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf"
context="${MUSE_CONTEXT_SIZE:-65536}"
parallel="${MUSE_PARALLEL:-1}"

command -v llama-server >/dev/null 2>&1 || {
  printf 'llama-server is missing; install it with Homebrew.\n' >&2
  exit 1
}
[[ -s "$model" && -s "$draft" ]] || {
  printf 'Model files are missing. Run playbook/scripts/fetch-muse-glimmer-1.5.sh first.\n' >&2
  exit 1
}

exec llama-server \
  --model "$model" \
  --model-draft "$draft" \
  --spec-type draft-dflash2 \
  --spec-draft-n-max 15 \
  --no-mmproj \
  --gpu-layers 99 \
  --gpu-layers-draft 99 \
  --flash-attn on \
  --parallel "$parallel" \
  --ctx-size "$context" \
  --cache-type-k q8_0 \
  --cache-type-v q8_0 \
  --jinja \
  --temp 1.0 \
  --top-p 0.95 \
  --top-k 64 \
  --reasoning-effort medium \
  --host 127.0.0.1 \
  --port 8080 \
  --alias muse-glimmer-1.5
