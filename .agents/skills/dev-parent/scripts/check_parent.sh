#!/usr/bin/env bash
# Read-only structural check for a parent workspace.

parent_git_root() {
  local top
  top=$(git -C "$1" rev-parse --show-toplevel 2>/dev/null) || return 1
  (cd "$top" && pwd -P)
}

parent_kind() {
  local marker="$1/playbook/parent/PARENT.md" value count
  [[ -f "$marker" ]] || { echo "missing PARENT.md" >&2; return 1; }
  value=$(sed -n '1,16p' "$marker" | awk -F'|' '$0 ~ /^\|[[:space:]]*version[[:space:]]*\|[^|]*\|[[:space:]]*$/ {v=$3; gsub(/^[[:space:]]+|[[:space:]]+$/, "", v); print v}')
  count=$(sed -n '1,16p' "$marker" | awk '/^\|[[:space:]]*version[[:space:]]*\|[^|]*\|[[:space:]]*$/ {n++} END {print n+0}')
  [[ "$count" == 1 ]] || { echo "expected exactly one 'version' row in the first 16 lines; found $count" >&2; return 1; }
  [[ "$value" == 1 ]] || { echo "unsupported dev-parent version '$value'; expected 1" >&2; return 1; }
  value=$(sed -n '1,16p' "$marker" | awk -F'|' '$0 ~ /^\|[[:space:]]*kind[[:space:]]*\|[^|]*\|[[:space:]]*$/ {v=$3; gsub(/^[[:space:]]+|[[:space:]]+$/, "", v); print v}')
  count=$(sed -n '1,16p' "$marker" | awk '/^\|[[:space:]]*kind[[:space:]]*\|[^|]*\|[[:space:]]*$/ {n++} END {print n+0}')
  [[ "$count" == 1 ]] || { echo "expected exactly one 'kind' row in the first 16 lines; found $count" >&2; return 1; }
  [[ "$value" == exclusive || "$value" == aggregate ]] || { echo "invalid parent kind '$value'; expected exclusive or aggregate" >&2; return 1; }
  printf '%s\n' "$value"
}

check_children() {
  local root=$1 kind=$2 config="$1/.gitmodules" paths branches pathrow key path name count branch child top ckind err row seen=$'\n' branchkey
  [[ -f "$config" ]] || return 0
  paths=$(git config -f "$config" --get-regexp '^submodule\..*\.path$' 2>&1); local rc=$?
  if [[ $rc -gt 1 ]]; then errors+=("$paths"); return; fi
  branches=$(git config -f "$config" --get-regexp '^submodule\..*\.branch$' 2>&1); rc=$?
  if [[ $rc -gt 1 ]]; then errors+=("$branches"); return; fi
  while IFS= read -r pathrow; do
    [[ -n "$pathrow" ]] || continue
    key=${pathrow%%[[:space:]]*}; path=${pathrow#"$key"}; path=${path#?}; name=${key#submodule.}; name=${name%.path}
    count=$(printf '%s\n' "$paths" | awk -v k="$key" '$1 == k {n++} END {print n+0}')
    if [[ $count != 1 ]]; then errors+=("expected exactly one submodule.$name.path declaration; found $count"); continue; fi
    if [[ ! "$path" =~ ^modules/[^/]+$ || "$path" == modules/. || "$path" == modules/.. ]]; then errors+=("child path must be modules/<name>: $path"); continue; fi
    if [[ "$seen" == *$'\n'"$path"$'\n'* ]]; then errors+=("duplicate child path: $path"); continue; fi
    seen+="$path"$'\n'
    branchkey="submodule.$name.branch"
    count=$(printf '%s\n' "$branches" | awk -v k="$branchkey" '$1 == k {n++} END {print n+0}')
    if [[ $count != 1 ]]; then errors+=("expected exactly one submodule.$name.branch declaration; found $count")
    else
      branch=$(printf '%s\n' "$branches" | awk -v k="$branchkey" '$1 == k {sub(/^[^[:space:]]+[[:space:]]+/, ""); print; exit}')
      if [[ "$branch" == . ]] || ! git check-ref-format --branch "$branch" >/dev/null 2>&1; then errors+=("invalid submodule.$name.branch declaration: '$branch'"); fi
    fi
    child="$root/$path"; top=$(parent_git_root "$child" 2>/dev/null || true)
    if [[ ! -d "$child" || -z "$top" || "$top" != "$(cd "$child" && pwd -P)" ]]; then warnings+=("uninitialized child: $path"); continue; fi
    if [[ "$kind" == aggregate ]]; then
      err=$(parent_kind "$child" 2>&1); rc=$?
      if [[ $rc != 0 ]]; then errors+=("aggregate child $path: $err")
      elif [[ "$err" != exclusive ]]; then errors+=("aggregate child $path has kind '$err'; expected 'exclusive'")
      else check_children "$child" exclusive; fi
    fi
  done <<< "$paths"
  while IFS= read -r row; do
    [[ -n "$row" ]] || continue
    key=${row%%[[:space:]]*}; name=${key#submodule.}; name=${name%.branch}
    if ! printf '%s\n' "$paths" | awk -v k="submodule.$name.path" '$1 == k {found=1} END {exit !found}'; then errors+=("submodule '$name' declares a branch without a path"); fi
  done <<< "$branches"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  root=$PWD
  while (($#)); do case "$1" in --root) [[ $# -ge 2 ]] || exit 2; root=$2; shift 2;; *) echo "unknown argument: $1" >&2; exit 2;; esac; done
  if [[ ! -d "$root" ]]; then echo "ERROR: not inside a Git repository: $root"; exit 1; fi
  root=$(cd "$root" && pwd -P)
  top=$(parent_git_root "$root" || true)
  if [[ -z "$top" ]]; then echo "ERROR: not inside a Git repository: $root"; exit 1; fi
  if [[ "$top" != "$root" ]]; then echo "ERROR: run from the repository root: $top"; exit 1; fi
  kind=$(parent_kind "$root" 2>&1); rc=$?
  if [[ $rc != 0 ]]; then echo "ERROR: $kind"; exit 1; fi
  errors=(); warnings=()
  for dir in .dev-notes modules; do [[ -d "$root/$dir" ]] || errors+=("missing required directory $dir/"); done
  check_children "$root" "$kind"
  printf 'Parent: %s (%s, dev-parent v1)\n' "$root" "$kind"
  count=$(git config -f "$root/.gitmodules" --get-regexp '^submodule\..*\.path$' 2>/dev/null | awk 'END {print NR+0}')
  if ((count)); then echo "Children: $count (.gitmodules)"; else echo 'Children: none (.gitmodules)'; fi
  for warning in "${warnings[@]}"; do echo "WARN: $warning"; done
  for error in "${errors[@]}"; do echo "ERROR: $error"; done
  ((${#errors[@]} == 0)) || exit 1
  echo 'OK: parent layout is valid'
fi
