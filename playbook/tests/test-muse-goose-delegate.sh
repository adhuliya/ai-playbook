#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd -P)
helper="$repo_root/scripts/local-agents/muse-goose-delegate.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/muse-goose-delegate-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/state/goose" "$tmp/data/goose"
cat >"$tmp/bin/goose" <<'FAKE_GOOSE'
#!/usr/bin/env bash
[[ "${GOOSE_MODE:-}" == auto ]] || exit 10
[[ "${GOOSE_PROVIDER:-}" == openai ]] || exit 11
[[ "${GOOSE_MODEL:-}" == muse-glimmer-1.5 ]] || exit 12
[[ "${OPENAI_HOST:-}" == http://127.0.0.1:8080 ]] || exit 13
[[ "${TMPDIR:-}" == "$GOOSE_STATE_DIR" ]] || exit 16
[[ "$*" == *'--text Find the README and summarize it.'* ]] || exit 14
[[ "$*" == *'--no-session'* && "$*" == *'--max-turns 4'* ]] || exit 15
printf 'DELEGATE_OK\n'
FAKE_GOOSE
chmod +x "$tmp/bin/goose"

result=$(PATH="$tmp/bin:$PATH" GOOSE_STATE_DIR="$tmp/state/goose" GOOSE_DATA_DIR="$tmp/data/goose" MUSE_GOOSE_MAX_TURNS=4 \
  "$helper" 'Find the README and summarize it.')
[[ "$result" == DELEGATE_OK ]]
result=$(PATH="$tmp/bin:$PATH" GOOSE_STATE_DIR="$tmp/state/goose" GOOSE_DATA_DIR="$tmp/data/goose" \
  MUSE_GOOSE_INHERITED_SANDBOX=1 MUSE_GOOSE_MAX_TURNS=4 "$helper" 'Find the README and summarize it.')
[[ "$result" == DELEGATE_OK ]]
printf 'PASS: Goose delegation helper configuration and task forwarding\n'
