#!/usr/bin/env bash
# Manage the llama-server process started by this script.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: muse-server.sh COMMAND [OPTIONS]

Commands:
  configure [--slots 1|2] [--port PORT] [--model-dir DIR]
  start
  status
  restart
  stop

Configuration is stored under $XDG_STATE_HOME/muse-server (default:
~/.local/state/muse-server). One slot uses 64K context; two use 128K total.
USAGE
}

die() { printf 'muse-server: %s\n' "$*" >&2; exit 1; }

state_root=${XDG_STATE_HOME:-"$HOME/.local/state"}
state_dir="$state_root/muse-server"
config_file="$state_dir/config"
pid_file="$state_dir/server.pid"
identity_file="$state_dir/server.identity"
log_file="$state_dir/server.log"
model_dir="${MUSE_MODEL_DIR:-$HOME/.local/share/models/muse-glimmer-1.5}"
slots=1
port=8080

load_config() {
  [[ -f "$config_file" ]] || return 0
  while IFS= read -r line || [[ -n "$line" ]]; do
    key=${line%%=*}
    value=${line#*=}
    case "$key" in
      slots) slots=$value ;;
      port) port=$value ;;
      model_dir) model_dir=$value ;;
    esac
  done <"$config_file"
}

validate_config() {
  [[ "$slots" == 1 || "$slots" == 2 ]] || die 'slots must be 1 or 2'
  [[ "$port" =~ ^[0-9]+$ ]] && ((port >= 1 && port <= 65535)) || die 'port must be between 1 and 65535'
  [[ "$model_dir" == /* && "$model_dir" != *$'\n'* && "$model_dir" != *$'\r'* ]] || die 'model directory must be an absolute path without newlines'
}

process_identity() {
  local pid=$1
  ps -p "$pid" -o lstart= 2>/dev/null | sed 's/^[[:space:]]*//'
}

owned_pid() {
  [[ -s "$pid_file" && -s "$identity_file" ]] || return 1
  local pid expected actual
  pid=$(<"$pid_file")
  [[ "$pid" =~ ^[0-9]+$ ]] || return 1
  expected=$(<"$identity_file")
  actual=$(process_identity "$pid")
  [[ -n "$actual" && "$actual" == "$expected" ]]
}

health_check() {
  curl --silent --show-error --fail --max-time 2 "http://127.0.0.1:$port/health" >/dev/null 2>&1
}

listener_is_owned() {
  local listener
  listener=$(lsof -nP -iTCP:"$port" -sTCP:LISTEN -t 2>/dev/null | head -n 1 || true)
  [[ -n "$listener" && -s "$pid_file" && "$listener" == "$(<"$pid_file")" ]]
}

stop_owned() {
  if [[ ! -d "$state_dir" ]]; then
    printf 'llama-server is not running under this manager\n'
    return 0
  fi
  if ! owned_pid; then
    rm -f "$pid_file" "$identity_file"
    printf 'llama-server is not running under this manager\n'
    return 0
  fi
  local pid i
  pid=$(<"$pid_file")
  kill -TERM "$pid" 2>/dev/null || true
  for i in {1..60}; do
    if ! owned_pid; then
      rm -f "$pid_file" "$identity_file"
      printf 'stopped llama-server (pid %s)\n' "$pid"
      return 0
    fi
    sleep 0.5
  done
  die "process $pid is still running; left it untouched after the graceful stop timeout"
}

start_server() {
  validate_config
  if owned_pid; then
    printf 'llama-server already running (pid %s)\n' "$(<"$pid_file")"
    health_check || die 'managed server is running but its health endpoint is not ready'
    return 0
  fi
  rm -f "$pid_file" "$identity_file"
  local server_bin model draft context pid actual i
  server_bin=${LLAMA_SERVER_BIN:-$(command -v llama-server || true)}
  [[ -x "$server_bin" ]] || die 'llama-server is missing; install it with Homebrew or set LLAMA_SERVER_BIN'
  model="$model_dir/Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf"
  draft="$model_dir/dflash-Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf"
  [[ -s "$model" && -s "$draft" ]] || die "model/drafter missing under $model_dir; run playbook/scripts/fetch-muse-glimmer-1.5.sh first"
  context=$((slots * 65536))
  mkdir -p "$state_dir"
  chmod 700 "$state_dir"
  nohup "$server_bin" \
    --model "$model" \
    --model-draft "$draft" \
    --spec-type draft-dflash2 \
    --spec-draft-n-max 15 \
    --no-mmproj \
    --gpu-layers 99 \
    --gpu-layers-draft 99 \
    --flash-attn on \
    --parallel "$slots" \
    --ctx-size "$context" \
    --cache-type-k q8_0 \
    --cache-type-v q8_0 \
    --jinja \
    --temp 1.0 \
    --top-p 0.95 \
    --top-k 64 \
    --reasoning-effort medium \
    --host 127.0.0.1 \
    --port "$port" \
    --alias muse-glimmer-1.5 \
    >>"$log_file" 2>&1 </dev/null &
  pid=$!
  printf '%s\n' "$pid" >"$pid_file"
  for i in {1..20}; do
    actual=$(process_identity "$pid" || true)
    [[ -n "$actual" ]] && break
    sleep 0.1
  done
  [[ -n "${actual:-}" ]] || { rm -f "$pid_file" "$identity_file"; die 'server process exited during startup; inspect the log'; }
  printf '%s\n' "$actual" >"$identity_file"
  chmod 600 "$pid_file" "$identity_file"
  for i in {1..240}; do
    owned_pid || { rm -f "$pid_file" "$identity_file"; die 'server exited during startup; inspect the log'; }
    if health_check && listener_is_owned; then
      printf 'ready: http://127.0.0.1:%s (slots=%s, context=%s, pid=%s)\n' "$port" "$slots" "$context" "$pid"
      return 0
    fi
    sleep 0.5
  done
  stop_owned
  die 'server did not become healthy within 120 seconds; inspect the log'
}

command=${1:-}
[[ -n "$command" ]] || { usage >&2; exit 2; }
shift || true
load_config

case "$command" in
  configure)
    while (($#)); do
      case "$1" in
        --slots) (($# >= 2)) || die '--slots needs 1 or 2'; slots=$2; shift 2 ;;
        --port) (($# >= 2)) || die '--port needs a number'; port=$2; shift 2 ;;
        --model-dir) (($# >= 2)) || die '--model-dir needs a path'; model_dir=$2; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) die "unknown configure option: $1" ;;
      esac
    done
    validate_config
    mkdir -p "$state_dir"
    chmod 700 "$state_dir"
    umask 077
    printf 'slots=%s\nport=%s\nmodel_dir=%s\n' "$slots" "$port" "$model_dir" >"$config_file"
    printf 'configured: slots=%s context=%s port=%s model_dir=%s\n' "$slots" "$((slots * 65536))" "$port" "$model_dir"
    ;;
  start) (($# == 0)) || die 'start takes no options; use configure first'; start_server ;;
  status)
    (($# == 0)) || die 'status takes no options'
    if owned_pid; then
      if health_check && listener_is_owned; then printf 'ready: http://127.0.0.1:%s (pid=%s)\n' "$port" "$(<"$pid_file")"; else printf 'running, not ready (pid=%s)\n' "$(<"$pid_file")"; fi
    else
      printf 'stopped\n'
    fi
    ;;
  stop) (($# == 0)) || die 'stop takes no options'; stop_owned ;;
  restart) (($# == 0)) || die 'restart takes no options'; stop_owned; start_server ;;
  -h|--help|help) usage ;;
  *) die "unknown command: $command" ;;
esac
