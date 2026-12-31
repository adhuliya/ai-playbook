#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd -P)
manager="$repo_root/scripts/local-agents/muse-server.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/muse-server-test.XXXXXX")
cleanup() {
  local status=$?
  if ((status != 0)) && [[ -f "$tmp/state/muse-server/server.log" ]]; then
    tail -n 15 "$tmp/state/muse-server/server.log" >&2
  fi
  if ((status == 0)); then rm -rf "$tmp"; else printf 'debug fixtures: %s\n' "$tmp" >&2; fi
  exit "$status"
}
trap cleanup EXIT
model_dir="$tmp/model"
mkdir -p "$model_dir"
printf 'test model placeholder\n' >"$model_dir/Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf"
printf 'test draft placeholder\n' >"$model_dir/dflash-Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf"
port=$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()')

cat >"$tmp/health.py" <<'PYTHON'
from http.server import BaseHTTPRequestHandler, HTTPServer
import sys

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200 if self.path == "/health" else 404)
        self.end_headers()
        self.wfile.write(b"ok")
    def log_message(self, *_):
        pass

HTTPServer(("127.0.0.1", int(sys.argv[1])), Handler).serve_forever()
PYTHON
cat >"$tmp/fake-llama-server" <<'FAKE'
#!/usr/bin/env bash
while (($#)); do
  printf '%s\n' "$1" >>"$FAKE_ARGS_FILE"
  if [[ "$1" == --port ]]; then port=$2; shift 2; else shift; fi
done
exec python3 "$FAKE_SERVER_SCRIPT" "$port"
FAKE
chmod +x "$tmp/fake-llama-server"

export XDG_STATE_HOME="$tmp/state"
export LLAMA_SERVER_BIN="$tmp/fake-llama-server"
export FAKE_SERVER_SCRIPT="$tmp/health.py"
export FAKE_ARGS_FILE="$tmp/server-args"
"$manager" configure --slots 2 --port "$port" --model-dir "$model_dir" >/dev/null
[[ $(cat "$XDG_STATE_HOME/muse-server/config") == *'slots=2'* ]]
if "$manager" configure --slots 3 >/dev/null 2>&1; then
  printf 'FAIL: invalid slot count was accepted\n' >&2
  exit 1
fi
"$manager" start | grep -q '^ready:'
grep -A1 -- '--parallel' "$FAKE_ARGS_FILE" | grep -q '^2$'
grep -A1 -- '--ctx-size' "$FAKE_ARGS_FILE" | grep -q '^131072$'
"$manager" status | grep -q '^ready:'
"$manager" restart | grep -q '^ready:'
"$manager" stop | grep -q '^stopped llama-server'
"$manager" status | grep -q '^stopped$'

sleep 30 &
unmanaged_pid=$!
printf '%s\n' "$unmanaged_pid" >"$XDG_STATE_HOME/muse-server/server.pid"
printf 'not the recorded process identity\n' >"$XDG_STATE_HOME/muse-server/server.identity"
"$manager" stop >/dev/null
kill -0 "$unmanaged_pid"
kill "$unmanaged_pid"
wait "$unmanaged_pid" 2>/dev/null || true

printf 'PASS: muse-server lifecycle and PID ownership checks\n'
