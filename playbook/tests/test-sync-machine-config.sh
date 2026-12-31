#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
SYNC="$REPO_ROOT/playbook/scripts/sync-playbook.sh"
MACHINE_ROOT="$REPO_ROOT/playbook/machines"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/sync-machine.XXXXXX")"
DEFAULT="sync-test-default-$$"
NAMED="sync-test-named-$$"
cleanup() {
  rm -rf "$TMP" "$MACHINE_ROOT/$DEFAULT" "$MACHINE_ROOT/$NAMED"
  rm -f "$REPO_ROOT/playbook/configs/test-sync-config.txt" "$REPO_ROOT/playbook/configs/test-sync-named.txt"
}
trap cleanup EXIT

mkdir -p "$MACHINE_ROOT/$DEFAULT" "$MACHINE_ROOT/$NAMED" "$TMP/home"
printf 'default config\n' >"$REPO_ROOT/playbook/configs/test-sync-config.txt"
printf 'named config\n' >"$REPO_ROOT/playbook/configs/test-sync-named.txt"
cat >"$MACHINE_ROOT/$DEFAULT/syncmap.txt" <<MAP
configs/test-sync-config.txt:$TMP/home/.playbook/default.txt
configs/AGENTS.md:$TMP/home/.playbook/AGENTS.md:$TMP/home/.codex/AGENTS.md
MAP
cat >"$MACHINE_ROOT/$NAMED/syncmap.txt" <<MAP
configs/test-sync-named.txt:$TMP/home/.playbook/named.txt
MAP

SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" --force >"$TMP/default.log"
grep -q 'machine profile: sync-test-default-' "$TMP/default.log"
grep -qx 'default config' "$TMP/home/.playbook/default.txt"
[[ -f "$TMP/home/.playbook/AGENTS.md" ]]
grep -q 'user-assets' "$TMP/home/.playbook/AGENTS.md"
grep -q 'Always read and follow the instructions in' "$TMP/home/.codex/AGENTS.md"
printf 'local setting\n' >>"$TMP/home/.codex/AGENTS.md"
SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" --force >/dev/null
grep -qx 'local setting' "$TMP/home/.codex/AGENTS.md"

SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" --machine "$NAMED" --force >"$TMP/named.log"
grep -q 'machine profile: sync-test-named-' "$TMP/named.log"
grep -qx 'named config' "$TMP/home/.playbook/named.txt"
[[ ! -e "$TMP/home/.playbook/default.txt" || -f "$TMP/home/.playbook/default.txt" ]]

set +e
"$SYNC" --machine >"$TMP/missing-name.log" 2>&1
missing_name_status=$?
"$SYNC" --project anything >"$TMP/old-flag.log" 2>&1
old_flag_status=$?
"$SYNC" --machine ../outside >"$TMP/unsafe-name.log" 2>&1
unsafe_name_status=$?
set -e
[[ "$missing_name_status" -eq 2 ]] || { echo 'FAIL: --machine accepted without a name' >&2; exit 1; }
grep -q 'requires a profile name' "$TMP/missing-name.log"
[[ "$old_flag_status" -eq 2 ]] || { echo 'FAIL: --project was not rejected' >&2; exit 1; }
grep -q 'no longer supported' "$TMP/old-flag.log"
[[ "$unsafe_name_status" -eq 1 ]] || { echo 'FAIL: --machine accepted a path instead of a profile name' >&2; exit 1; }
grep -q 'must be one path component' "$TMP/unsafe-name.log"

rm -f "$REPO_ROOT/playbook/configs/test-sync-config.txt" "$REPO_ROOT/playbook/configs/test-sync-named.txt"
printf 'PASS: default and named machine profiles, global AGENTS.md config, source pointer, and obsolete flag rejection\n'
