#!/usr/bin/env bash
set -euo pipefail

model_dir="${MUSE_MODEL_DIR:-${HOME}/.local/share/models/muse-glimmer-1.5}"
repo="https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B-GGUF/resolve/main"

mkdir -p "$model_dir"

download_file() {
  local file="$1"
  local url="$2"
  local destination="$model_dir/$file"

  if [[ -s "$destination" ]]; then
    printf 'Already present: %s\n' "$destination"
    return
  fi

  printf 'Downloading %s\n' "$file"
  curl --fail --location --retry 2 --continue-at - --progress-bar "$url" --output "$destination.part"
  mv "$destination.part" "$destination"
}

download_file \
  'Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf' \
  "$repo/Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf"
download_file \
  'dflash-Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf' \
  "$repo/dflash-Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf"

printf 'Model and DFlash2 drafter ready in %s\n' "$model_dir"
