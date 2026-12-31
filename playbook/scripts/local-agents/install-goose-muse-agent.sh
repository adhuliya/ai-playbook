#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd "$(dirname "$0")" && pwd -P)
repo_root=$(cd "$script_dir/../.." && pwd -P)
bin_dir="$HOME/.local/bin"

mkdir -p "$bin_dir"
for pair in \
  "$repo_root/scripts/agent-box.sh:$bin_dir/agent-box" \
  "$script_dir/muse-goose-delegate.sh:$bin_dir/muse-goose-delegate"; do
  source_path=${pair%%:*}
  target=${pair#*:}
  if [[ -L "$target" ]]; then
    [[ "$(readlink "$target")" == "$source_path" ]] || { printf 'refusing to replace unrelated symlink: %s\n' "$target" >&2; exit 1; }
  elif [[ -e "$target" ]]; then
    printf 'refusing to replace existing path: %s\n' "$target" >&2
    exit 1
  else
    ln -s "$source_path" "$target"
  fi
done
printf 'installed Goose helper links; Codex agent is project-local\n'
