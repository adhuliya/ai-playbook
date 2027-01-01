#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd -P)"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/vim-package.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/.playbook" "$tmp/repo" "$tmp/outside"
cp -R "$root/playbook/configs/vim" "$tmp/.playbook/vim"
git -C "$tmp/repo" init -q
printf 'tracked line\n' > "$tmp/repo/tracked.txt"
git -C "$tmp/repo" add tracked.txt
git -C "$tmp/repo" -c user.name='Fixture Author' -c user.email='fixture@example.invalid' commit -qm 'fixture blame summary'
printf 'outside\n' > "$tmp/outside/plain.txt"
cat > "$tmp/check.vim" <<'VIM'
if !has('popupwin') || !exists('g:loaded_gitgutter') || !exists('g:blamer_loaded') || !g:blamer_enabled || exists(':BlamerToggle') != 2
  cquit 1
endif
let messages = blamer#GetMessages(expand('%:p'), 1, 1)
if type(messages) != v:t_list || len(messages) != 1 || messages[0] !~# 'fixture blame summary'
  cquit 2
endif
call blamer#Show()
if empty(popup_list()) | cquit 6 | endif
if join(getbufline(winbufnr(popup_list()[-1]), 1, '$'), ' ') !~# 'fixture blame summary' | cquit 7 | endif
BlamerToggle
if g:blamer_enabled != 0 | cquit 3 | endif
BlamerToggle
if g:blamer_enabled != 1 | cquit 4 | endif
execute 'edit' fnameescape($BLAMER_OUTSIDE)
if blamer#IsBufferGitTracked() != 0 | cquit 5 | endif
qa!
VIM
HOME="$tmp" BLAMER_OUTSIDE="$tmp/outside/plain.txt" vim -Nu "$tmp/.playbook/vim/vimrc" -n -es "$tmp/repo/tracked.txt" -S "$tmp/check.vim"
printf 'PASS: Vim loads both plugins, toggles blamer, and reads Git blame\n'
