#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd -P)"
bash "$root/playbook/tests/test-configs-and-sync-e2e.sh"
