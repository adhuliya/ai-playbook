#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd "$(dirname "$0")" && pwd -P)
box="$script_dir/agent-box.sh"
image=${1:-alpine:3.16.3}
docker_bin=$(command -v docker || true)
[[ -n "$docker_bin" ]] || { printf 'docker CLI is missing\n' >&2; exit 1; }

if ! "$box" --docker -- "$docker_bin" image inspect "$image" >/dev/null 2>&1; then
  printf 'image %s is not cached; smoke test will not pull images\n' "$image" >&2
  exit 1
fi

tmp=$(mktemp -d /private/tmp/docker-box-smoke.XXXXXX)
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT HUP INT TERM
input_dir="$tmp/input"
output_dir="$tmp/output"
mkdir -p "$input_dir" "$output_dir"
printf 'docker-box-fixture\n' >"$input_dir/message.txt"

"$box" --docker -- "$docker_bin" run --rm --pull=never --network none --read-only \
  --cap-drop ALL --security-opt no-new-privileges:true \
  --mount "type=bind,src=$input_dir,dst=/input,readonly" \
  --mount "type=bind,src=$output_dir,dst=/output" \
  "$image" sh -eu -c '
    test "$(cat /input/message.txt)" = docker-box-fixture
    if touch /input/should-not-write 2>/dev/null; then exit 3; fi
    printf "container-output\\n" > /output/result.txt
  '

[[ -f "$output_dir/result.txt" ]] || { printf 'container did not create output\n' >&2; exit 1; }
[[ "$(cat "$output_dir/result.txt")" == container-output ]] || { printf 'container output did not match\n' >&2; exit 1; }
printf 'PASS: Docker read-only input and writable output smoke (%s)\n' "$image"
