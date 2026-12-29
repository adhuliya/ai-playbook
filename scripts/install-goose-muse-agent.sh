#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd "$(dirname "$0")" && pwd -P)
repo_root=$(cd "$script_dir/.." && pwd -P)
agent_source="$repo_root/.codex/agents/goose-muse.toml"
bin_dir="$HOME/.local/bin"
agent_dir="$HOME/.codex/agents"

mkdir -p "$bin_dir" "$agent_dir"
for pair in \
  "$script_dir/agent-box.sh:$bin_dir/agent-box" \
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

agent_target="$agent_dir/goose-muse.toml"
if [[ -e "$agent_target" ]] && ! grep -Eq '^# Managed by (configs|scripts)/install-goose-muse-agent.sh\.$' "$agent_target"; then
  printf 'refusing to replace an agent without the installer marker: %s\n' "$agent_target" >&2
  exit 1
fi
agent_tmp="$agent_dir/.goose-muse.toml.$$"
trap 'rm -f "$agent_tmp"' EXIT
install -m 600 "$agent_source" "$agent_tmp"
mv -f "$agent_tmp" "$agent_target"
printf 'installed goose-muse Codex agent and helper links\n'
