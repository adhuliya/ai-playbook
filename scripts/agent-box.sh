#!/usr/bin/env bash
# Run a command with a macOS sandbox around the current project.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: agent-box.sh [scope options] [--print-profile] -- COMMAND [ARG...]

Options:
  --read-only DIR              Keep this path read-only, even inside a writable directory
  --read-write DIR             Add a read/write path
  --deny-read DIR              Deny reads under an additional path
  --deny-write DIR             Deny writes under an additional path
  --no-project-write           Do not allow writes under the current directory
  --docker                     Allow Docker Desktop daemon socket access
  --print-profile              Print the generated profile instead of running a command

Examples:
  agent-box.sh -- goose run -i test32K.txt
  agent-box.sh --read-write ../shared -- codex --sandbox workspace-write --ask-for-approval on-request
  agent-box.sh --read-write ../shared --read-only ../shared/private -- codex
USAGE
}

die() { printf 'agent-box: %s\n' "$*" >&2; exit 2; }

canonical_dir() {
  [[ -d "$1" ]] || die "directory does not exist: $1"
  (cd "$1" && pwd -P)
}

sbpl_string() {
  local escaped=${1//\\/\\\\}
  escaped=${escaped//\"/\\\"}
  [[ "$escaped" != *$'\n'* && "$escaped" != *$'\r'* ]] || die 'paths containing newlines are unsupported'
  printf '"%s"' "$escaped"
}

project_write=1
show_profile=0
docker_access=0
read_only_dirs=()
read_write_dirs=()
deny_read_dirs=()
deny_write_dirs=()
while (($#)); do
  case "$1" in
    --)
      shift
      break
      ;;
    --read-only|--read-write|--deny-read|--deny-write)
      (($# >= 2)) || die "$1 needs a directory"
      path=$(canonical_dir "$2")
      case "$1" in
        --read-only) read_only_dirs+=("$path") ;;
        --read-write) read_write_dirs+=("$path") ;;
        --deny-read) deny_read_dirs+=("$path") ;;
        --deny-write) deny_write_dirs+=("$path") ;;
      esac
      shift 2
      ;;
    --no-project-write)
      project_write=0
      shift
      ;;
    --docker)
      docker_access=1
      shift
      ;;
    --print-profile)
      show_profile=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *) die "unknown option: $1 (options must come before --)" ;;
  esac
done

if ((!show_profile)) && (($# == 0)); then
  usage >&2
  exit 2
fi
workdir=$(pwd -P)
home_dir=$(cd "$HOME" && pwd -P)

profile=$(mktemp "${TMPDIR:-/tmp}/agent-box.XXXXXX")
trap 'rm -f "$profile"' EXIT
{
  printf '(version 1)\n(allow default)\n'
  # Keep these sensitive locations denied in both read scopes.
  for secret in "$home_dir/.ssh" "$home_dir/.aws" "$home_dir/.gnupg" "$home_dir/Library/Keychains"; do
    printf '(deny file-read* (subpath %s))\n' "$(sbpl_string "$secret")"
  done
  for dir in "${deny_read_dirs[@]-}"; do
    [[ -n "$dir" ]] || continue
    printf '(deny file-read* (subpath %s))\n' "$(sbpl_string "$dir")"
  done

  printf '(deny file-write*)\n'
  if ((project_write)); then
    printf '(allow file-write* (subpath %s))\n' "$(sbpl_string "$workdir")"
  fi
  for dir in "${read_write_dirs[@]-}"; do
    [[ -n "$dir" ]] || continue
    printf '(allow file-write* (subpath %s))\n' "$(sbpl_string "$dir")"
  done
  for dir in "${read_only_dirs[@]-}"; do
    [[ -n "$dir" ]] || continue
    printf '(deny file-write* (subpath %s))\n' "$(sbpl_string "$dir")"
  done
  for dir in "${deny_write_dirs[@]-}"; do
    [[ -n "$dir" ]] || continue
    printf '(deny file-write* (subpath %s))\n' "$(sbpl_string "$dir")"
  done
  if ((docker_access)); then
    printf '(allow file-write* (subpath %s))\n' "$(sbpl_string "$home_dir/.docker/run")"
  fi
} >"$profile"

if ((show_profile)); then
  cat "$profile"
  exit 0
fi

if [[ "${1##*/}" == goose ]]; then
  export GOOSE_MODE=auto
elif [[ "${1##*/}" == codex ]]; then
  shift
  set -- codex --sandbox workspace-write --ask-for-approval on-request "$@"
fi

set +e
sandbox-exec -f "$profile" "$@"
status=$?
set -e
exit "$status"
