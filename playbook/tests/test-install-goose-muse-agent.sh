#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/../.." && pwd -P)
installer="$repo_root/playbook/scripts/local-agents/install-goose-muse-agent.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/install-goose-muse-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
home="$tmp/home"
mkdir -p "$home"

HOME="$home" "$installer"
[[ -L "$home/.local/bin/agent-box" ]]
[[ "$(readlink "$home/.local/bin/agent-box")" == "$repo_root/playbook/scripts/agent-box.sh" ]]
[[ -L "$home/.local/bin/muse-goose-delegate" ]]
[[ "$(readlink "$home/.local/bin/muse-goose-delegate")" == "$repo_root/playbook/scripts/local-agents/muse-goose-delegate.sh" ]]
[[ ! -e "$home/.codex" ]]

HOME="$home" "$installer" >/dev/null
[[ ! -e "$home/.codex" ]]
printf 'PASS: Goose installer links helpers without installing a user-level Codex agent\n'
