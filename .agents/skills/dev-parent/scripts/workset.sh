#!/usr/bin/env bash
# Inspect aggregate feature worksets without changing repositories.
set -o pipefail
script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
# shellcheck source=check_parent.sh
. "$script_dir/check_parent.sh"

fail() { printf 'error: %s\n' "$*" >&2; exit 1; }
resolve_dir() { (cd "$1" 2>/dev/null && pwd -P); }
require_aggregate() {
  local top kind
  top=$(parent_git_root "$1") || fail "not a Git repository root: $1"
  [[ "$top" == "$1" ]] || fail "not a Git repository root: $1"
  kind=$(parent_kind "$1") || exit 1
  [[ "$kind" == aggregate ]] || fail "feature worksets require an aggregate parent; found '$kind'"
}
sha256_text() {
  local digest tool
  for tool in sha256sum shasum openssl; do
    command -v "$tool" >/dev/null 2>&1 || continue
    case "$tool" in
      sha256sum) digest=$(printf %s "$1" | sha256sum 2>/dev/null | awk '{print $1}') || continue ;;
      shasum) digest=$(printf %s "$1" | shasum -a 256 2>/dev/null | awk '{print $1}') || continue ;;
      openssl) digest=$(printf %s "$1" | openssl dgst -sha256 2>/dev/null | awk '{print $NF}') || continue ;;
    esac
    if [[ ${#digest} == 64 && "$digest" != *[!0123456789abcdefABCDEF]* ]]; then
      printf '%s\n' "$digest" | tr 'A-F' 'a-f'
      return 0
    fi
  done
  printf '%s\n' 'error: no working SHA-256 command (sha256sum, shasum, or openssl)' >&2
  return 1
}
workset_filename() {
  local branch=$1 slug digest
  slug=$(LC_ALL=C printf '%s' "$branch" | LC_ALL=C sed -E 's/[^A-Za-z0-9._-]+/-/g; s/^[._-]+//; s/[._-]+$//' | LC_ALL=C tr '[:upper:]' '[:lower:]' | cut -c 1-56)
  [[ -n "$slug" ]] || slug=branch
  digest=$(sha256_text "$branch") || return 1
  printf '%s-%s.md\n' "$slug" "${digest:0:12}"
}
discover_children() {
  local parent=$1 prefix=$2 kind=$3 rows row key child rel name branch full top role initialized ckind
  [[ -f "$parent/.gitmodules" ]] || return 0
  rows=$(git config -f "$parent/.gitmodules" --get-regexp '^submodule\..*\.path$') || return 0
  while IFS= read -r row; do
    [[ -n "$row" ]] || continue
    key=${row%%[[:space:]]*}; child=${row#"$key"}; child=${child#?}; name=${key#submodule.}; name=${name%.path}
    branch=$(git config -f "$parent/.gitmodules" --get "submodule.$name.branch") || return 1
    if [[ "$prefix" == . ]]; then rel=$child; else rel="$prefix/$child"; fi
    full="$parent/$child"; initialized=no
    if [[ -d "$full" ]]; then
      top=$(parent_git_root "$full" 2>/dev/null || true)
      if [[ -n "$top" && "$top" == "$(resolve_dir "$full")" ]]; then initialized=yes; fi
    fi
    if [[ "$kind" == aggregate ]]; then role=exclusive-parent; else role=project; fi
    printf '%s\t%s\t%s\t%s\n' "$rel" "$role" "$initialized" "$branch"
    if [[ "$kind" == aggregate && "$initialized" == yes ]]; then
      ckind=$(parent_kind "$full") || return 1
      [[ "$ckind" == exclusive ]] || { printf 'error: aggregate child %s must be an exclusive parent\n' "$rel" >&2; return 1; }
      discover_children "$full" "$rel" exclusive || return 1
    fi
  done <<< "$rows"
}
# The fenced workset is Git's config format, parsed by Git on both platforms.
read_workset() {
  local source=$1 fences
  [[ -f "$source" ]] || fail "workset file does not exist: $source"
  temp_config=$(mktemp "${TMPDIR:-/tmp}/workset.XXXXXXXX") || fail 'cannot create temporary file'
  trap 'rm -f "$temp_config" "${temp_out:-}"; if [[ -n "${temp_dir:-}" ]]; then rm -rf "$temp_dir"; fi' EXIT
  fences=$(awk '/^```workset[[:space:]]*$/ {n++} END {print n+0}' "$source")
  [[ "$fences" == 1 ]] || fail "expected exactly one fenced workset block; found $fences"
  awk '
    /^```workset[[:space:]]*$/ {inside=1; next}
    inside && /^```[[:space:]]*$/ {inside=0; closed=1; next}
    inside {print}
    END {if (!closed) exit 1}
  ' "$source" > "$temp_config" || fail 'unterminated workset block'
  git config -f "$temp_config" --list >/dev/null 2>&1 || fail 'invalid workset text'
}
config_one() {
  local key=$1 value count
  value=$(git config -f "$temp_config" --get-all "$key" 2>/dev/null) || fail "missing $key"
  count=$(git config -f "$temp_config" --get-all "$key" 2>/dev/null | awk 'END {print NR}')
  [[ "$count" == 1 && -n "$value" && "$value" != *$'\t'* && "$value" != *$'\n'* && "$value" != *$'\r'* ]] || fail "$key must occur once and be nonempty without tabs or newlines"
  printf '%s\n' "$value"
}
module_path_valid() {
  local value=$1 rest part
  [[ "$value" =~ ^modules/[^/]+(/modules/[^/]+)*$ ]] || return 1
  rest=$value
  while [[ -n "$rest" ]]; do
    rest=${rest#modules/}; part=${rest%%/*}
    [[ "$part" != . && "$part" != .. ]] || return 1
    [[ "$rest" == "$part" ]] && break
    rest=${rest#*/}
  done
}
validate_workset_text() {
  local source=$1 root=$2 version name desc branch base worktree common expected head paths row key id path role change seen=$'\n' aggregates=0 value i owner child action state timestamp url default_branch ids
  local config_keys config_key
  config_keys=$(git config -f "$temp_config" --name-only --list) || fail 'invalid workset text'
  while IFS= read -r config_key; do
    case "$config_key" in
      workset.version|feature.name|feature.description|aggregate.branch|aggregate.basebranch|aggregate.worktree|aggregate.gitcommondir|aggregate.head) ;;
      *)
        if [[ "$config_key" =~ ^participant\.[0-9]+\.(path|role|branch|basebranch|changes|purpose)$ ]]; then
          id=${config_key#participant.}; id=${id%%.*}
          git config -f "$temp_config" --get "participant.$id.path" >/dev/null || fail "participant $id is missing its path"
        elif [[ "$config_key" =~ ^membership\.[0-9]+\.(owner|child|action|state|timestamp|url|defaultbranch)$ ]]; then
          id=${config_key#membership.}; id=${id%%.*}
          git config -f "$temp_config" --get "membership.$id.owner" >/dev/null || fail "membership $id is missing its owner"
        else fail "unknown workset field: $config_key"; fi ;;
    esac
  done <<< "$config_keys"
  version=$(config_one workset.version) || exit 1
  [[ "$version" == 1 ]] || fail "unsupported workset version: $version"
  name=$(config_one feature.name) || exit 1
  desc=$(config_one feature.description) || exit 1
  branch=$(config_one aggregate.branch) || exit 1
  base=$(config_one aggregate.basebranch) || exit 1
  worktree=$(config_one aggregate.worktree) || exit 1
  common=$(config_one aggregate.gitcommondir) || exit 1
  head=$(config_one aggregate.head) || exit 1
  [[ "$branch" != . && "$base" != . ]] && git check-ref-format --branch "$branch" >/dev/null 2>&1 && git check-ref-format --branch "$base" >/dev/null 2>&1 || fail 'invalid aggregate branch'
  [[ "$(resolve_dir "$worktree")" == "$root" ]] || fail 'workset belongs to a different aggregate worktree'
  expected=$(git -C "$root" rev-parse --git-common-dir) || fail 'cannot resolve Git directory'
  [[ "$expected" == /* ]] || expected="$root/$expected"
  [[ "$(resolve_dir "$expected")" == "$(resolve_dir "$common")" ]] || fail 'workset belongs to a different aggregate Git directory'
  [[ "$(basename "$source")" == "$(workset_filename "$branch")" ]] || fail 'workset filename does not match its aggregate branch'
  paths=$(git config -f "$temp_config" --get-regexp '^participant\.[0-9]+\.path$') || fail 'workset requires at least the aggregate participant'
  while IFS= read -r row; do
    key=${row%%[[:space:]]*}; id=${key#participant.}; id=${id%.path}
    path=$(config_one "$key") || exit 1
    [[ "$seen" != *$'\n'"$path"$'\n'* ]] || fail "duplicate participant path: $path"
    seen+="$path"$'\n'
    role=$(config_one "participant.$id.role") || exit 1
    case "$role" in aggregate|exclusive-parent|project) ;; *) fail "invalid participant role at $path";; esac
    if [[ "$path" == . && "$role" == aggregate ]]; then aggregates=$((aggregates + 1))
    elif [[ "$role" == aggregate ]] || ! module_path_valid "$path"; then fail "invalid participant path or role: $path"; fi
    for i in branch basebranch; do
      value=$(config_one "participant.$id.$i") || exit 1
      [[ "$value" != . ]] && git check-ref-format --branch "$value" >/dev/null 2>&1 || fail "participant $path has invalid $i"
    done
    change=$(config_one "participant.$id.changes") || exit 1
    case "$change" in content|gitlink|content,gitlink|gitlink,content) ;; *) fail "participant $path requires content and/or gitlink changes";; esac
  done <<< "$paths"
  [[ "$aggregates" == 1 ]] || fail "workset requires exactly one aggregate participant at path '.'"
  ids=$(git config -f "$temp_config" --get-regexp '^membership\.[0-9]+\.owner$' || true)
  while IFS= read -r row; do
    [[ -n "$row" ]] || continue
    key=${row%%[[:space:]]*}; id=${key#membership.}; id=${id%.owner}
    owner=$(config_one "$key") || exit 1; child=$(config_one "membership.$id.child") || exit 1
    [[ "$owner" == . ]] || module_path_valid "$owner" || fail 'invalid membership owner'
    module_path_valid "$child" && [[ "$child" != */modules/* ]] || fail 'membership child must be modules/<name>'
    action=$(config_one "membership.$id.action") || exit 1
    state=$(config_one "membership.$id.state") || exit 1
    timestamp=$(config_one "membership.$id.timestamp") || exit 1
    [[ "$action" == add || "$action" == remove ]] || fail 'invalid membership action'
    [[ "$state" == proposed || "$state" == verified || "$state" == applied || "$state" == rejected ]] || fail 'invalid membership state'
    [[ "$timestamp" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]] || fail 'membership timestamp must be UTC ISO 8601'
    if date -u -d "$timestamp" '+%Y-%m-%dT%H:%M:%SZ' >/dev/null 2>&1; then
      value=$(date -u -d "$timestamp" '+%Y-%m-%dT%H:%M:%SZ')
    elif date -u -j -f '%Y-%m-%dT%H:%M:%SZ' "$timestamp" '+%Y-%m-%dT%H:%M:%SZ' >/dev/null 2>&1; then
      value=$(date -u -j -f '%Y-%m-%dT%H:%M:%SZ' "$timestamp" '+%Y-%m-%dT%H:%M:%SZ')
    else fail 'invalid membership timestamp'; fi
    [[ "$value" == "$timestamp" ]] || fail 'invalid membership timestamp'
    if [[ "$action" == add ]]; then
      url=$(config_one "membership.$id.url") || exit 1
      default_branch=$(config_one "membership.$id.defaultbranch") || exit 1
      [[ "$default_branch" != . ]] && git check-ref-format --branch "$default_branch" >/dev/null 2>&1 || fail 'membership add requires a valid default branch'
    fi
  done <<< "$ids"
}

validate_gitmodules_structure() {
  local repo=$1 config="$1/.gitmodules" rows row key name count value seen=$'\n' branches
  [[ -f "$config" ]] || return 0
  git config -f "$config" --list >/dev/null 2>&1 || fail "invalid .gitmodules in $repo"
  rows=$(git config -f "$config" --get-regexp '^submodule\..*\.path$' 2>/dev/null || true)
  while IFS= read -r row; do
    [[ -n "$row" ]] || continue
    key=${row%%[[:space:]]*}; name=${key#submodule.}; name=${name%.path}
    count=$(git config -f "$config" --get-all "$key" 2>/dev/null | awk 'END {print NR}')
    [[ "$count" == 1 ]] || fail "duplicate submodule path declaration: $name"
    value=$(git config -f "$config" --get "$key") || fail "invalid submodule path: $name"
    [[ "$value" != *$'\t'* && "$value" != *$'\n'* && -n "$value" ]] || fail "invalid submodule path: $name"
    [[ "$seen" != *$'\n'"$value"$'\n'* ]] || fail "duplicate submodule path: $value"
    seen+="$value"$'\n'
  done <<< "$rows"
  branches=$(git config -f "$config" --get-regexp '^submodule\..*\.branch$' 2>/dev/null || true)
  while IFS= read -r row; do
    [[ -n "$row" ]] || continue
    key=${row%%[[:space:]]*}; name=${key#submodule.}; name=${name%.branch}
    git config -f "$config" --get "submodule.$name.path" >/dev/null 2>&1 || fail "submodule $name has a branch without a path"
  done <<< "$branches"
}

membership_status() {
  local root=$1 rows row key id owner child action state url configured head_link index_link exists superseded matches current later pair
  local ids=() owners=() children=() actions=() states=() i j
  rows=$(git config -f "$temp_config" --get-regexp '^membership\.[0-9]+\.owner$' || true)
  while IFS= read -r row; do
    [[ -n "$row" ]] || continue
    key=${row%%[[:space:]]*}; id=${key#membership.}; id=${id%.owner}
    ids+=("$id"); owners+=("$(config_one "$key")"); children+=("$(config_one "membership.$id.child")")
    actions+=("$(config_one "membership.$id.action")"); states+=("$(config_one "membership.$id.state")")
  done <<< "$rows"
  printf 'owner\tchild\taction\tstate\tconfigured\turl\thead gitlink\tindex gitlink\tworktree present\tmatches state\tsuperseded\n'
  for ((i=0; i<${#ids[@]}; i++)); do
    owner=${owners[$i]}; child=${children[$i]}; action=${actions[$i]}; state=${states[$i]}
    if [[ "$owner" == . ]]; then current=$root; else current="$root/$owner"; fi
    [[ -d "$current" && "$(parent_git_root "$current" 2>/dev/null)" == "$(resolve_dir "$current")" ]] || fail "membership owner is not an initialized repository: $owner"
    configured=no; url=-; head_link=-; index_link=-; exists=no; superseded=no; matches=unknown
    if [[ -f "$current/.gitmodules" ]]; then
      local path_rows path_row path_key path_value sub_name match_count=0
      validate_gitmodules_structure "$current"
      path_rows=$(git config -f "$current/.gitmodules" --get-regexp '^submodule\..*\.path$' 2>/dev/null || true)
      while IFS= read -r path_row; do
        [[ -n "$path_row" ]] || continue
        path_key=${path_row%%[[:space:]]*}; path_value=${path_row#"$path_key"}; path_value=${path_value#?}
        if [[ "$path_value" == "$child" ]]; then
          match_count=$((match_count+1)); sub_name=${path_key#submodule.}; sub_name=${sub_name%.path}
        fi
      done <<< "$path_rows"
      ((match_count <= 1)) || fail "duplicate membership configuration: $owner/$child"
      if ((match_count)); then
        configured=yes
        url=$(git config -f "$current/.gitmodules" --get "submodule.$sub_name.url" 2>/dev/null || printf '%s' '-')
        [[ "$url" != *$'\t'* && "$url" != *$'\n'* ]] || fail 'membership URL contains a tab or newline'
      fi
    fi
    head_link=$(git -C "$current" ls-tree HEAD -- "$child" 2>/dev/null | awk '$2 == "commit" {print $3}')
    index_link=$(git -C "$current" ls-files --stage -- "$child" 2>/dev/null | awk '$1 == "160000" && $3 == "0" {print $2}')
    [[ -n "$head_link" ]] || head_link=-; [[ -n "$index_link" ]] || index_link=-
    [[ ! -e "$current/$child" ]] || exists=yes
    for ((j=i+1; j<${#ids[@]}; j++)); do
      if [[ "${owners[$j]}" == "$owner" && "${children[$j]}" == "$child" ]]; then superseded=yes; break; fi
    done
    if [[ "$superseded" != yes && "$state" != rejected ]]; then
      matches=no
      if [[ "$state" == applied ]]; then
        if [[ "$action" == add && "$configured" == yes && "$index_link" != - ]] || [[ "$action" == remove && "$configured" == no && "$index_link" == - ]]; then matches=yes; fi
      else
        if [[ "$action" == add && "$configured" == no && "$index_link" == - && "$exists" == no ]] || [[ "$action" == remove && "$configured" == yes && "$index_link" != - ]]; then matches=yes; fi
      fi
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$owner" "$child" "$action" "$state" "$configured" "$url" "$head_link" "$index_link" "$exists" "$matches" "$superseded"
  done
}

remote_check() {
  local repo=$1 remote=$2 branch=$3 temp=$4 pid timer rc result
  if command -v timeout >/dev/null 2>&1; then
    GIT_TERMINAL_PROMPT=0 timeout 15 git -C "$repo" ls-remote --heads "$remote" "refs/heads/$branch" >"$temp/remote.out" 2>"$temp/remote.err"
    rc=$?
  elif command -v gtimeout >/dev/null 2>&1; then
    GIT_TERMINAL_PROMPT=0 gtimeout 15 git -C "$repo" ls-remote --heads "$remote" "refs/heads/$branch" >"$temp/remote.out" 2>"$temp/remote.err"
    rc=$?
  else
    GIT_TERMINAL_PROMPT=0 git -C "$repo" ls-remote --heads "$remote" "refs/heads/$branch" >"$temp/remote.out" 2>"$temp/remote.err" &
    pid=$!
    (sleep 15; kill "$pid" 2>/dev/null || true) </dev/null >/dev/null 2>&1 & timer=$!
    wait "$pid"; rc=$?
    kill "$timer" 2>/dev/null || true
    wait "$timer" 2>/dev/null || true
  fi
  if [[ $rc != 0 ]]; then
    result='remote lookup failed or timed out'
    printf 'unknown\t%s' "$result"
  elif [[ -s "$temp/remote.out" ]]; then printf 'yes\t-'
  else printf 'no\t-'; fi
}
branch_observations() {
  local repo=$1 rel=$2 label=$3 branch=$4 temp=$5 local_exists=no remotes remote ref counts behind ahead diverged check remote_refs
  git -C "$repo" show-ref --verify --quiet "refs/heads/$branch" && local_exists=yes
  printf 'branch\t%s\t%s\t%s\tlocal-exists\t%s\n' "$rel" "$label" "$branch" "$local_exists"
  remotes=$(git -C "$repo" remote) || fail "cannot list remotes for $rel"
  while IFS= read -r remote; do
    [[ -n "$remote" ]] || continue
    [[ "$remote" != *$'\t'* && "$remote" != *$'\n'* ]] || fail 'remote name contains a tab or newline'
    ref="$remote/$branch"
    if git -C "$repo" show-ref --verify --quiet "refs/remotes/$ref"; then
      printf 'remote-ref\t%s\t%s\t%s\n' "$rel" "$label" "$ref"
      if [[ "$local_exists" == yes ]]; then
        counts=$(git -C "$repo" rev-list --left-right --count "refs/remotes/$ref...refs/heads/$branch" 2>/dev/null || true)
        if [[ -n "$counts" ]]; then
          read -r behind ahead <<< "$counts"
          [[ "$behind" =~ ^[0-9]+$ && "$ahead" =~ ^[0-9]+$ ]] || fail "invalid branch comparison for $rel"
          diverged=no; ((ahead > 0 && behind > 0)) && diverged=yes
          printf 'comparison\t%s\t%s\t%s\tahead=%s\tbehind=%s\tdiverged=%s\n' "$rel" "$label" "$ref" "$ahead" "$behind" "$diverged"
        fi
      fi
    fi
    check=$(remote_check "$repo" "$remote" "$branch" "$temp") || return 1
    printf 'remote-check\t%s\t%s\t%s\t%s\n' "$rel" "$label" "$remote" "$check"
  done <<< "$remotes"
}
observe_workset() {
  local root=$1 temp=$2 rows row key id rel repo branch base head current upstream counts ahead behind diverged dirty owner child parent_pinned declared path_rows path_row path_key path_value name count
  rows=$(git config -f "$temp_config" --get-regexp '^participant\.[0-9]+\.path$') || fail 'missing participants'
  printf 'Workset observations (tab-separated; refreshed from Git)\n'
  while IFS= read -r row; do
    key=${row%%[[:space:]]*}; id=${key#participant.}; id=${id%.path}; rel=$(config_one "$key") || exit 1
    if [[ "$rel" == . ]]; then repo=$root; else repo="$root/$rel"; fi
    if [[ ! -d "$repo" || "$(parent_git_root "$repo" 2>/dev/null)" != "$(resolve_dir "$repo")" ]]; then
      printf 'participant\t%s\tinitialized=no\n' "$rel"; continue
    fi
    branch=$(config_one "participant.$id.branch") || exit 1
    base=$(config_one "participant.$id.basebranch") || exit 1
    head=$(git -C "$repo" rev-parse HEAD) || fail "cannot read HEAD for $rel"
    current=$(git -C "$repo" symbolic-ref --quiet --short HEAD 2>/dev/null || true); [[ -n "$current" ]] || current=-
    upstream=$(git -C "$repo" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true); [[ -n "$upstream" ]] || upstream=-
    dirty=$(git -C "$repo" status --porcelain) || fail "cannot read status for $rel"
    if [[ -n "$dirty" ]]; then dirty=yes; else dirty=no; fi
    printf 'participant\t%s\tinitialized=yes\tbranch=%s\tupstream=%s\thead=%s\tdirty=%s\n' "$rel" "$current" "$upstream" "$head" "$dirty"
    if [[ "$upstream" != - ]]; then
      counts=$(git -C "$repo" rev-list --left-right --count "$upstream...HEAD" 2>/dev/null || true)
      if [[ -n "$counts" ]]; then
        read -r behind ahead <<< "$counts"; [[ "$behind" =~ ^[0-9]+$ && "$ahead" =~ ^[0-9]+$ ]] || fail "invalid upstream comparison for $rel"
        diverged=no; ((ahead > 0 && behind > 0)) && diverged=yes
        printf 'upstream-comparison\t%s\tahead=%s\tbehind=%s\tdiverged=%s\n' "$rel" "$ahead" "$behind" "$diverged"
      fi
    fi
    if [[ "$rel" != . ]]; then
      owner=${rel%/modules/*}; child="modules/${rel##*/}"; [[ "$owner" != "$rel" ]] || owner=.
      if [[ "$owner" == . ]]; then owner=$root; else owner="$root/$owner"; fi
      parent_pinned=$(git -C "$owner" ls-tree HEAD -- "$child" 2>/dev/null | awk '$2 == "commit" {print $3}'); [[ -n "$parent_pinned" ]] || parent_pinned=-
      declared=-; count=0
      if [[ -f "$owner/.gitmodules" ]]; then
        validate_gitmodules_structure "$owner"
        path_rows=$(git config -f "$owner/.gitmodules" --get-regexp '^submodule\..*\.path$' 2>/dev/null || true)
        while IFS= read -r path_row; do
          [[ -n "$path_row" ]] || continue
          path_key=${path_row%%[[:space:]]*}; path_value=${path_row#"$path_key"}; path_value=${path_value#?}
          if [[ "$path_value" == "$child" ]]; then
            count=$((count+1)); name=${path_key#submodule.}; name=${name%.path}
            local branch_count
            branch_count=$(git config -f "$owner/.gitmodules" --get-all "submodule.$name.branch" 2>/dev/null | awk 'END {print NR}')
            ((branch_count <= 1)) || fail "duplicate default branch for $rel"
            declared=$(git config -f "$owner/.gitmodules" --get "submodule.$name.branch" 2>/dev/null || printf '%s' '-')
          fi
        done <<< "$path_rows"
        ((count <= 1)) || fail "duplicate child path for $rel"
      fi
      printf 'parent\t%s\tdeclared-base=%s\tpinned=%s\n' "$rel" "$declared" "$parent_pinned"
    fi
    branch_observations "$repo" "$rel" intended "$branch" "$temp" || return 1
    branch_observations "$repo" "$rel" base "$base" "$temp" || return 1
  done <<< "$rows"
}
refresh_workset() {
  local source=$1 root=$2 output_dir replacement blocks
  temp_dir=$(mktemp -d "${TMPDIR:-/tmp}/workset-observe.XXXXXXXX") || fail 'cannot create observation directory'
  observe_workset "$root" "$temp_dir" > "$temp_dir/report" || return 1
  blocks=$(awk '/^```observed[[:space:]]*$/ {n++} END {print n+0}' "$source")
  [[ "$blocks" == 0 || "$blocks" == 1 ]] || fail 'expected at most one observed block'
  output_dir=$(dirname "$source")
  temp_out=$(mktemp "$output_dir/.workset.XXXXXXXX") || fail 'cannot create replacement file'
  cp -p "$source" "$temp_out" || fail 'cannot preserve workset permissions'
  awk -v report="$temp_dir/report" '
    function emit_report(    rc, line) {
      while ((rc = (getline line < report)) > 0) print line
      if (rc < 0) exit 1
      close(report)
    }
    /^```observed[[:space:]]*$/ {
      if (inside) exit 1
      inside=1; replaced=1
      print "```observed"
      emit_report()
      next
    }
    inside && /^```[[:space:]]*$/ {inside=0; print "```"; next}
    !inside {print}
    END {
      if (inside) exit 1
      if (!replaced) {
        print ""; print "```observed"
        emit_report(); print "```"
      }
    }
  ' "$source" > "$temp_dir/rendered" || fail 'invalid observed block'
  cat "$temp_dir/rendered" > "$temp_out" || fail 'cannot write replacement file'
  mv -f "$temp_out" "$source" || fail 'cannot replace workset file'
  temp_out=
}

command_name=${1:-}; [[ -n "$command_name" ]] || fail 'command required'; shift
root= branch= workset_file= temp_config= temp_out= temp_dir=
while (($#)); do
  case "$1" in
    --root) [[ $# -ge 2 ]] || fail '--root requires a directory'; root=$2; shift 2 ;;
    --branch) [[ $# -ge 2 ]] || fail '--branch requires a name'; branch=$2; shift 2 ;;
    *) if [[ -z "$workset_file" && "$1" != -* ]]; then workset_file=$1; shift; else fail "unexpected argument: $1"; fi ;;
  esac
done
if [[ "$command_name" == validate || "$command_name" == membership-status || "$command_name" == refresh ]]; then
  [[ -n "$workset_file" ]] || fail 'workset file is required'
  read_workset "$workset_file"
  if [[ -z "$root" ]]; then root=$(config_one aggregate.worktree) || exit 1; fi
else
  [[ -z "$workset_file" ]] || fail 'unexpected workset file'
fi
[[ -n "$root" ]] || fail '--root is required' 
root=$(resolve_dir "$root") || fail 'root directory does not exist'
require_aggregate "$root"
case "$command_name" in
  path)
    [[ -n "$branch" && "$branch" != . ]] && git check-ref-format --branch "$branch" >/dev/null 2>&1 || fail "invalid aggregate branch name: '$branch'"
    filename=$(workset_filename "$branch") || exit 1
    printf '%s/.dev-notes/branches/%s\n' "$root" "$filename" ;;
  refresh)
    validate_workset_text "$workset_file" "$root"
    refresh_workset "$workset_file" "$root" || exit 1
    printf 'Refreshed observed state in %s\n' "$workset_file" ;;
  membership-status)
    validate_workset_text "$workset_file" "$root"
    report=$(membership_status "$root") || exit 1
    printf '%s\n' "$report" ;;
  validate)
    validate_workset_text "$workset_file" "$root"
    echo 'OK: workset is valid' ;;
  discover)
    errors=(); warnings=(); check_children "$root" aggregate
    if ((${#errors[@]})); then for err in "${errors[@]}"; do printf 'error: %s\n' "$err" >&2; done; exit 1; fi
    results=$(discover_children "$root" . aggregate) || exit 1
    printf 'path\trole\tinitialized\tdeclared branch\n.\taggregate\tyes\t-\n'
    [[ -z "$results" ]] || printf '%s\n' "$results" ;;
  *) fail "unsupported command: $command_name" ;;
esac
