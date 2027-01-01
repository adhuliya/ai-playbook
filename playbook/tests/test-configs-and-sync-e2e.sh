#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd -P)"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/configs-e2e.XXXXXX")"
profile="config-e2e-$$"
profile_dir="$root/playbook/machines/$profile"
trap 'rm -rf "$tmp" "$profile_dir"' EXIT
mkdir -p "$tmp/bin" "$tmp/home" "$profile_dir"
cat > "$profile_dir/syncmap.txt" <<MAP
configs/vim:$tmp/home/.playbook/vim
configs/zsh:$tmp/home/.playbook/zsh
scripts/agent-request.sh:$tmp/home/.playbook/agent-request.sh
scripts/vim-agent-run.sh:$tmp/home/.playbook/vim-agent-run.sh
MAP
HOME="$tmp/home" bash "$root/playbook/scripts/sync-playbook.sh" --machine "$profile" >/dev/null
for name in codex claude agent; do
cat > "$tmp/bin/$name" <<'FAKE'
#!/usr/bin/env bash
name="${0##*/}"
if [[ "$name" == codex ]]; then
  printf 'codex diagnostics\n' >&2
  if [[ "${FAKE_FAIL:-0}" == 1 ]]; then exit 7; fi
  while [[ $# -gt 0 ]]; do
    if [[ "$1" == -o ]]; then printf 'fake codex response\n' > "$2"; break; fi
    shift
  done
else
  printf 'fake %s response\n' "$name"
fi
FAKE
chmod +x "$tmp/bin/$name"
done
export HOME="$tmp/home" PATH="$tmp/bin:$PATH"
printf 'question\n' > "$tmp/prompt"
bash "$HOME/.playbook/vim-agent-run.sh" ask "$tmp/prompt" "$tmp/out" > "$tmp/result" 2> "$tmp/errors"
[[ ! -s "$tmp/errors" ]]
grep -qx 'fake codex response' "$tmp/result"
if FAKE_FAIL=1 bash "$HOME/.playbook/vim-agent-run.sh" ask "$tmp/prompt" "$tmp/out" > "$tmp/result" 2> "$tmp/errors"; then exit 1; fi
grep -qx "codex diagnostics" "$tmp/errors"
for provider in claude cursor; do
  AGENT_PROVIDER="$provider" bash "$HOME/.playbook/vim-agent-run.sh" edit "$tmp/prompt" "$tmp/out" > "$tmp/result"
  if [[ "$provider" == cursor ]]; then expected=agent; else expected=claude; fi
  grep -qx "fake $expected response" "$tmp/result"
done
if AGENT_PROVIDER=invalid bash "$HOME/.playbook/agent-request.sh" < "$tmp/prompt" >/dev/null 2>&1; then exit 1; fi
mv "$tmp/bin/codex" "$tmp/bin/codex.saved"
PATH="$tmp/bin:/usr/bin:/bin" bash "$HOME/.playbook/agent-request.sh" < "$tmp/prompt" > "$tmp/result"
grep -qx 'fake claude response' "$tmp/result"
if PATH="$tmp/bin:/usr/bin:/bin" AGENT_PROVIDER=codex bash "$HOME/.playbook/agent-request.sh" < "$tmp/prompt" >/dev/null 2>&1; then exit 1; fi
mv "$tmp/bin/codex.saved" "$tmp/bin/codex"
cat > "$tmp/vim-check.vim" <<'VIM'
call setline(1, 'sample text')
call feedkeys("test question\<CR>", 't')
execute substitute(maparg(' aa', 'n'), '<CR>$', '', '')
let content = join(getbufline('agent-ask', 1, '$'), "\n")
if content !~# 'fake codex response'
  cquit 1
endif
wincmd p
call feedkeys("rewrite text\<CR>", 't')
execute substitute(maparg(' ae', 'n'), '<CR>$', '', '')
if !bufexists('agent-new') || join(getbufline('agent-new', 1, '$'), "\n") !~# 'fake codex response'
  cquit 2
endif
if join(getbufline(bufnr('#'), 1, '$'), "\n") !~# 'sample text'
  cquit 3
endif
qa!
VIM
vim -Nu "$HOME/.playbook/vim/vimrc" -n -es -S "$tmp/vim-check.vim"
python3 "$root/playbook/tests/test-zsh-agent.py"
bash "$root/playbook/tests/test-vim-package.sh"
printf 'PASS: Vim runner selects providers and returns their responses\n'
