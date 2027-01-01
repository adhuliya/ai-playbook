#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
SYNC="$REPO_ROOT/playbook/scripts/sync-playbook.sh"
MACHINE_ROOT="$REPO_ROOT/playbook/machines"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/sync-machine.XXXXXX")"
DEFAULT="sync-test-default-$$"
NAMED="sync-test-named-$$"
cleanup() {
  rm -rf "$TMP" "$MACHINE_ROOT/$DEFAULT" "$MACHINE_ROOT/$NAMED" "$REPO_ROOT/playbook/configs/test-sync-tree"
  rm -f "$REPO_ROOT/playbook/configs/test-sync-config.txt" "$REPO_ROOT/playbook/configs/test-sync-named.txt"
}
trap cleanup EXIT

mkdir -p "$MACHINE_ROOT/$DEFAULT" "$MACHINE_ROOT/$NAMED" "$TMP/home"
export HOME="$TMP/home"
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

# Reconciliation uses an isolated owned directory and validates before removal.
mkdir -p "$MACHINE_ROOT/$DEFAULT" "$MACHINE_ROOT/$NAMED" "$TMP/home/.playbook" "$REPO_ROOT/playbook/configs/test-sync-tree"
printf 'first\n' > "$REPO_ROOT/playbook/configs/test-sync-tree/one"
cat > "$MACHINE_ROOT/$DEFAULT/syncmap.txt" <<MAP
configs/test-sync-tree:$TMP/home/.playbook/tree
configs/test-sync-tree/one:$TMP/home/.playbook/tree/one
MAP
SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" >/dev/null
printf 'changed\n' > "$REPO_ROOT/playbook/configs/test-sync-tree/one"
printf 'stale\n' > "$TMP/home/.playbook/obsolete"
SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" >/dev/null
grep -qx changed "$TMP/home/.playbook/tree/one"
[[ ! -e "$TMP/home/.playbook/obsolete" ]]
SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" > "$TMP/repeat.log"
! grep -q '^synced:' "$TMP/repeat.log"
printf 'keep\n' > "$TMP/home/.playbook/keep"
printf 'configs/does-not-exist:%s\n' "$TMP/home/.playbook/missing" >> "$MACHINE_ROOT/$DEFAULT/syncmap.txt"
if SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" >/dev/null 2>&1; then exit 1; fi
[[ -f "$TMP/home/.playbook/keep" ]]
printf 'different\n' > "$REPO_ROOT/playbook/configs/test-sync-tree/two"
cat > "$MACHINE_ROOT/$DEFAULT/syncmap.txt" <<MAP
configs/test-sync-tree/one:$TMP/home/.playbook/collision
configs/test-sync-tree/two:$TMP/home/.playbook/collision
MAP
if SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" >/dev/null 2>&1; then exit 1; fi
[[ -f "$TMP/home/.playbook/keep" ]]
printf 'configs/AGENTS.md:%s\n' "$TMP/home/.playbook/global" > "$MACHINE_ROOT/$NAMED/syncmap.txt"
SYNC_PLAYBOOK_HOSTNAME="$NAMED" "$SYNC" >/dev/null
[[ ! -e "$TMP/home/.playbook/tree/one" && ! -e "$TMP/home/.playbook/keep" && -f "$TMP/home/.playbook/global" ]]
printf 'PASS: owned files update, prune, repeat, validate and switch profiles\n'

# Replacing marked blocks must preserve personal content on macOS awk.
cat > "$MACHINE_ROOT/$DEFAULT/syncmap.txt" <<MAP
configs/vim/vimrc:$TMP/home/.playbook/vim/vimrc:$TMP/home/.vimrc
configs/zsh/zshrc:$TMP/home/.playbook/zsh/zshrc:$TMP/home/.zshrc
configs/tmux/tmux.conf:$TMP/home/.playbook/tmux/tmux.conf:$TMP/home/.tmux.conf
MAP
printf '" personal vim\n" >>> ai-playbook >>>\nold\n" <<< ai-playbook <<<\n" after vim\n' > "$TMP/home/.vimrc"
printf '# personal zsh\n# >>> ai-playbook >>>\nold\n# <<< ai-playbook <<<\n# after zsh\n' > "$TMP/home/.zshrc"
printf '# personal tmux\n# >>> ai-playbook >>>\nold\n# <<< ai-playbook <<<\n# after tmux\n' > "$TMP/home/.tmux.conf"
SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" >/dev/null
for host in .vimrc .zshrc .tmux.conf; do
  grep -q 'personal' "$TMP/home/$host"
  grep -q 'after' "$TMP/home/$host"
  grep -q "\.playbook/" "$TMP/home/$host"
  [[ "$(grep -c '>>> ai-playbook >>>' "$TMP/home/$host")" -eq 1 ]]
done
cp "$TMP/home/.vimrc" "$TMP/before-vimrc"
mkdir -p "$TMP/failing-bin"
printf '#!/bin/sh\nexit 42\n' > "$TMP/failing-bin/awk"
chmod +x "$TMP/failing-bin/awk"
if PATH="$TMP/failing-bin:$PATH" SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" >/dev/null 2>&1; then
  echo 'FAIL: failed host update returned success' >&2
  exit 1
fi
cmp -s "$TMP/before-vimrc" "$TMP/home/.vimrc"
SYNC_PLAYBOOK_HOSTNAME="$DEFAULT" "$SYNC" >/dev/null
cmp -s "$TMP/before-vimrc" "$TMP/home/.vimrc"
printf 'PASS: host source blocks update safely and preserve personal content\n'
