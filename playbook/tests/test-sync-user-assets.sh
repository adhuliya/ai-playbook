#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
SYNC="$REPO_ROOT/playbook/scripts/sync-playbook.sh"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/sync-user-assets.XXXXXX")"
RULE="$REPO_ROOT/.agents/rules/dev-main.md"
SKILL="$REPO_ROOT/.agents/skills/dev-workon"
AGENT="$REPO_ROOT/.codex/agents/dev-spell-check.toml"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/home/.agents/rules" "$TMP/home/.agents/skills/dev-workon" \
  "$TMP/home/.agents/skills/dev-sync-stale" "$TMP/home/.codex/agents"
printf 'edited old rule\n' >"$TMP/home/.agents/rules/dev-main.md"
printf 'stale rule\n' >"$TMP/home/.agents/rules/dev-stale.md"
printf 'old skill\n' >"$TMP/home/.agents/skills/dev-workon/SKILL.md"
printf 'stale skill\n' >"$TMP/home/.agents/skills/dev-sync-stale/SKILL.md"
printf 'stale agent\n' >"$TMP/home/.codex/agents/dev-stale.toml"
printf 'private content\n' >"$TMP/home/.agents/rules/private.md"

HOME="$TMP/home" CODEX_HOME="$TMP/home/.codex" "$SYNC" --user-assets >"$TMP/install.log"
cmp -s "$RULE" "$TMP/home/.agents/rules/dev-main.md"
cmp -s "$SKILL/SKILL.md" "$TMP/home/.agents/skills/dev-workon/SKILL.md"
cmp -s "$AGENT" "$TMP/home/.codex/agents/dev-spell-check.toml"
[[ -f "$TMP/home/.agents/rules/dev-stale.md" ]]
[[ -d "$TMP/home/.agents/skills/dev-sync-stale" ]]
[[ -f "$TMP/home/.codex/agents/dev-stale.toml" ]]
[[ -f "$TMP/home/.agents/rules/private.md" ]]
grep -q 'not pruned: .*dev-stale.md' "$TMP/install.log"
grep -q 'uninstalled unverified tool asset: .claude/agents/dev-spell-check.md' "$TMP/install.log"

HOME="$TMP/home" CODEX_HOME="$TMP/home/.codex" "$SYNC" --user-assets --prune >"$TMP/prune.log"
[[ ! -e "$TMP/home/.agents/rules/dev-stale.md" ]]
[[ ! -e "$TMP/home/.agents/skills/dev-sync-stale" ]]
[[ ! -e "$TMP/home/.codex/agents/dev-stale.toml" ]]
[[ -f "$TMP/home/.agents/rules/private.md" ]]

set +e
HOME="$TMP/home" CODEX_HOME="$TMP/home/.codex" "$SYNC" --prune >"$TMP/prune-alone.log" 2>&1
prune_status=$?
set -e
[[ "$prune_status" -eq 2 ]] || { echo 'FAIL: --prune worked without --user-assets' >&2; exit 1; }

printf 'PASS: explicit user install overwrites source assets, reports and preserves stale dev assets, and prunes only with --prune\n'
