#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd -P)
box="$repo_root/scripts/agent-box.sh"
command -v sandbox-exec >/dev/null || { printf 'SKIP: sandbox-exec is unavailable\n'; exit 0; }
tmp=$(mktemp -d "${TMPDIR:-/tmp}/agent-box-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
project="$tmp/project"
readonly_dir="$tmp/readonly"
write_dir="$tmp/write"
mkdir -p "$project" "$readonly_dir" "$write_dir" "$write_dir/private"
printf 'readable fixture\n' >"$readonly_dir/input.txt"
printf 'prompt fixture\n' >"$project/test32K.txt"

profile=$($box --print-profile --)
[[ "$profile" == *'(deny file-read* (subpath "'"$HOME"'/.ssh"))'* ]]
[[ "$profile" == *'(deny file-write*)'* ]]
[[ "$profile" != *'(subpath "")'* ]]
docker_profile=$($box --docker --print-profile --)
[[ "$docker_profile" == *"$HOME/.docker/run"* ]]

(cd "$project" && "$box" -- /usr/bin/touch allowed.txt)
[[ -f "$project/allowed.txt" ]]
listing=$(cd "$project" && "$box" -- /bin/ls -1)
[[ "$listing" == *allowed.txt* ]]
[[ $(cd "$project" && "$box" -- /usr/bin/head -n 1 test32K.txt) == 'prompt fixture' ]]
[[ $(cd "$project" && "$box" -- /usr/bin/tail -n 1 test32K.txt) == 'prompt fixture' ]]

if (cd "$project" && "$box" -- /usr/bin/touch "$tmp/blocked.txt" >/dev/null 2>&1); then
  printf 'FAIL: write outside the project unexpectedly succeeded\n' >&2
  exit 1
fi

(cd "$project" && "$box" --read-write "$write_dir" -- /usr/bin/touch "$write_dir/allowed.txt")
[[ -f "$write_dir/allowed.txt" ]]

read_output=$(cd "$project" && "$box" --read-only "$readonly_dir" -- /bin/cat "$readonly_dir/input.txt")
[[ "$read_output" == 'readable fixture' ]]

(cd "$project" && "$box" --read-write "$write_dir" --read-only "$write_dir/private" -- /usr/bin/touch "$write_dir/allowed.txt")
if (cd "$project" && "$box" --read-write "$write_dir" --read-only "$write_dir/private" -- /usr/bin/touch "$write_dir/private/blocked.txt" >/dev/null 2>&1); then
  printf 'FAIL: nested read-only path unexpectedly accepted a write\n' >&2
  exit 1
fi

if (cd "$project" && "$box" --deny-read "$readonly_dir" -- /bin/cat "$readonly_dir/input.txt" >/dev/null 2>&1); then
  printf 'FAIL: explicitly denied read unexpectedly succeeded\n' >&2
  exit 1
fi

fake_bin="$tmp/bin"
mkdir -p "$fake_bin"
cat >"$fake_bin/goose" <<'FAKE_GOOSE'
#!/usr/bin/env bash
[[ "${GOOSE_MODE:-}" == auto && "$PWD" == *agent-box-test* && -f test32K.txt ]] || exit 9
printf 'GOOSE_OK %s\n' "$*"
FAKE_GOOSE
cat >"$fake_bin/codex" <<'FAKE_CODEX'
#!/usr/bin/env bash
printf 'CODEX_ARGS'
printf ' <%s>' "$@"
printf '\n'
FAKE_CODEX
chmod +x "$fake_bin/goose" "$fake_bin/codex"
goose_output=$(cd "$project" && PATH="$fake_bin:$PATH" "$box" -- goose run -i test32K.txt)
[[ "$goose_output" == 'GOOSE_OK run -i test32K.txt' ]]
codex_output=$(cd "$project" && PATH="$fake_bin:$PATH" "$box" -- codex exec status)
[[ "$codex_output" == 'CODEX_ARGS <--sandbox> <workspace-write> <--ask-for-approval> <on-request> <exec> <status>' ]]

printf 'PASS: agent-box scope checks\n'
