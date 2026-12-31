#!/usr/bin/env bash
set -euo pipefail

export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0=core.excludesfile
export GIT_CONFIG_VALUE_0=/dev/null

tmp=$(mktemp -d "${TMPDIR:-/tmp}/contribution-path-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
main="$tmp/playbook-main"
parent="$tmp/parent-checkout"
project="$tmp/project"

init_repo() {
  local repo="$1"
  mkdir -p "$repo"
  git -C "$repo" init -q -b main
  git -C "$repo" config user.name 'contribution-path test'
  git -C "$repo" config user.email 'contribution-path-test@example.invalid'
}

init_repo "$main"
mkdir -p "$main/.agents/skills"
printf 'base playbook\n' >"$main/AGENTS.md"
printf 'name: dev-base\n' >"$main/.agents/skills/base.md"
git -C "$main" add AGENTS.md .agents
git -C "$main" commit -qm 'base playbook'

git clone -q "$main" "$parent"
git -C "$parent" config user.name 'contribution-path test'
git -C "$parent" config user.email 'contribution-path-test@example.invalid'
printf 'shared guidance update\n' >>"$parent/AGENTS.md"
git -C "$parent" add AGENTS.md
git -C "$parent" commit -qm 'shared-only guidance update'
shared_commit=$(git -C "$parent" rev-parse HEAD)

init_repo "$project"
printf 'project content\n' >"$project/source.txt"
git -C "$project" add source.txt
git -C "$project" commit -qm 'project fixture'

mkdir -p "$parent/playbook/parent"
cat >"$parent/playbook/parent/PARENT.md" <<'EOF'
# Parent workspace

| Key | Value |
|---|---|
| dev-parent | 1 |
| kind | exclusive |
EOF
mkdir -p "$parent/.dev-notes" "$parent/modules"
: >"$parent/.dev-notes/.gitkeep"
: >"$parent/modules/.gitkeep"
git -C "$parent" -c protocol.file.allow=always submodule add "$project" modules/project >/dev/null
git -C "$parent" add playbook/parent/PARENT.md .dev-notes modules .gitmodules
git -C "$parent" commit -qm 'parent-specific state'

git -C "$main" fetch -q "$parent" "$shared_commit"
git -C "$main" cherry-pick "$shared_commit" >/dev/null
grep -q 'shared guidance update' "$main/AGENTS.md" || { printf 'FAIL: shared change did not arrive\n' >&2; exit 1; }
for path in playbook/parent/PARENT.md .dev-notes modules .gitmodules; do
  [[ ! -e "$main/$path" ]] || { printf 'FAIL: parent-specific path reached main: %s\n' "$path" >&2; exit 1; }
done
git -C "$parent" ls-tree HEAD modules/project | grep -q '^160000 commit ' || {
  printf 'FAIL: parent fixture does not contain a project gitlink\n' >&2
  exit 1
}
printf 'PASS: cherry-picked shared commit without playbook/parent/PARENT.md, .dev-notes, modules, .gitmodules, or a submodule pointer\n'
