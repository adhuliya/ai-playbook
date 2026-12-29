#!/usr/bin/env bash
# Sync ai-playbook assets into target repos (hard links) and optional machine syncmap.
#
# Modes:
#   - Playbook cwd: sync all (or --project) paths listed for this machine.
#   - Target cwd:   sync that repo only (--project required).
#   - --machine:    process machines/<id>/syncmap.txt only (any cwd). Optional
#                   third field = host file (e.g. ~/.zshrc) that gets a marked
#                   "ai-playbook" block sourcing dest; the rest of host is untouched.
#
# .agents/ .claude/ .codex/ .cursor/: playbook → target only; target-only files that the
# playbook once shipped (same inode, or blob in playbook history at that path)
# are pruned. .dev-notes/ + project guides: bidirectional. AGENTS.md (and
# CLAUDE.md if present) get a pointer line to .agents/dev-guide.md.
# Same inode: no-op. Different inode, same bytes: re-link. Content conflict:
# ask once per folder (domain or syncmap dir): .dev-notes/ (non-activities)
# [p]/[t]/[s]kip all/[f]ile-by-file; asset dirs and --machine [y]/[N]/[f].
# Project dev-guide.md and activities-only .dev-notes/: numbered list — pick
# indices to take from target; rest skipped; p=playbook for all. Any
# non-activity .dev-notes/ conflict ⇒ one top-level decision for the whole tree
# (no activities prompt). File-by-file only when the user chooses [f] on a
# folder prompt. --force ⇒ playbook for the whole folder.
# Target git-tracked paths: warn and skip when content/inode differs from
# playbook; already hard-linked playbook copies are silent.
set -euo pipefail

SEP=$'\x1f'

usage() {
  cat <<'EOF'
Usage:
  sync-playbook.sh [--project <name>] [--yes] [--force] [--ignore-submodules]
  sync-playbook.sh --project <name> [--yes] [--force] [--ignore-submodules]
  sync-playbook.sh --machine [--yes] [--force]            # syncmap only (any cwd)
  sync-playbook.sh --stats [--project <name>] [--machine] # read-only sync state

Modes (auto-detected by cwd, unless --machine):
  Playbook root  Sync project path(s) for this machine from machines/<id>/projects.txt.
                 No --project ⇒ every project path listed for this machine.
  Target root    Sync only this repo (--project required). May register project:pwd.
  --machine      Process machines/<id>/syncmap.txt only. Incompatible with --project.

Machine identity:
  hostname, optionally mapped via machines/aliases.txt (hostname machine-id).
  Unknown host: choose an existing machine (writes alias) or create a new scaffold.

Flags:
  --project <name>  Limit to one project key (required in target-cwd mode).
  --yes             Auto-confirm admin/registry prompts (add project, register path).
                    Missing machine project paths ⇒ skip. Does NOT resolve content conflicts.
                    Does NOT answer nested-submodule guide prompts (use --ignore-submodules).
  --ignore-submodules  Skip dev-guide.md under nested .git (no prompts).
  --force           On content conflict, playbook wins without prompting (re-link dest).
                    Otherwise: project dev-guide.md and (activities-only) .dev-notes/
                    conflicts list indices to take from target (rest skipped; p=playbook);
                    any non-activity .dev-notes/ conflict ⇒ one top-level [p]/[t]/[s]/[f]
                    for the whole .dev-notes/ tree (no separate activities prompt);
                    asset dirs and --machine playbook-only [y/N/f]. [f] opts into
                    per-file prompts. Suggested: playbook→target for assets;
                    target→playbook for .dev-notes/ and project guides.
  --stats           Read-only: change nothing, never prompt. Per project (or syncmap
                    with --machine): counts per dir, then one line per file with
                    playbook and target inodes (equal inode = hard-linked = in sync).
                    Tags: = in sync, > playbook→target (default direction for
                    everything except .dev-notes/ and project dev-guide.md),
                    < target→playbook, ? changed on both sides (sync prompts),
                    ~ same bytes but not linked (re-link), x stale copy (prune),
                    o target-only (left alone), ! git-tracked in target (untouched).
  -h, --help        Show this help.

Synced into each target:
  .agents/      rules, skills, dev-guide.md; one-way
  .claude/      subagents .md (Claude + Cursor); one-way
  .codex/       subagents .toml (Codex); one-way
  .cursor/      Cursor-only extras (e.g. hooks); one-way
                Each = playbook <dir>/ + optional overlay
                artifacts/live-notes/<project>/<dir>/ (overlay wins on clash).
  .dev-notes/   artifacts/live-notes/<project>/dev-notes/; bidirectional
  dev-guide.md  artifacts/live-notes/<project>/dev-notes/dev-guides/; bidirectional
  AGENTS.md     pointer line to .agents/dev-guide.md appended if missing
                (also CLAUDE.md when it exists and does not import @AGENTS.md)

Files:
  projects.txt                         Project key list
  machines/<id>/projects.txt           project:/abs/path lines (many paths per project OK)
  machines/<id>/project-modules.txt    project:/abs/submodule (nested repo = same project)
  machines/<id>/syncmap.txt            playbook-rel:/abs/dest[:/abs/host] (files or dirs)
                                       host (files only): system file (.zshrc, .vimrc,
                                       .tmux.conf, ...) that stays local; sync keeps a
                                       marked ai-playbook block in it that sources dest
                                       (appended once, rewritten in place if outdated).
                                       A host still hard-linked to a playbook file is
                                       replaced by a fresh file with only the block
                                       (prompt, or --force).
  machines/<id>/ignoresync.txt         machine ignores
  ignoresync.txt                       global ignores
  artifacts/live-notes/<p>/ignoresync.txt  per-project ignores
  machines/aliases.txt                 hostname machine-id

Ignores: playbook-root paths, basename/dir names (e.g. __pycache__/), and
simple globs (e.g. *.pyc); ! unignore; last match wins (global → machine →
project). Ignores do not apply to --machine syncmap.
EOF
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLAYBOOK_ROOT="$(cd -P "$SCRIPT_DIR/.." && pwd)"

PROJECT=""
YES=0
FORCE=0
IGNORE_SUBMODULES=0
MACHINE_MODE=0
STATS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project)
      [[ $# -ge 2 ]] || { echo "error: --project requires a name" >&2; exit 2; }
      PROJECT="$2"
      shift 2
      ;;
    --machine) MACHINE_MODE=1; shift ;;
    --yes) YES=1; shift ;;
    --ignore-submodules) IGNORE_SUBMODULES=1; shift ;;
    --force) FORCE=1; shift ;;
    --stats) STATS=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *)
      echo "error: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ "$MACHINE_MODE" -eq 1 && -n "$PROJECT" ]]; then
  echo "error: --machine is incompatible with --project" >&2
  exit 2
fi

PROJECTS_FILE="$PLAYBOOK_ROOT/projects.txt"
STRUCTURE="$PLAYBOOK_ROOT/artifacts/dev-notes-structure"
MACHINES_DIR="$PLAYBOOK_ROOT/machines"
ALIASES_FILE="$MACHINES_DIR/aliases.txt"
GLOBAL_IGNORE="$PLAYBOOK_ROOT/ignoresync.txt"

# Interactive prompts must not use stdin (often redirected from syncmap/join).
read_tty() {
  read -r "$@" </dev/tty
}

EXCLUDED=()
EXISTING=()
REPAIRED=()
NEW_TO_TARGET=()
NEW_TO_PLAYBOOK=()
TARGET_ONLY=()
PRUNED=()
POINTER_ADDED=()
SOURCE_BLOCKS=()
CONFLICTS=()
FAILURES=()
MANAGED=()
IGNORED=()
IGNORE_PATTERNS=()
EXCLUDE_LINES=()
GIT_TRACKED_FILE=""
# Cached conflict answers: "folder_label=policy" (p|t|s|ask). Bash 3.2-safe.
FOLDER_POLICIES=()

HOSTNAME_KEY="${SYNC_PLAYBOOK_HOSTNAME:-$(hostname)}"
MACHINE_ID=""
MACHINE_DIR=""

# --- helpers ---

file_id() { stat -f '%d:%i' "$1" 2>/dev/null; }

same_file() {
  [[ -f "$1" && -f "$2" ]] || return 1
  local a b
  a="$(file_id "$1")"
  b="$(file_id "$2")"
  [[ -n "$a" && "$a" == "$b" ]]
}

same_bytes() { [[ -f "$1" && -f "$2" ]] && cmp -s "$1" "$2"; }

rel_under() {
  local root="${1%/}" abs="$2"
  echo "${abs#"$root"/}"
}

collect_files() {
  local src_root="$1"
  [[ -d "$src_root" ]] || return 0
  find -P "$src_root" -type f -print0 |
    while IFS= read -r -d '' f; do
      printf '%s%s%s\n' "$(rel_under "$src_root" "$f")" "$SEP" "$f"
    done
}

devnotes_rel_ok() {
  local rel="$1"
  [[ "$rel" == dev-guides || "$rel" == dev-guides/* ]] && return 1
  return 0
}

collect_devnotes_files() {
  local src_root="$1"
  [[ -d "$src_root" ]] || return 0
  find -P "$src_root" -type f -print0 |
    while IFS= read -r -d '' f; do
      local rel
      rel="$(rel_under "$src_root" "$f")"
      devnotes_rel_ok "$rel" || continue
      printf '%s%s%s\n' "$rel" "$SEP" "$f"
    done
}

# Guides under synced asset dirs (.agents/dev-guide.md) belong to those domains.
project_guide_rel_ok() {
  case "$1" in
    .dev-notes/*|.agents/*|.claude/*|.codex/*|.cursor/*) return 1 ;;
  esac
  return 0
}

collect_live_guides_forward() {
  local src_root="$1"
  [[ -d "$src_root" ]] || return 0
  find -P "$src_root" -type f -name dev-guide.md -print0 |
    while IFS= read -r -d '' f; do
      local rel
      rel="$(rel_under "$src_root" "$f")"
      project_guide_rel_ok "$rel" || continue
      printf '%s%s%s\n' "$rel" "$SEP" "$f"
    done
}

scaffold_machine_dir() {
  local dir="$1"
  mkdir -p "$dir"
  [[ -f "$dir/projects.txt" ]] || : >"$dir/projects.txt"
  [[ -f "$dir/syncmap.txt" ]] || : >"$dir/syncmap.txt"
  [[ -f "$dir/ignoresync.txt" ]] || : >"$dir/ignoresync.txt"
  [[ -f "$dir/project-modules.txt" ]] || : >"$dir/project-modules.txt"
}

dir_has_git() {
  local d="${1%/}"
  [[ -e "$d/.git" ]]
}

# Closest strict ancestor of guide file below target_root that has .git (not target_root).
nested_git_root_for_guide() {
  local target_root="${1%/}" guide_abs="$2"
  local dir
  target_root="$(cd -P "$target_root" && pwd)"
  if [[ -f "$guide_abs" ]]; then
    dir="$(cd -P "$(dirname "$guide_abs")" && pwd)"
  else
    dir="$(cd -P "$(dirname "$guide_abs")" 2>/dev/null && pwd)" || return 1
  fi
  while [[ "$dir" != "$target_root" && "$dir" == "$target_root"/* ]]; do
    if dir_has_git "$dir"; then
      echo "$dir"
      return 0
    fi
    dir="$(dirname "$dir")"
  done
  return 1
}

# When the guide file is missing on disk, infer nested root from rel path under target_root.
nested_git_root_for_rel() {
  local target_root="$1" rel="$2"
  target_root="$(cd -P "$target_root" && pwd)"
  local dir_rel="${rel%/*}"
  [[ "$dir_rel" != "$rel" ]] || return 1
  local cur="$target_root" p
  while IFS= read -r -d '' p; do
    [[ -n "$p" ]] || continue
    cur="$cur/$p"
    if dir_has_git "$cur"; then
      echo "$(cd -P "$cur" && pwd)"
      return 0
    fi
  done < <(printf '%s\0' ${dir_rel//\//$'\0'})
  return 1
}

nested_git_root_for_target_guide() {
  local target_root="$1" rel="$2"
  local guide_abs="$target_root/$rel"
  if [[ -e "$guide_abs" ]]; then
    nested_git_root_for_guide "$target_root" "$(cd -P "$(dirname "$guide_abs")" && pwd)/$(basename "$rel")"
  else
    nested_git_root_for_rel "$target_root" "$rel"
  fi
}

lookup_project_for_abs_path() {
  local want="${1%/}"
  [[ -f "$MACHINE_DIR/projects.txt" ]] || return 1
  local line proj path
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" == \#* ]] && continue
    proj="${line%%:*}"
    path="${line#*:}"
    if [[ "$proj" == "$line" || -z "$proj" || -z "$path" ]]; then
      continue
    fi
    path="$(cd -P "$path" 2>/dev/null && pwd)" || continue
    if [[ "$path" == "$want" ]]; then
      echo "$proj"
      return 0
    fi
  done <"$MACHINE_DIR/projects.txt"
  return 1
}

lookup_project_module_owner() {
  local want="${1%/}"
  [[ -f "$MACHINE_DIR/project-modules.txt" ]] || return 1
  local line proj path
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" == \#* ]] && continue
    proj="${line%%:*}"
    path="${line#*:}"
    if [[ "$proj" == "$line" || -z "$proj" || -z "$path" ]]; then
      continue
    fi
    path="$(cd -P "$path" 2>/dev/null && pwd)" || continue
    if [[ "$path" == "$want" ]]; then
      echo "$proj"
      return 0
    fi
  done <"$MACHINE_DIR/project-modules.txt"
  return 1
}

append_project_module_line() {
  local proj="$1" path="$2"
  local line="${proj}:${path}"
  touch "$MACHINE_DIR/project-modules.txt"
  grep -qxF "$line" "$MACHINE_DIR/project-modules.txt" 2>/dev/null && return 0
  echo "$line" >>"$MACHINE_DIR/project-modules.txt"
  echo "note: registered $line in machines/${MACHINE_ID}/project-modules.txt"
}

append_machine_project_line() {
  local proj="$1" path="$2"
  local line="${proj}:${path}"
  touch "$MACHINE_DIR/projects.txt"
  grep -qxF "$line" "$MACHINE_DIR/projects.txt" 2>/dev/null && return 0
  echo "$line" >>"$MACHINE_DIR/projects.txt"
  echo "note: registered $line in machines/${MACHINE_ID}/projects.txt"
}

list_known_project_keys() {
  [[ -f "$PROJECTS_FILE" ]] || return 0
  awk 'NF && $0 !~ /^#/ { print }' "$PROJECTS_FILE" | LC_ALL=C sort -u
}

prompt_nested_guide_resolution() {
  local nested_abs="$1" guide_rel="$2"
  echo "Nested git repo (dev-guide.md at ${guide_rel}): $nested_abs" >&2
  if [[ "$IGNORE_SUBMODULES" -eq 1 || "$STATS" -eq 1 ]]; then
    return 1
  fi
  printf "Submodule guides: [s]kip / same project as '%s' [m] / separate project [p]? " "$PROJECT" >&2
  local ans
  read_tty ans
  case "$ans" in
    m|M)
      append_project_module_line "$PROJECT" "$nested_abs"
      echo "module"
      ;;
    p|P)
      local keys=() pick=""
      while IFS= read -r k; do
        [[ -n "$k" ]] && keys+=("$k")
      done < <(list_known_project_keys)
      if [[ ${#keys[@]} -gt 0 ]]; then
        echo "Known project keys:" >&2
        local i
        for i in "${!keys[@]}"; do
          echo "  $((i + 1))) ${keys[$i]}" >&2
        done
        echo "  n) new project key" >&2
        printf "Choose [1-%d/n]: " "${#keys[@]}" >&2
        read_tty ans
        local pick=""
        if [[ "$ans" == "n" || "$ans" == "N" ]]; then
          printf "New project key: " >&2
          read_tty pick
        elif [[ "$ans" =~ ^[0-9]+$ ]] && ((ans >= 1 && ans <= ${#keys[@]})); then
          pick="${keys[$((ans - 1))]}"
        else
          echo "note: invalid choice — skip nested guide" >&2
          return 1
        fi
        [[ -n "$pick" ]] || return 1
        ensure_project_known "$pick"
        append_machine_project_line "$pick" "$nested_abs"
        echo "project:$pick"
      else
        printf "New project key: " >&2
        read_tty pick
        [[ -n "$pick" ]] || return 1
        ensure_project_known "$pick"
        append_machine_project_line "$pick" "$nested_abs"
        echo "project:$pick"
      fi
      ;;
    *)
      echo "note: skip nested guide at $guide_rel" >&2
      return 1
      ;;
  esac
}

# Deduped nested guide syncs: project<SEP>abs_root (global for one sync_one_target run)
NESTED_GUIDE_SYNCS=()
NESTED_GUIDE_SYNC_SEEN=""

queue_nested_guide_sync() {
  local proj="$1" root="$2"
  root="$(cd -P "$root" && pwd)"
  local key="${proj}${SEP}${root}"
  [[ "$NESTED_GUIDE_SYNC_SEEN" == *"$SEP$key$SEP"* ]] && return 0
  NESTED_GUIDE_SYNC_SEEN+="${SEP}${key}${SEP}"
  NESTED_GUIDE_SYNCS+=("$key")
}

collect_project_guides_files_filtered() {
  local root="$1"
  [[ -d "$root" ]] || return 0
  root="$(cd -P "$root" && pwd)"
  local f rel nested nested_abs mod_owner reg_proj resolution pick_proj
  while IFS= read -r -d '' f; do
    rel="$(rel_under "$root" "$f")"
    project_guide_rel_ok "$rel" || continue
    nested="$(nested_git_root_for_guide "$root" "$f" 2>/dev/null)" || nested=""
    if [[ -z "$nested" ]]; then
      printf '%s%s%s\n' "$rel" "$SEP" "$f"
      continue
    fi
    nested_abs="$(cd -P "$nested" && pwd)"
    if [[ "$IGNORE_SUBMODULES" -eq 1 ]]; then
      echo "note: --ignore-submodules — skip $rel" >&2
      continue
    fi
    mod_owner="$(lookup_project_module_owner "$nested_abs" 2>/dev/null)" || mod_owner=""
    if [[ -n "$mod_owner" ]]; then
      if [[ "$mod_owner" == "$PROJECT" ]]; then
        printf '%s%s%s\n' "$rel" "$SEP" "$f"
      else
        queue_nested_guide_sync "$mod_owner" "$nested_abs"
      fi
      continue
    fi
    reg_proj="$(lookup_project_for_abs_path "$nested_abs" 2>/dev/null)" || reg_proj=""
    if [[ -n "$reg_proj" ]]; then
      queue_nested_guide_sync "$reg_proj" "$nested_abs"
      continue
    fi
    resolution="$(prompt_nested_guide_resolution "$nested_abs" "$rel" 2>/dev/null)" || continue
    case "$resolution" in
      module)
        printf '%s%s%s\n' "$rel" "$SEP" "$f"
        ;;
      project:*)
        pick_proj="${resolution#project:}"
        queue_nested_guide_sync "$pick_proj" "$nested_abs"
        ;;
    esac
  done < <(find -P "$root" -type f -name dev-guide.md -print0)
}

list_machine_ids() {
  [[ -d "$MACHINES_DIR" ]] || return 0
  find "$MACHINES_DIR" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | LC_ALL=C sort
}

resolve_machine() {
  [[ "$STATS" -eq 1 ]] || mkdir -p "$MACHINES_DIR"
  local alias_id=""
  if [[ -f "$ALIASES_FILE" ]]; then
    alias_id="$(awk -v h="$HOSTNAME_KEY" 'NF>=2 && $1==h { print $2; exit }' "$ALIASES_FILE")"
  fi
  if [[ -n "$alias_id" && -d "$MACHINES_DIR/$alias_id" ]]; then
    MACHINE_ID="$alias_id"
  elif [[ -d "$MACHINES_DIR/$HOSTNAME_KEY" ]]; then
    MACHINE_ID="$HOSTNAME_KEY"
  else
    if [[ "$STATS" -eq 1 ]]; then
      echo "error: hostname '$HOSTNAME_KEY' is not a known machine (run a normal sync first)" >&2
      exit 1
    fi
    local ids=()
    while IFS= read -r id; do
      [[ -n "$id" ]] && ids+=("$id")
    done < <(list_machine_ids)
    if [[ ${#ids[@]} -eq 0 ]]; then
      echo "note: new machine '$HOSTNAME_KEY' — creating empty scaffold"
      MACHINE_ID="$HOSTNAME_KEY"
      scaffold_machine_dir "$MACHINES_DIR/$MACHINE_ID"
    else
      echo "Hostname '$HOSTNAME_KEY' is not a known machine."
      echo "Existing machines:"
      local i
      for i in "${!ids[@]}"; do
        echo "  $((i + 1))) ${ids[$i]}"
      done
      echo "  n) new machine '$HOSTNAME_KEY'"
      if [[ "$YES" -eq 1 ]]; then
        echo "note: --yes ⇒ creating new machine '$HOSTNAME_KEY'"
        MACHINE_ID="$HOSTNAME_KEY"
        scaffold_machine_dir "$MACHINES_DIR/$MACHINE_ID"
      else
        printf "Choose [1-%d/n]: " "${#ids[@]}"
        local ans
        read_tty ans
        if [[ "$ans" == "n" || "$ans" == "N" ]]; then
          MACHINE_ID="$HOSTNAME_KEY"
          scaffold_machine_dir "$MACHINES_DIR/$MACHINE_ID"
        elif [[ "$ans" =~ ^[0-9]+$ ]] && ((ans >= 1 && ans <= ${#ids[@]})); then
          MACHINE_ID="${ids[$((ans - 1))]}"
          echo "$HOSTNAME_KEY $MACHINE_ID" >>"$ALIASES_FILE"
          echo "note: aliased '$HOSTNAME_KEY' -> '$MACHINE_ID'"
        else
          echo "error: invalid choice" >&2
          exit 1
        fi
      fi
    fi
  fi
  MACHINE_DIR="$MACHINES_DIR/$MACHINE_ID"
  [[ "$STATS" -eq 1 ]] || scaffold_machine_dir "$MACHINE_DIR"
}

# --- ignores ---
# Pattern subset (gitignore-like): exact playbook prefix (contains /), anywhere
# dir basename (name/), anywhere file basename or simple glob (*.pyc). ! unignore.

ignore_pattern_body() {
  local pat="$1"
  [[ "$pat" == !* ]] && pat="${pat#!}"
  printf '%s' "$pat"
}

is_concrete_ignore_path() {
  # Exact playbook path (has /); no glob metacharacters.
  local pat
  pat="$(ignore_pattern_body "$1")"
  pat="${pat%/}"
  [[ "$pat" == */* && "$pat" != *[\*\?\[]* ]]
}

is_anywhere_dir_pattern() {
  # e.g. __pycache__/  (trailing slash, no other slashes)
  local pat
  pat="$(ignore_pattern_body "$1")"
  [[ "$pat" == */ && "$pat" != */*/* && "$pat" != /* ]]
}

path_matches_ignore() {
  local path="$1" pat="$2"
  local bare="${pat%/}"
  local is_dir=0
  [[ "$pat" == */ ]] && is_dir=1

  if [[ "$bare" == */* ]]; then
    [[ "$path" == "$bare" || "$path" == "$bare"/* ]]
    return
  fi

  if [[ "$is_dir" -eq 1 ]]; then
    [[ "$path" == "$bare" || "$path" == "$bare"/* || "$path" == */"$bare" || "$path" == */"$bare"/* ]]
    return
  fi

  local base
  base="${path##*/}"
  case "$base" in
    $bare) return 0 ;;
  esac
  return 1
}

last_matching_ignore_pattern() {
  # Prints the last matching pattern body (no leading !) if path is ignored.
  local path="$1"
  local state=0 pat body="" last=""
  for pat in "${IGNORE_PATTERNS[@]+"${IGNORE_PATTERNS[@]}"}"; do
    body="$(ignore_pattern_body "$pat")"
    if path_matches_ignore "$path" "$body"; then
      if [[ "$pat" == !* ]]; then
        state=0
        last=""
      else
        state=1
        last="$body"
      fi
    fi
  done
  [[ "$state" -eq 1 && -n "$last" ]] || return 1
  printf '%s' "$last"
}

sync_ignored_display_path() {
  # Prefer anywhere-dir collapse when such a pattern contributes to the ignore.
  local prel="$1" trel="$2"
  local state=0 pat body dirpat="" name prefix
  for pat in "${IGNORE_PATTERNS[@]+"${IGNORE_PATTERNS[@]}"}"; do
    body="$(ignore_pattern_body "$pat")"
    if path_matches_ignore "$prel" "$body"; then
      if [[ "$pat" == !* ]]; then
        state=0
        dirpat=""
      else
        state=1
        if is_anywhere_dir_pattern "$body"; then
          dirpat="$body"
        fi
      fi
    fi
  done
  [[ "$state" -eq 1 ]] || {
    printf '%s' "$trel"
    return 0
  }
  if [[ -n "$dirpat" ]]; then
    name="${dirpat%/}"
    if [[ "$trel" == "$name" || "$trel" == "$name"/* ]]; then
      printf '%s/' "$name"
      return 0
    fi
    if [[ "$trel" == */"$name" ]]; then
      printf '%s/' "$trel"
      return 0
    fi
    if [[ "$trel" == */"$name"/* ]]; then
      prefix="${trel%%/"$name"/*}"
      printf '%s/%s/' "$prefix" "$name"
      return 0
    fi
  fi
  printf '%s' "$trel"
}

record_sync_ignored() {
  local prel="$1" trel="$2"
  local display
  display="$(sync_ignored_display_path "$prel" "$trel")"
  EXCLUDE_LINES+=("SYNC_IGNORED: $display")
}

record_tgit_tracked() {
  EXCLUDE_LINES+=("TGIT_TRACKED: $1")
}

load_ignore_file() {
  local file="$1"
  [[ -f "$file" ]] || return 0
  local line pat check
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" == \#* ]] && continue
    IGNORE_PATTERNS+=("$line")
    if is_concrete_ignore_path "$line"; then
      pat="$(ignore_pattern_body "$line")"
      pat="${pat%/}"
      check="$PLAYBOOK_ROOT/$pat"
      if [[ ! -e "$check" ]]; then
        echo "warning: ignoresync path not found in playbook: $pat (from $file)" >&2
      fi
    fi
  done <"$file"
}

load_ignores_for_project() {
  local project="$1"
  IGNORE_PATTERNS=()
  load_ignore_file "$GLOBAL_IGNORE"
  load_ignore_file "$MACHINE_DIR/ignoresync.txt"
  load_ignore_file "$PLAYBOOK_ROOT/artifacts/live-notes/$project/ignoresync.txt"
}

is_ignored() {
  local path="$1"
  last_matching_ignore_pattern "$path" >/dev/null
}

note_ignored() {
  local prel="$1" trel="$2"
  IGNORED+=("$prel")
  record_sync_ignored "$prel" "$trel"
}

filter_forward_ignored() {
  # $1 = target path prefix (e.g. .cursor/ or .dev-notes/ or "")
  # stdin/stdout: rel<SEP>abs ; drop lines whose playbook-rel abs is ignored
  local target_prefix="$1"
  local rel abs prel
  while IFS="$SEP" read -r rel abs; do
    [[ -n "$rel" ]] || continue
    prel="$(rel_under "$PLAYBOOK_ROOT" "$abs")"
    if is_ignored "$prel"; then
      note_ignored "$prel" "${target_prefix}${rel}"
      continue
    fi
    printf '%s%s%s\n' "$rel" "$SEP" "$abs"
  done
}

# --- link / repair ---

hardlink_to() {
  # ln src dest (dest must not exist)
  local src="$1" dest="$2" err
  mkdir -p "$(dirname "$dest")"
  err="$(mktemp)"
  if ln "$src" "$dest" 2>"$err"; then
    rm -f "$err"
    return 0
  fi
  echo "$(tr '\n' ' ' <"$err")"
  rm -f "$err"
  return 1
}

relink_over() {
  # Create the replacement before removing the old path, so a failed link
  # cannot destroy the version the user is trying to resolve.
  local keep="$1" replace="$2" rel_full="$3" err tmp
  tmp="$(mktemp "${replace}.sync-playbook.XXXXXXXX")" || {
    FAILURES+=("$rel_full (could not create temporary file)")
    return 1
  }
  rm -f "$tmp"
  if ! err="$(hardlink_to "$keep" "$tmp")"; then
    FAILURES+=("$rel_full ($err)")
    rm -f "$tmp"
    return 1
  fi
  if ! mv -f "$tmp" "$replace"; then
    FAILURES+=("$rel_full (could not replace destination)")
    rm -f "$tmp"
    return 1
  fi
  return 0
}

folder_policy_get() {
  local key="$1" pair
  for pair in "${FOLDER_POLICIES[@]+"${FOLDER_POLICIES[@]}"}"; do
    if [[ "${pair%%=*}" == "$key" ]]; then
      printf '%s' "${pair#*=}"
      return 0
    fi
  done
  return 1
}

folder_policy_set() {
  FOLDER_POLICIES+=("$1=$2")
}

folder_label_for_prefix() {
  local p="$1"
  if [[ -z "$p" ]]; then
    printf '%s' "dev-guide.md"
  else
    printf '%s' "$p"
  fi
}

# Prompt once per folder; caches p|t|s|ask. --force / SYNC_PLAYBOOK_CONFLICT skip the ask.
ensure_folder_conflict_policy() {
  local label="$1" allow_pull="$2" count="$3"
  local ans suggested
  folder_policy_get "$label" >/dev/null && return 0
  if [[ "$FORCE" -eq 1 ]]; then
    folder_policy_set "$label" "p"
    return 0
  fi
  if [[ "$allow_pull" -eq 1 && -n "${SYNC_PLAYBOOK_CONFLICT:-}" ]]; then
    folder_policy_set "$label" "$SYNC_PLAYBOOK_CONFLICT"
    return 0
  fi
  if [[ "$STATS" -eq 1 ]]; then
    folder_policy_set "$label" "s"
    return 0
  fi
  if [[ "$allow_pull" -eq 1 ]]; then
    suggested="target wins"
    printf "Conflicts under %s (%d file(s); suggested: %s). [p]laybook / [t]arget / [s]kip all / [f]ile-by-file? " \
      "$label" "$count" "$suggested" >&2
    read_tty ans
    case "$ans" in
      p|P|playbook) ans=p ;;
      t|T|target) ans=t ;;
      f|F) ans=ask ;;
      *) ans=s ;;
    esac
  else
    suggested="playbook → target"
    printf "Conflicts under %s (%d file(s); suggested: %s). Apply for all? [y/N/f]ile-by-file " \
      "$label" "$count" "$suggested" >&2
    read_tty ans
    case "$ans" in
      y|Y|yes|YES) ans=p ;;
      f|F) ans=ask ;;
      *) ans=s ;;
    esac
  fi
  folder_policy_set "$label" "$ans"
}

# Parse "1 3,4" / "all" / empty → selected 1-based indices (stdout, one per line).
# max is inclusive upper bound. Invalid tokens ignored.
parse_pull_indices() {
  local max="$1" raw="$2" tok n
  raw="${raw//,/ }"
  case "$raw" in
    [aA]|[aA][lL][lL])
      n=1
      while [[ "$n" -le "$max" ]]; do
        printf '%s\n' "$n"
        n=$((n + 1))
      done
      return 0
      ;;
  esac
  for tok in $raw; do
    [[ "$tok" =~ ^[0-9]+$ ]] || continue
    n="$tok"
    [[ "$n" -ge 1 && "$n" -le "$max" ]] || continue
    printf '%s\n' "$n"
  done
}

# Set every policy key in "$@" to the same ans (p|t|s).
folder_policy_set_all() {
  local ans="$1" key
  shift
  for key in "$@"; do
    folder_policy_set "$key" "$ans"
  done
}

# Index prompt: numbered items → take listed from target; leave the rest unresolved.
# $1 = human label for the prompt; remaining = policy keys (and display names via keys).
# Display name is the part after the last ":" if present, else the key itself.
ensure_indexed_pull_policies() {
  local kind_label="$1"
  shift
  local keys=("$@")
  local n="${#keys[@]}"
  [[ "$n" -gt 0 ]] || return 0
  folder_policy_get "${keys[0]}" >/dev/null && return 0

  local ans i key display idx
  if [[ "$FORCE" -eq 1 ]]; then
    folder_policy_set_all "p" "${keys[@]}"
    return 0
  fi
  if [[ -n "${SYNC_PLAYBOOK_CONFLICT:-}" ]]; then
    folder_policy_set_all "$SYNC_PLAYBOOK_CONFLICT" "${keys[@]}"
    return 0
  fi
  if [[ "$STATS" -eq 1 ]]; then
    folder_policy_set_all "s" "${keys[@]}"
    return 0
  fi

  printf "Conflicts among %s (%d). Enter indices to take from target (rest remain unresolved); p=playbook for all.\n" \
    "$kind_label" "$n" >&2
  i=0
  while [[ "$i" -lt "$n" ]]; do
    key="${keys[$i]}"
    display="${key##*:}"
    printf "  %d) %s\n" "$((i + 1))" "$display" >&2
    i=$((i + 1))
  done
  printf "Indices (comma/space, all=all, p=playbook, empty=skip): " >&2
  read_tty ans

  case "$ans" in
    [pP]|[pP][lL][aA][yY][bB][oO][oO][kK])
      folder_policy_set_all "p" "${keys[@]}"
      return 0
      ;;
    [sS]|[sS][kK][iI][pP])
      folder_policy_set_all "s" "${keys[@]}"
      return 0
      ;;
  esac

  # Mark selected indices (one write per key so get() stays unique).
  local flags=()
  i=0
  while [[ "$i" -lt "$n" ]]; do
    flags+=("s")
    i=$((i + 1))
  done
  while IFS= read -r idx; do
    [[ -n "$idx" ]] || continue
    flags[$((idx - 1))]="t"
  done < <(parse_pull_indices "$n" "$ans")
  i=0
  while [[ "$i" -lt "$n" ]]; do
    folder_policy_set "${keys[$i]}" "${flags[$i]}"
    i=$((i + 1))
  done
}

# Project guides: one numbered list of conflicting rel paths (both sides present).
ensure_guide_conflict_policies() {
  local rels=("$@")
  local keys=() rel
  for rel in "${rels[@]+"${rels[@]}"}"; do
    keys+=("dev-guide.md:$rel")
  done
  ensure_indexed_pull_policies "project dev-guide.md" "${keys[@]+"${keys[@]}"}"
}

# Activity name from .dev-notes rel (activities/<name>/...); empty if not under an activity folder.
activity_name_from_rel() {
  local rel="$1" rest name
  case "$rel" in
    activities/*/*)
      rest="${rel#activities/}"
      name="${rest%%/*}"
      [[ -n "$name" ]] && printf '%s' "$name"
      ;;
  esac
}

# .dev-notes/: if any non-activity conflict exists, one top-level folder decision
# covers the whole tree (including activities) — never also prompt activities.
# Activities index prompt only when every conflict is under activities/<name>/.
ensure_devnotes_conflict_policies() {
  local rels=("$@")
  local act_names=() other_count=0 total_count=0
  local rel act seen name
  for rel in "${rels[@]+"${rels[@]}"}"; do
    total_count=$((total_count + 1))
    act="$(activity_name_from_rel "$rel" || true)"
    if [[ -n "$act" ]]; then
      seen=0
      for name in "${act_names[@]+"${act_names[@]}"}"; do
        [[ "$name" == "$act" ]] && { seen=1; break; }
      done
      [[ "$seen" -eq 0 ]] && act_names+=("$act")
    else
      other_count=$((other_count + 1))
    fi
  done

  # Top-level .dev-notes/ already decided (e.g. prior call / FORCE path) → stop.
  if folder_policy_get ".dev-notes/" >/dev/null; then
    return 0
  fi

  if [[ "$other_count" -gt 0 ]]; then
    ensure_folder_conflict_policy ".dev-notes/" 1 "$total_count"
    return 0
  fi

  if [[ ${#act_names[@]} -gt 0 ]]; then
    local keys=() sorted_names
    # Stable numbering by activity name; policy key uses ":" so the prompt shows the name.
    sorted_names="$(printf '%s\n' "${act_names[@]}" | LC_ALL=C sort)"
    while IFS= read -r name; do
      [[ -n "$name" ]] && keys+=(".dev-notes/activities:$name")
    done <<<"$sorted_names"
    ensure_indexed_pull_policies ".dev-notes/activities/" "${keys[@]}"
  fi
}

# Policy lookup key for a domain rel (guides / activity / folder label).
conflict_policy_key() {
  local folder_label="$1" rel="$2" act
  if [[ "$folder_label" == "dev-guide.md" ]]; then
    printf '%s' "dev-guide.md:$rel"
    return 0
  fi
  if [[ "$folder_label" == ".dev-notes/" ]]; then
    # Top-level decision wins over per-activity keys.
    if folder_policy_get ".dev-notes/" >/dev/null; then
      printf '%s' ".dev-notes/"
      return 0
    fi
    act="$(activity_name_from_rel "$rel" || true)"
    if [[ -n "$act" ]]; then
      printf '%s' ".dev-notes/activities:$act"
      return 0
    fi
  fi
  printf '%s' "$folder_label"
}

prompt_file_conflict_answer() {
  local rel_full="$1" allow_pull="$2"
  local ans
  if [[ "$allow_pull" -eq 1 ]]; then
    printf "Conflict %s: different content (inode differs). [p]laybook wins / [t]arget wins / [N] skip? " \
      "$rel_full" >&2
    read_tty ans
    case "$ans" in
      p|P|playbook) printf 'p' ;;
      t|T|target) printf 't' ;;
      *) printf 's' ;;
    esac
  else
    printf "Conflict %s: different content (inode differs). Replace dest with playbook hard link? [y/N] " \
      "$rel_full" >&2
    read_tty ans
    case "$ans" in
      y|Y|yes|YES|p|P|playbook) printf 'p' ;;
      *) printf 's' ;;
    esac
  fi
}

# folder (optional 5th): domain/syncmap label; uses cached folder policy when set.
resolve_both_sides() {
  local src="$1" dest="$2" rel_full="$3" allow_pull="${4:-0}" folder="${5:-}"
  if same_file "$dest" "$src"; then
    EXISTING+=("$rel_full")
    MANAGED+=("$rel_full")
    return 0
  fi
  if same_bytes "$src" "$dest"; then
    if relink_over "$src" "$dest" "$rel_full"; then
      REPAIRED+=("$rel_full")
      MANAGED+=("$rel_full")
    fi
    return 0
  fi
  # content conflict
  local ans=s policy=""
  if [[ "$FORCE" -eq 1 ]]; then
    ans=p
  elif [[ "$allow_pull" -eq 1 && -n "${SYNC_PLAYBOOK_CONFLICT:-}" ]]; then
    ans="$SYNC_PLAYBOOK_CONFLICT"
  elif [[ -n "$folder" ]] && policy="$(folder_policy_get "$folder")"; then
    if [[ "$policy" == "ask" ]]; then
      ans="$(prompt_file_conflict_answer "$rel_full" "$allow_pull")"
    else
      ans="$policy"
    fi
  elif [[ -n "$folder" ]]; then
    # No cached policy (single-file syncmap path): treat the path as its own folder.
    ensure_folder_conflict_policy "$folder" "$allow_pull" 1
    policy="$(folder_policy_get "$folder")"
    if [[ "$policy" == "ask" ]]; then
      ans="$(prompt_file_conflict_answer "$rel_full" "$allow_pull")"
    else
      ans="$policy"
    fi
  else
    ans="$(prompt_file_conflict_answer "$rel_full" "$allow_pull")"
  fi
  case "$ans" in
    p|P|playbook|y|Y|yes|YES)
      if relink_over "$src" "$dest" "$rel_full"; then
        REPAIRED+=("$rel_full")
        MANAGED+=("$rel_full")
      fi
      ;;
    t|T|target)
      if [[ "$allow_pull" -ne 1 ]]; then
        CONFLICTS+=("$rel_full")
      elif relink_over "$dest" "$src" "$rel_full"; then
        REPAIRED+=("$rel_full")
        MANAGED+=("$rel_full")
      fi
      ;;
    *)
      CONFLICTS+=("$rel_full")
      ;;
  esac
}

playbook_src_for_managed_rel() {
  local rel="$1" dest_root="$2" playbook_prefix_for_ignore="${3:-}"
  if [[ -n "$playbook_prefix_for_ignore" ]]; then
    [[ -f "$LIVE_GUIDES/$rel" ]] && printf '%s' "$LIVE_GUIDES/$rel"
    return 0
  fi
  local dom="${dest_root##*/}"
  if [[ "$dest_root" == "$TARGET_ROOT/$dom" ]] && is_oneway_domain "$dom"; then
    if [[ -f "$PLAYBOOK_ROOT/$(overlay_rel "$dom")/$rel" ]]; then
      printf '%s' "$PLAYBOOK_ROOT/$(overlay_rel "$dom")/$rel"
      return 0
    fi
    if [[ -f "$PLAYBOOK_ROOT/${dom}/$rel" ]]; then
      printf '%s' "$PLAYBOOK_ROOT/${dom}/$rel"
      return 0
    fi
  elif [[ "$dest_root" == "$DEVNOTES_DEST" ]]; then
    [[ -f "$LIVE_NOTES/$rel" ]] && printf '%s' "$LIVE_NOTES/$rel"
  fi
}

# --- one-way asset domains + prune ---

# Target dir name = playbook shared dir; overlay = artifacts/live-notes/<project>/<dom>.
ONEWAY_DOMAINS=(.agents .claude .codex .cursor)

overlay_rel() { printf 'artifacts/live-notes/%s/%s' "$PROJECT" "$1"; }

is_oneway_domain() {
  local d
  for d in "${ONEWAY_DOMAINS[@]}"; do
    [[ "$d" == "$1" ]] && return 0
  done
  return 1
}

PLAYBOOK_ASSET_INODES=""
trap '[[ -z "$PLAYBOOK_ASSET_INODES" ]] || rm -f "$PLAYBOOK_ASSET_INODES"' EXIT

ensure_playbook_asset_inodes() {
  [[ -z "$PLAYBOOK_ASSET_INODES" ]] || return 0
  PLAYBOOK_ASSET_INODES="$(mktemp)"
  local dom d dirs=()
  for dom in "${ONEWAY_DOMAINS[@]}"; do
    for d in "$PLAYBOOK_ROOT/$dom" "$PLAYBOOK_ROOT"/artifacts/live-notes/*/"$dom"; do
      [[ -d "$d" ]] && dirs+=("$d")
    done
  done
  if [[ ${#dirs[@]} -gt 0 ]]; then
    find -P "${dirs[@]}" -type f -exec stat -f '%d:%i' {} + | LC_ALL=C sort -u >"$PLAYBOOK_ASSET_INODES"
  fi
}

# Target-only file in a one-way domain (dom = .agents|.cursor) that the playbook
# shipped: hard link to a current playbook asset, or its blob appears in playbook
# git history at <dom>/<rel> or <project><dom>/<rel>. User-authored files never match.
is_stale_playbook_copy() {
  local f="$1" dom="$2" rel="$3" id blob p
  ensure_playbook_asset_inodes
  id="$(file_id "$f")"
  [[ -n "$id" ]] && grep -qxF "$id" "$PLAYBOOK_ASSET_INODES" && return 0
  blob="$(git hash-object "$f" 2>/dev/null)" || return 1
  # ${PROJECT}${dom}: pre-live-notes overlay location, kept for history matches.
  for p in "$dom/$rel" "$(overlay_rel "$dom")/$rel" "${PROJECT}${dom}/$rel"; do
    git -C "$PLAYBOOK_ROOT" log --all --format= --raw --no-abbrev -- "$p" 2>/dev/null |
      awk '{ print $3; print $4 }' | grep -qxF "$blob" && return 0
  done
  return 1
}

prune_target_file() {
  local f="$1" dest_root="$2" rel_full="$3" dir
  rm -f "$f" || { FAILURES+=("$rel_full (prune failed)"); return 1; }
  PRUNED+=("$rel_full")
  dir="$(dirname "$f")"
  while [[ "$dir" != "$dest_root" && "$dir" == "$dest_root"/* ]] && rmdir "$dir" 2>/dev/null; do
    dir="$(dirname "$dir")"
  done
}

# --- pointer (AGENTS.md / CLAUDE.md) ---

AGENTS_POINTER='Read and follow `.agents/dev-guide.md` (always-on rules and skills), only if it exists, before starting any task.'
AGENTS_POINTER_OLD='Read and follow `.agents/dev-guide.md` (always-on rules and skills) before starting any task.'

ensure_pointer_in() {
  local f="$1" label="$2"
  if grep -qxF "$AGENTS_POINTER_OLD" "$f" 2>/dev/null; then
    if [[ "$STATS" -eq 1 ]]; then
      stats_add ">" "" "$f" "$label" "pointer line outdated; sync rewrites it"
      return 0
    fi
    local tmp="$f.sync-playbook.tmp"
    awk -v old="$AGENTS_POINTER_OLD" -v new="$AGENTS_POINTER" '$0 == old { print new; next } { print }' "$f" >"$tmp" && cat "$tmp" >"$f"
    rm -f "$tmp"
    POINTER_ADDED+=("$label (updated)")
    return 0
  fi
  grep -qF '.agents/dev-guide.md' "$f" 2>/dev/null && return 0
  if [[ "$STATS" -eq 1 ]]; then
    stats_add ">" "" "$f" "$label" "pointer line missing; sync appends it"
    return 0
  fi
  if git -C "$TARGET_ROOT" ls-files --error-unmatch "$label" >/dev/null 2>&1; then
    label="$label (git-tracked; commit or revert in target)"
  fi
  if [[ -s "$f" ]]; then
    [[ -n "$(tail -c1 "$f")" ]] && printf '\n' >>"$f"
    printf '\n' >>"$f"
  fi
  printf '%s\n' "$AGENTS_POINTER" >>"$f"
  POINTER_ADDED+=("$label")
}

ensure_agents_pointer() {
  if [[ "$STATS" -eq 1 ]]; then
    [[ -f "$PLAYBOOK_ROOT/.agents/dev-guide.md" ]] || return 0
  else
    [[ -f "$TARGET_ROOT/.agents/dev-guide.md" ]] || return 0
  fi
  ensure_pointer_in "$TARGET_ROOT/AGENTS.md" "AGENTS.md"
  local claude="$TARGET_ROOT/CLAUDE.md"
  if [[ -f "$claude" ]] && ! grep -qF '@AGENTS.md' "$claude"; then
    ensure_pointer_in "$claude" "CLAUDE.md"
  fi
}

# --- stats (read-only) ---

STATS_LINES=() # rel<SEP>tag<SEP>playbook-inode<SEP>target-inode<SEP>note<SEP>group
STATS_GROUPS=".agents/ .claude/ .codex/ .cursor/ .dev-notes/ dev-guide.md pointer syncmap"

inode_of() {
  if [[ -n "$1" && -e "$1" ]]; then stat -f '%i' "$1"; else printf '%s' '-'; fi
}

# tag playbook-file target-file rel note
stats_add() {
  local g
  case "$4" in
    .agents/*) g=".agents/" ;;
    .claude/*) g=".claude/" ;;
    .codex/*) g=".codex/" ;;
    .cursor/*) g=".cursor/" ;;
    .dev-notes/*) g=".dev-notes/" ;;
    AGENTS.md|CLAUDE.md) g="pointer" ;;
    *"=>"*) g="syncmap" ;;
    *) g="dev-guide.md" ;;
  esac
  STATS_LINES+=("$4${SEP}$1${SEP}$(inode_of "$2")${SEP}$(inode_of "$3")${SEP}${5:-}${SEP}$g")
}

# Mirrors process_domain decisions without touching anything.
stats_classify() {
  local rel="$1" src="$2" tgt="$3" dest="$4" rel_full="$5" dest_root="$6"
  local allow_pull="$7" pfx="$8" psrc dom
  if is_git_tracked "$rel_full"; then
    psrc="$src"
    [[ -n "$psrc" ]] || psrc="$(playbook_src_for_managed_rel "$rel" "$dest_root" "$pfx")"
    if [[ -n "$psrc" && -f "$dest" ]] && same_file "$dest" "$psrc"; then
      stats_add "=" "$psrc" "$dest" "$rel_full"
    else
      stats_add "!" "$psrc" "$dest" "$rel_full" "git-tracked in target; left untouched"
    fi
    return 0
  fi
  if [[ -n "$src" ]] && is_ignored "$(rel_under "$PLAYBOOK_ROOT" "$src")"; then
    return 0
  fi
  if [[ -n "$src" && -n "$tgt" ]]; then
    if same_file "$src" "$dest"; then
      stats_add "=" "$src" "$dest" "$rel_full"
    elif same_bytes "$src" "$dest"; then
      stats_add "~" "$src" "$dest" "$rel_full" "same content, not linked; sync re-links"
    elif [[ "$allow_pull" -eq 1 ]]; then
      stats_add "?" "$src" "$dest" "$rel_full" "changed on both sides; sync prompts"
    else
      stats_add ">" "$src" "$dest" "$rel_full" "changed; playbook → target"
    fi
  elif [[ -n "$src" ]]; then
    stats_add ">" "$src" "" "$rel_full" "new; playbook → target"
  elif [[ "$allow_pull" -ne 1 ]]; then
    dom="${dest_root##*/}"
    if ! is_ignored "$(overlay_rel "$dom")/$rel" && ! is_ignored "${dom}/$rel" &&
      is_stale_playbook_copy "$tgt" "$dom" "$rel"; then
      stats_add "x" "" "$tgt" "$rel_full" "stale playbook copy; sync prunes"
    else
      stats_add "o" "" "$tgt" "$rel_full" "target-only; left in place"
    fi
  else
    [[ -n "$pfx" ]] && is_ignored "${pfx}${rel}" && return 0
    stats_add "<" "" "$tgt" "$rel_full" "new; target → playbook"
  fi
}

STATS_LEGEND_SHOWN=0

print_stats_legend() {
  [[ "$STATS_LEGEND_SHOWN" -eq 0 ]] || return 0
  STATS_LEGEND_SHOWN=1
  cat <<'EOF'
Legend (playbook/target columns = inode; equal inode = hard-linked):
  =  in sync
  >  playbook → target: new or changed in playbook (default direction except .dev-notes/, dev-guide.md)
  <  target → playbook: exists only in target (.dev-notes/ or dev-guide.md); sync links it into the playbook
  ?  changed on both sides (.dev-notes/ or dev-guide.md); sync prompts once per folder
  ~  same content, not hard-linked; sync re-links
  x  stale copy the playbook no longer ships; sync deletes it
  o  target-only, not from the playbook; left alone
  !  git-tracked in target and differs; left untouched
EOF
}

print_stats() {
  local label="$1" rel tag pino tino note g pending=0 flagged=0
  print_stats_legend
  echo
  echo "=== stats: $label ==="
  printf '  %-13s %8s %8s %8s %8s %8s %8s %8s %8s\n' \
    "" "in-sync" ">target" "<playbk" "relink" "decide" "prune" "tgt-only" "tracked"
  if [[ ${#STATS_LINES[@]} -gt 0 ]]; then
    printf '%s\n' "${STATS_LINES[@]}" | awk -F "$SEP" -v groups="$STATS_GROUPS" '
      { c[$6, $2]++; seen[$6] = 1 }
      END {
        n = split(groups, gs, " "); nt = split("= > < ~ ? x o !", ts, " ")
        for (i = 1; i <= n; i++) {
          g = gs[i]; if (!(g in seen)) continue
          printf "  %-13s", g
          for (j = 1; j <= nt; j++) printf " %8d", c[g, ts[j]]
          printf "\n"
        }
      }'
  fi
  echo
  printf '  %-3s %-10s %-10s %s\n' "tag" "playbook" "target" "path"
  if [[ ${#STATS_LINES[@]} -gt 0 ]]; then
    while IFS="$SEP" read -r rel tag pino tino note g; do
      printf '  %-3s %-10s %-10s %s%s\n' "$tag" "$pino" "$tino" "$rel" "${note:+  ($note)}"
      case "$tag" in
        ">"|"<"|"~"|"?"|"x") pending=$((pending + 1)) ;;
        "!") flagged=$((flagged + 1)) ;;
      esac
    done < <(printf '%s\n' "${STATS_LINES[@]}" | LC_ALL=C sort -t "$SEP" -k1,1)
  fi
  echo
  if [[ "$pending" -eq 0 ]]; then
    echo "status: in sync (ignored=${#IGNORED[@]} git-tracked-untouched=$flagged)"
  else
    echo "status: $pending pending (ignored=${#IGNORED[@]} git-tracked-untouched=$flagged) — run without --stats to apply"
  fi
}

# allow_pull: 1 = bidirectional, 0 = one-way (.agents, .cursor)
# playbook_path_for_rel: function name or empty — for ignore checks on pull dest
process_domain() {
  local forward_file="$1" target_file="$2" dest_root="$3" pull_root="$4"
  local report_prefix="$5" allow_pull="$6"
  local playbook_prefix_for_ignore="${7:-}" # e.g. artifacts/live-notes/p/dev-notes/

  local sf tf
  sf="$(mktemp)"
  tf="$(mktemp)"
  LC_ALL=C sort -t "$SEP" -k1,1 "$forward_file" >"$sf"
  LC_ALL=C sort -t "$SEP" -k1,1 "$target_file" >"$tf"

  local folder_label
  folder_label="$(folder_label_for_prefix "$report_prefix")"

  local rel src tgt rel_full dest err pull_dest prel psrc policy_key
  local conflict_count=0
  local conflict_rels=()

  # Count content conflicts once so the folder prompt can show N and cache a policy.
  if [[ "$STATS" -ne 1 ]]; then
    while IFS="$SEP" read -r rel src tgt; do
      [[ -n "$rel" ]] || continue
      rel_full="${report_prefix}${rel}"
      dest="$dest_root/$rel"
      [[ -n "$src" && -n "$tgt" ]] || continue
      is_git_tracked "$rel_full" && continue
      prel="$(rel_under "$PLAYBOOK_ROOT" "$src")"
      is_ignored "$prel" && continue
      same_file "$src" "$dest" && continue
      same_bytes "$src" "$dest" && continue
      conflict_count=$((conflict_count + 1))
      conflict_rels+=("$rel")
    done < <(join -t "$SEP" -a1 -a2 -e '' -o 0,1.2,2.2 "$sf" "$tf")
    if [[ "$conflict_count" -gt 0 ]]; then
      if [[ "$folder_label" == "dev-guide.md" && "$allow_pull" -eq 1 ]]; then
        ensure_guide_conflict_policies "${conflict_rels[@]}"
      elif [[ "$folder_label" == ".dev-notes/" && "$allow_pull" -eq 1 ]]; then
        ensure_devnotes_conflict_policies "${conflict_rels[@]}"
      else
        ensure_folder_conflict_policy "$folder_label" "$allow_pull" "$conflict_count"
      fi
    fi
  fi

  while IFS="$SEP" read -r rel src tgt; do
    [[ -n "$rel" ]] || continue
    rel_full="${report_prefix}${rel}"
    dest="$dest_root/$rel"

    if [[ "$STATS" -eq 1 ]]; then
      stats_classify "$rel" "$src" "$tgt" "$dest" "$rel_full" "$dest_root" \
        "$allow_pull" "$playbook_prefix_for_ignore"
      continue
    fi

    if is_git_tracked "$rel_full"; then
      psrc="$src"
      if [[ -z "$psrc" ]]; then
        psrc="$(playbook_src_for_managed_rel "$rel" "$dest_root" "$playbook_prefix_for_ignore")"
      fi
      if [[ -n "$psrc" && -f "$dest" ]] && same_file "$dest" "$psrc"; then
        EXISTING+=("$rel_full")
        MANAGED+=("$rel_full")
      else
        echo "warning: $rel_full is git-tracked in target — leaving untouched" >&2
        EXCLUDED+=("$rel_full")
        record_tgit_tracked "$rel_full"
      fi
      continue
    fi

    if [[ -n "$src" ]]; then
      prel="$(rel_under "$PLAYBOOK_ROOT" "$src")"
      if is_ignored "$prel"; then
        note_ignored "$prel" "$rel_full"
        continue
      fi
    fi

    if [[ -n "$src" && -n "$tgt" ]]; then
      policy_key="$(conflict_policy_key "$folder_label" "$rel")"
      resolve_both_sides "$src" "$dest" "$rel_full" "$allow_pull" "$policy_key"
    elif [[ -n "$src" && -z "$tgt" ]]; then
      err="$(hardlink_to "$src" "$dest")" && {
        NEW_TO_TARGET+=("$rel_full")
        MANAGED+=("$rel_full")
      } || FAILURES+=("$rel_full ($err)")
    elif [[ -z "$src" && -n "$tgt" ]]; then
      if [[ "$allow_pull" -ne 1 ]]; then
        local dom="${dest_root##*/}"
        if ! is_ignored "$(overlay_rel "$dom")/$rel" && ! is_ignored "${dom}/$rel" &&
          is_stale_playbook_copy "$tgt" "$dom" "$rel"; then
          prune_target_file "$tgt" "$dest_root" "$rel_full"
        else
          TARGET_ONLY+=("$rel_full")
        fi
        continue
      fi
      pull_dest="$pull_root/$rel"
      if [[ -n "$playbook_prefix_for_ignore" ]]; then
        prel="${playbook_prefix_for_ignore}${rel}"
        if is_ignored "$prel"; then
          note_ignored "$prel" "$rel_full"
          continue
        fi
      fi
      err="$(hardlink_to "$tgt" "$pull_dest")" && {
        NEW_TO_PLAYBOOK+=("$rel_full")
        MANAGED+=("$rel_full")
      } || FAILURES+=("$rel_full ($err)")
    fi
  done < <(join -t "$SEP" -a1 -a2 -e '' -o 0,1.2,2.2 "$sf" "$tf")

  rm -f "$sf" "$tf"
}

# --- project sync ---

TARGET_ROOT=""
LIVE_NOTES=""
LIVE_GUIDES=""
DEVNOTES_DEST=""

is_git_tracked() {
  local rel="$1"
  [[ -n "$GIT_TRACKED_FILE" && -f "$GIT_TRACKED_FILE" ]] || return 1
  grep -qxF "$rel" "$GIT_TRACKED_FILE"
}

compute_git_tracked() {
  # In-memory (temp file): sync-root paths only. Not written to the exclude file.
  if [[ -n "$GIT_TRACKED_FILE" && -f "$GIT_TRACKED_FILE" ]]; then
    rm -f "$GIT_TRACKED_FILE"
  fi
  GIT_TRACKED_FILE="$(mktemp)"
  if git -C "$TARGET_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
    git -C "$TARGET_ROOT" ls-files | awk '
      $0 == "dev-guide.md" ||
      index($0, ".agents/") == 1 ||
      index($0, ".claude/") == 1 ||
      index($0, ".codex/") == 1 ||
      index($0, ".cursor/") == 1 ||
      index($0, ".dev-notes/") == 1 ||
      $0 ~ /\/dev-guide\.md$/ { print }
    ' | LC_ALL=C sort -u >"$GIT_TRACKED_FILE"
  else
    : >"$GIT_TRACKED_FILE"
  fi
}

write_exclude_file() {
  [[ "$STATS" -eq 1 ]] && return 0
  rm -f "$TARGET_ROOT/.cursor/.sync-playbook-excluded"
  rmdir "$TARGET_ROOT/.cursor" 2>/dev/null || true
  mkdir -p "$TARGET_ROOT/.agents"
  local out="$TARGET_ROOT/.agents/.sync-playbook-excluded"
  {
    echo "# sync-playbook exclusions (regenerated each sync)"
    if [[ ${#EXCLUDE_LINES[@]} -gt 0 ]]; then
      printf '%s\n' "${EXCLUDE_LINES[@]}" | LC_ALL=C sort -u
    fi
  } >"$out"
}

ensure_project_known() {
  local project="$1"
  [[ "$STATS" -eq 1 ]] || touch "$PROJECTS_FILE"
  grep -qxF "$project" "$PROJECTS_FILE" 2>/dev/null && return 0
  if [[ "$STATS" -eq 1 ]]; then
    echo "note: project '$project' is not in projects.txt (sync would register it)" >&2
    return 0
  fi
  if [[ "$YES" -eq 1 ]]; then
    echo "$project" >>"$PROJECTS_FILE"
    echo "note: appended '$project' to projects.txt"
    return 0
  fi
  printf "Project '%s' is not in projects.txt. Add it? [y/N] " "$project"
  local ans
  read_tty ans
  case "$ans" in
    y|Y|yes|YES) echo "$project" >>"$PROJECTS_FILE"; echo "note: appended '$project' to projects.txt" ;;
    *) echo "error: aborted (project not registered)" >&2; exit 1 ;;
  esac
}

scaffold_live_notes_if_needed() {
  if [[ -d "$LIVE_NOTES" ]]; then
    return 0
  fi
  if [[ "$STATS" -eq 1 ]]; then
    echo "note: no live notes at $LIVE_NOTES (sync would scaffold)" >&2
    return 0
  fi
  if [[ ! -d "$STRUCTURE" ]]; then
    echo "error: missing scaffold template: $STRUCTURE" >&2
    exit 1
  fi
  mkdir -p "$(dirname "$LIVE_NOTES")"
  cp -R "$STRUCTURE" "$LIVE_NOTES"
  echo "note: scaffolded $LIVE_NOTES"
}

build_oneway_forward_file() {
  local shared="$1" overlay="$2" out="$3"
  : >"$out"
  collect_files "$shared" >"$out"
  collect_files "$overlay" >>"$out"
  local merged
  merged="$(mktemp)"
  awk -F "$SEP" 'NF >= 2 { last[$1] = $0 } END { for (k in last) print last[k] }' "$out" >"$merged"
  mv "$merged" "$out"
}

warn_legacy_devnotes_devguides() {
  [[ -d "$DEVNOTES_DEST/dev-guides" ]] || return 0
  echo "warning: $DEVNOTES_DEST/dev-guides/ is obsolete (guides now live at <P>/dev-guide.md). Remove manually when ready." >&2
}

migrate_legacy_devnotes_symlink() {
  [[ -L "$DEVNOTES_DEST" ]] || return 0
  if [[ "$STATS" -eq 1 ]]; then
    echo "note: .dev-notes is a legacy symlink (sync migrates it); not inspected" >&2
    return 1
  fi
  local live_resolved target_resolved
  live_resolved="$(cd -P "$LIVE_NOTES" && pwd)"
  target_resolved="$(cd -P "$DEVNOTES_DEST" 2>/dev/null && pwd)" || target_resolved=""
  if [[ -n "$target_resolved" && "$target_resolved" == "$live_resolved" ]]; then
    rm -f "$DEVNOTES_DEST"
    echo "note: migrated legacy .dev-notes symlink to a hardlinked directory"
  else
    CONFLICTS+=(".dev-notes (unexpected symlink target; resolve manually)")
    return 1
  fi
}

# dom = .agents | .cursor ; sources: <playbook>/<dom> + <playbook>/<project><dom>
sync_oneway_domain() {
  local dom="$1"
  local forward_file target_file filtered
  forward_file="$(mktemp)"
  target_file="$(mktemp)"
  filtered="$(mktemp)"
  build_oneway_forward_file "$PLAYBOOK_ROOT/$dom" "$PLAYBOOK_ROOT/$(overlay_rel "$dom")" "$forward_file"
  filter_forward_ignored "$dom/" <"$forward_file" >"$filtered"
  collect_files "$TARGET_ROOT/$dom" |
    awk -F "$SEP" -v skip=".sync-playbook-excluded" '$1 != skip' >"$target_file"
  process_domain "$filtered" "$target_file" "$TARGET_ROOT/$dom" \
    "$PLAYBOOK_ROOT/$(overlay_rel "$dom")" "$dom/" 0
  rm -f "$forward_file" "$target_file" "$filtered"
}

sync_devnotes_domain() {
  if [[ -e "$DEVNOTES_DEST" && ! -L "$DEVNOTES_DEST" && ! -d "$DEVNOTES_DEST" ]]; then
    CONFLICTS+=(".dev-notes (exists but is not a directory; resolve manually)")
    return
  fi
  if [[ -L "$DEVNOTES_DEST" ]]; then
    migrate_legacy_devnotes_symlink || return
  fi
  [[ "$STATS" -eq 1 ]] || mkdir -p "$DEVNOTES_DEST"
  local forward_file target_file filtered
  forward_file="$(mktemp)"
  target_file="$(mktemp)"
  filtered="$(mktemp)"
  collect_devnotes_files "$LIVE_NOTES" >"$forward_file"
  filter_forward_ignored ".dev-notes/" <"$forward_file" >"$filtered"
  collect_devnotes_files "$DEVNOTES_DEST" >"$target_file"
  process_domain "$filtered" "$target_file" "$DEVNOTES_DEST" \
    "$LIVE_NOTES" ".dev-notes/" 1 "artifacts/live-notes/${PROJECT}/dev-notes/"
  rm -f "$forward_file" "$target_file" "$filtered"
}

filter_guides_nested_policy() {
  local root="$1" infile="$2"
  local outfile rel abs guide_abs nested mod_owner reg_proj
  root="$(cd -P "$root" && pwd)"
  outfile="$(mktemp)"
  while IFS="$SEP" read -r rel abs; do
    [[ -n "$rel" ]] || continue
    nested="$(nested_git_root_for_target_guide "$root" "$rel" 2>/dev/null)" || nested=""
    if [[ -z "$nested" ]]; then
      if [[ -n "$abs" ]]; then
        printf '%s%s%s\n' "$rel" "$SEP" "$abs"
      else
        printf '%s%s%s\n' "$rel" "$SEP" ""
      fi
      continue
    fi
    nested="$(cd -P "$nested" && pwd)"
    if [[ "$IGNORE_SUBMODULES" -eq 1 ]]; then
      echo "note: --ignore-submodules — skip $rel" >&2
      continue
    fi
    mod_owner="$(lookup_project_module_owner "$nested" 2>/dev/null)" || mod_owner=""
    if [[ -n "$mod_owner" && "$mod_owner" == "$PROJECT" ]]; then
      if [[ -n "$abs" ]]; then
        printf '%s%s%s\n' "$rel" "$SEP" "$abs"
      else
        printf '%s%s%s\n' "$rel" "$SEP" ""
      fi
      continue
    fi
    reg_proj="$(lookup_project_for_abs_path "$nested" 2>/dev/null)" || reg_proj=""
    if [[ -n "$reg_proj" ]]; then
      continue
    fi
    echo "note: skip unmapped nested guide path $rel (resolve via prompt on next interactive sync)" >&2
  done <"$infile" >"$outfile"
  mv "$outfile" "$infile"
}

sync_guides_domain_core() {
  [[ "$STATS" -eq 1 ]] || mkdir -p "$LIVE_GUIDES"
  local forward_file target_file filtered
  forward_file="$(mktemp)"
  target_file="$(mktemp)"
  filtered="$(mktemp)"
  collect_live_guides_forward "$LIVE_GUIDES" >"$forward_file"
  filter_forward_ignored "" <"$forward_file" >"$filtered"
  collect_project_guides_files_filtered "$TARGET_ROOT" >"$target_file"
  filter_guides_nested_policy "$TARGET_ROOT" "$filtered"
  filter_guides_nested_policy "$TARGET_ROOT" "$target_file"
  process_domain "$filtered" "$target_file" "$TARGET_ROOT" \
    "$LIVE_GUIDES" "" 1 "artifacts/live-notes/${PROJECT}/dev-notes/dev-guides/"
  rm -f "$forward_file" "$target_file" "$filtered"
}

sync_guides_domain_at() {
  local project="$1" target="$2"
  local save_project="$PROJECT" save_target="$TARGET_ROOT"
  local save_live="$LIVE_NOTES" save_guides="$LIVE_GUIDES"
  local save_devnotes="$DEVNOTES_DEST"
  local save_git_tracked="$GIT_TRACKED_FILE"
  local save_exclude_lines=("${EXCLUDE_LINES[@]+"${EXCLUDE_LINES[@]}"}")

  PROJECT="$project"
  TARGET_ROOT="$target"
  LIVE_NOTES="$PLAYBOOK_ROOT/artifacts/live-notes/$PROJECT/dev-notes"
  LIVE_GUIDES="$LIVE_NOTES/dev-guides"
  GIT_TRACKED_FILE=""
  EXCLUDE_LINES=()
  load_ignores_for_project "$PROJECT"
  ensure_project_known "$PROJECT"
  scaffold_live_notes_if_needed
  compute_git_tracked
  sync_guides_domain_core
  write_exclude_file
  [[ -n "$GIT_TRACKED_FILE" ]] && rm -f "$GIT_TRACKED_FILE"

  PROJECT="$save_project"
  TARGET_ROOT="$save_target"
  LIVE_NOTES="$save_live"
  LIVE_GUIDES="$save_guides"
  DEVNOTES_DEST="$save_devnotes"
  GIT_TRACKED_FILE="$save_git_tracked"
  EXCLUDE_LINES=("${save_exclude_lines[@]+"${save_exclude_lines[@]}"}")
}

run_queued_nested_guide_syncs() {
  local entry proj root
  while [[ ${#NESTED_GUIDE_SYNCS[@]} -gt 0 ]]; do
    entry="${NESTED_GUIDE_SYNCS[0]}"
    NESTED_GUIDE_SYNCS=("${NESTED_GUIDE_SYNCS[@]:1}")
    proj="${entry%%"$SEP"*}"
    root="${entry#*"$SEP"}"
    sync_guides_domain_at "$proj" "$root"
  done
}

sync_guides_domain() {
  NESTED_GUIDE_SYNCS=()
  NESTED_GUIDE_SYNC_SEEN=""
  sync_guides_domain_core
  run_queued_nested_guide_syncs
}

reset_report_arrays() {
  EXCLUDED=()
  EXISTING=()
  REPAIRED=()
  NEW_TO_TARGET=()
  NEW_TO_PLAYBOOK=()
  TARGET_ONLY=()
  PRUNED=()
  POINTER_ADDED=()
  SOURCE_BLOCKS=()
  CONFLICTS=()
  FAILURES=()
  MANAGED=()
  IGNORED=()
  EXCLUDE_LINES=()
  STATS_LINES=()
  FOLDER_POLICIES=()
}

print_report() {
  local label="$1"
  echo
  echo "=== sync report: $label ==="
  echo "=== gitignore ==="
  echo "git config --global core.excludesFile '~/.gitignore_global'"
  if [[ ${#MANAGED[@]} -gt 0 ]]; then
    printf '%s\n' "${MANAGED[@]}" | LC_ALL=C sort -u
  fi
  echo "=== end gitignore ==="

  if [[ ${#EXCLUDED[@]} -gt 0 ]]; then
    echo
    echo "=== Git-tracked in target (untouched) ==="
    printf '%s\n' "${EXCLUDED[@]}" | LC_ALL=C sort -u | sed 's/^/  /'
  fi
  if [[ ${#IGNORED[@]} -gt 0 ]]; then
    echo
    echo "=== Ignored (ignoresync) ==="
    printf '%s\n' "${IGNORED[@]}" | LC_ALL=C sort -u | sed 's/^/  /'
  fi
  if [[ ${#TARGET_ONLY[@]} -gt 0 ]]; then
    echo
    echo "=== Target-only ${ONEWAY_DOMAINS[*]} (not playbook-shipped; left in place) ==="
    printf '%s\n' "${TARGET_ONLY[@]}" | LC_ALL=C sort -u | sed 's/^/  /'
  fi
  if [[ ${#PRUNED[@]} -gt 0 ]]; then
    echo
    echo "=== Pruned (stale playbook copies no longer shipped) ==="
    printf '%s\n' "${PRUNED[@]}" | LC_ALL=C sort -u | sed 's/^/  /'
  fi
  if [[ ${#POINTER_ADDED[@]} -gt 0 ]]; then
    echo
    echo "=== Pointer to .agents/dev-guide.md added or updated ==="
    printf '%s\n' "${POINTER_ADDED[@]}" | sed 's/^/  /'
  fi
  if [[ ${#SOURCE_BLOCKS[@]} -gt 0 ]]; then
    echo
    echo "=== Source block (ai-playbook) written to host file ==="
    printf '%s\n' "${SOURCE_BLOCKS[@]}" | sed 's/^/  /'
  fi
  if [[ ${#REPAIRED[@]} -gt 0 ]]; then
    echo
    echo "=== Re-linked (inode repair / conflict resolved) ==="
    printf '%s\n' "${REPAIRED[@]}" | LC_ALL=C sort -u | sed 's/^/  /'
  fi
  if [[ ${#NEW_TO_TARGET[@]} -gt 0 ]]; then
    echo
    echo "=== Newly linked: playbook -> target ==="
    printf '%s\n' "${NEW_TO_TARGET[@]}" | LC_ALL=C sort -u | sed 's/^/  /'
  fi
  if [[ ${#NEW_TO_PLAYBOOK[@]} -gt 0 ]]; then
    echo
    echo "=== Newly linked: target -> playbook ==="
    printf '%s\n' "${NEW_TO_PLAYBOOK[@]}" | LC_ALL=C sort -u | sed 's/^/  /'
  fi
  echo
  echo "sync: existing=${#EXISTING[@]} repaired=${#REPAIRED[@]} new_to_target=${#NEW_TO_TARGET[@]} new_to_playbook=${#NEW_TO_PLAYBOOK[@]} excluded=${#EXCLUDED[@]} ignored=${#IGNORED[@]} target_only=${#TARGET_ONLY[@]} pruned=${#PRUNED[@]}"
}

sync_one_target() {
  local project="$1" target="$2"
  printf '\n=== project: %s @ %s ===\n' "$project" "$target" >&2
  PROJECT="$project"
  TARGET_ROOT="$target"
  LIVE_NOTES="$PLAYBOOK_ROOT/artifacts/live-notes/$PROJECT/dev-notes"
  LIVE_GUIDES="$LIVE_NOTES/dev-guides"
  DEVNOTES_DEST="$TARGET_ROOT/.dev-notes"

  reset_report_arrays
  load_ignores_for_project "$PROJECT"
  ensure_project_known "$PROJECT"
  scaffold_live_notes_if_needed
  compute_git_tracked

  local dom
  for dom in "${ONEWAY_DOMAINS[@]}"; do
    sync_oneway_domain "$dom"
  done
  sync_devnotes_domain
  warn_legacy_devnotes_devguides
  sync_guides_domain
  ensure_agents_pointer

  write_exclude_file
  [[ -n "$GIT_TRACKED_FILE" ]] && rm -f "$GIT_TRACKED_FILE"
  GIT_TRACKED_FILE=""

  if [[ "$STATS" -eq 1 ]]; then
    print_stats "$PROJECT @ $TARGET_ROOT"
    return 0
  fi
  print_report "$PROJECT @ $TARGET_ROOT"

  local exit_code=0
  if [[ ${#CONFLICTS[@]} -gt 0 ]]; then
    echo
    echo "=== Conflicts (skipped; re-run with --force to apply playbook) ==="
    printf '  %s\n' "${CONFLICTS[@]}"
    exit_code=1
  fi
  if [[ ${#FAILURES[@]} -gt 0 ]]; then
    echo
    echo "=== Failures ==="
    printf '  %s\n' "${FAILURES[@]}"
    exit_code=1
  fi
  return "$exit_code"
}

register_machine_path() {
  local project="$1" path="$2"
  local line="${project}:${path}"
  touch "$MACHINE_DIR/projects.txt"
  if grep -qxF "$line" "$MACHINE_DIR/projects.txt" 2>/dev/null; then
    return 0
  fi
  if [[ "$YES" -eq 1 ]]; then
    echo "$line" >>"$MACHINE_DIR/projects.txt"
    echo "note: registered $line in machines/${MACHINE_ID}/projects.txt"
    return 0
  fi
  printf "Register %s in machines/%s/projects.txt? [y/N] " "$line" "$MACHINE_ID"
  local ans
  read_tty ans
  case "$ans" in
    y|Y|yes|YES)
      echo "$line" >>"$MACHINE_DIR/projects.txt"
      echo "note: registered $line"
      ;;
  esac
}

rewrite_machine_projects_line() {
  local old_line="$1" new_line="$2"
  local tmp
  tmp="$(mktemp)"
  awk -v o="$old_line" -v n="$new_line" 'BEGIN{done=0} $0==o && !done { print n; done=1; next } { print }' \
    "$MACHINE_DIR/projects.txt" >"$tmp"
  mv "$tmp" "$MACHINE_DIR/projects.txt"
}

delete_machine_projects_line() {
  local old_line="$1"
  local tmp
  tmp="$(mktemp)"
  awk -v o="$old_line" '$0!=o' "$MACHINE_DIR/projects.txt" >"$tmp"
  mv "$tmp" "$MACHINE_DIR/projects.txt"
}

handle_missing_path() {
  local project="$1" path="$2" line="$3"
  echo "warning: path missing or not a git root for $project: $path" >&2
  if [[ "$YES" -eq 1 || "$STATS" -eq 1 ]]; then
    echo "note: --yes ⇒ skip $line" >&2
    return 1
  fi
  printf "update / skip / delete [u/s/d]? " >&2
  local ans newp
  read_tty ans
  case "$ans" in
    u|U)
      printf "New absolute path: " >&2
      read_tty newp
      rewrite_machine_projects_line "$line" "${project}:${newp}"
      if dir_has_git "$newp"; then
        echo "$newp"
        return 0
      fi
      echo "warning: new path still invalid — skip" >&2
      return 1
      ;;
    d|D)
      delete_machine_projects_line "$line"
      echo "note: deleted $line" >&2
      return 1
      ;;
    *)
      echo "note: skip $line" >&2
      return 1
      ;;
  esac
}

# --- syncmap ---

# Host file kind from its basename: sh | vim | tmux (empty = unsupported).
source_block_kind() {
  case "${1##*/}" in
    *zshrc|*bashrc|*profile|*.sh) echo sh ;;
    *vimrc|*.vim) echo vim ;;
    *tmux.conf) echo tmux ;;
    *.md|*.txt) echo plain ;;
  esac
}

render_source_block() {
  local kind="$1" path="$2" c="#"
  if [[ "$kind" == plain ]]; then
    printf 'Always read and follow the instructions in `%s` before starting a task.\n' "$path"
    return
  fi
  [[ "$kind" == vim ]] && c='"'
  printf '%s >>> ai-playbook >>>\n' "$c"
  case "$kind" in
    sh) printf '[[ -f "%s" ]] && source "%s"\n' "$path" "$path" ;;
    vim)
      printf "if filereadable('%s')\n" "$path"
      printf "  execute 'source' fnameescape('%s')\n" "$path"
      printf 'endif\n'
      ;;
    tmux) printf 'source-file -q "%s"\n' "$path" ;;
    plain) printf 'Always read and follow the instructions in `%s` before starting a task.\n' "$path" ;;
  esac
  printf '%s <<< ai-playbook <<<\n' "$c"
}

# Prints current block (markers included); returns 2 if start marker has no end.
extract_source_block() {
  local host="$1" c="$2"
  if [[ "$(source_block_kind "$host")" == plain ]]; then
    awk '/^# >>> ai-playbook >>>$/ { inb = 1; next }
         inb && /^# <<< ai-playbook <<<$/{ inb = 0; exit }
         inb { print }' "$host"
    return
  fi
  awk -v s="$c >>> ai-playbook >>>" -v e="$c <<< ai-playbook <<<" '
    $0 == s { inb = 1 }
    inb { print }
    inb && $0 == e { done = 1; exit }
    END { if (inb && !done) exit 2 }
  ' "$host"
}

# Host still hard-linked to a playbook file (legacy whole-file syncmap install).
host_is_playbook_hardlink() {
  local host="$1" links ino
  links="$(stat -f '%l' "$host")"
  [[ "$links" -gt 1 ]] || return 1
  [[ "$(stat -f '%d' "$host")" == "$(stat -f '%d' "$PLAYBOOK_ROOT")" ]] || return 1
  ino="$(stat -f '%i' "$host")"
  [[ -n "$(find -P "$PLAYBOOK_ROOT" -path "$PLAYBOOK_ROOT/.git" -prune -o -type f -inum "$ino" -print 2>/dev/null | head -n1)" ]]
}

ensure_source_block() {
  local host="$1" dest="$2"
  local label="block=>$host" kind c block current rc ans tmp
  kind="$(source_block_kind "$host")"
  if [[ -z "$kind" ]]; then
    echo "warning: unsupported host file type for source block — skip: $host" >&2
    return 0
  fi
  if [[ "$host" == "$dest" ]]; then
    FAILURES+=("$label (host equals dest)")
    return 0
  fi
  c="#"
  [[ "$kind" == vim ]] && c='"'
  block="$(render_source_block "$kind" "$dest")"

  if [[ -L "$host" || ( -e "$host" && ! -f "$host" ) ]]; then
    if [[ "$STATS" -eq 1 ]]; then
      stats_add "!" "" "" "$label" "host is a symlink or not a regular file"
    else
      FAILURES+=("$label (host is a symlink or not a regular file; resolve manually)")
    fi
    return 0
  fi

  if [[ ! -e "$host" ]]; then
    if [[ "$STATS" -eq 1 ]]; then
      stats_add ">" "" "" "$label" "host missing; sync creates it with the block"
      return 0
    fi
    mkdir -p "$(dirname "$host")"
    printf '%s\n' "$block" >"$host"
    SOURCE_BLOCKS+=("$host (created)")
    return 0
  fi

  if host_is_playbook_hardlink "$host"; then
    if [[ "$STATS" -eq 1 ]]; then
      stats_add ">" "" "$host" "$label" "hard link to playbook file; sync replaces it with a fresh file (prompt)"
      return 0
    fi
    ans=n
    if [[ "$FORCE" -eq 1 ]]; then
      ans=y
    else
      printf "Host %s is a hard link to a playbook file. Replace with a fresh file holding only the source block? [y/N] " "$host" >&2
      read_tty ans
    fi
    case "$ans" in
      y|Y|yes|YES)
        rm -f "$host"
        printf '%s\n' "$block" >"$host"
        SOURCE_BLOCKS+=("$host (migrated from hard link)")
        ;;
      *) CONFLICTS+=("$label (still a hard link to a playbook file)") ;;
    esac
    return 0
  fi

  rc=0
  if [[ "$kind" == plain ]]; then
    current="$(extract_source_block "$host" "$c")" || rc=$?
    if [[ "$rc" -eq 0 && -z "$current" ]] && grep -qxF "$block" "$host"; then
      current="$block"
    fi
  else
    current="$(extract_source_block "$host" "$c")" || rc=$?
  fi
  if [[ "$rc" -eq 2 ]]; then
    if [[ "$STATS" -eq 1 ]]; then
      stats_add "!" "" "$host" "$label" "start marker without end marker"
    else
      FAILURES+=("$label (start marker without end marker; fix manually)")
    fi
    return 0
  fi
  if [[ "$current" == "$block" ]]; then
    if [[ "$STATS" -eq 1 ]]; then
      stats_add "=" "" "$host" "$label"
    else
      EXISTING+=("$label")
    fi
    return 0
  fi
  if [[ "$STATS" -eq 1 ]]; then
    if [[ -n "$current" ]]; then
      stats_add ">" "" "$host" "$label" "block outdated; sync rewrites it in place"
    else
      stats_add ">" "" "$host" "$label" "block missing; sync appends it"
    fi
    return 0
  fi
  if [[ -n "$current" ]]; then
    tmp="$(mktemp)"
    if [[ "$kind" == plain ]]; then
      BLK="$block" awk '
        /^# >>> ai-playbook >>>$/ { print ENVIRON["BLK"]; skip = 1; next }
        skip && /^# <<< ai-playbook <<<$/{ skip = 0; next }
        !skip { print }
      ' "$host" >"$tmp" && cat "$tmp" >"$host"
    else
      BLK="$block" awk -v s="$c >>> ai-playbook >>>" -v e="$c <<< ai-playbook <<<" '
      $0 == s { print ENVIRON["BLK"]; skip = 1; next }
      skip && $0 == e { skip = 0; next }
      !skip { print }
      ' "$host" >"$tmp" && cat "$tmp" >"$host"
    fi
    rm -f "$tmp"
    SOURCE_BLOCKS+=("$host (updated)")
  else
    if [[ -s "$host" ]]; then
      [[ -n "$(tail -c1 "$host")" ]] && printf '\n' >>"$host"
      printf '\n' >>"$host"
    fi
    printf '%s\n' "$block" >>"$host"
    [[ "$kind" != plain ]] || printf '\n' >>"$host"
    SOURCE_BLOCKS+=("$host (appended)")
  fi
}

# folder (optional 4th): syncmap dir label for one folder-level conflict prompt.
sync_one_map_file() {
  local src="$1" dest="$2" label="$3"
  local folder="${4:-$label}"
  if [[ "$STATS" -eq 1 ]]; then
    if [[ ! -e "$dest" && ! -L "$dest" ]]; then
      stats_add ">" "$src" "" "$label" "new; playbook → dest"
    elif [[ ! -f "$dest" ]]; then
      stats_add "!" "$src" "" "$label" "dest exists and is not a regular file"
    elif same_file "$src" "$dest"; then
      stats_add "=" "$src" "$dest" "$label"
    elif same_bytes "$src" "$dest"; then
      stats_add "~" "$src" "$dest" "$label" "same content, not linked; sync re-links"
    else
      stats_add ">" "$src" "$dest" "$label" "changed; playbook → dest"
    fi
    return 0
  fi
  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ -f "$dest" ]]; then
      resolve_both_sides "$src" "$dest" "$label" 0 "$folder"
    else
      FAILURES+=("$label (dest exists and is not a regular file)")
    fi
  else
    local err
    err="$(hardlink_to "$src" "$dest")" && {
      NEW_TO_TARGET+=("$label")
      MANAGED+=("$label")
    } || FAILURES+=("$label ($err)")
  fi
}

process_syncmap() {
  reset_report_arrays
  local map="$MACHINE_DIR/syncmap.txt"
  [[ -f "$map" ]] || { echo "note: no syncmap at $map"; return 0; }
  local line src dest host src_abs f rel dest_f
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" == \#* ]] && continue
    src="${line%%:*}"
    dest="${line#*:}"
    host=""
    if [[ "$dest" == *:* ]]; then
      host="${dest#*:}"
      dest="${dest%%:*}"
    fi
    if [[ "$src" == "$line" || -z "$src" || -z "$dest" ]]; then
      echo "warning: bad syncmap line (want playbook-rel:/abs/dest[:/abs/host]): $line" >&2
      continue
    fi
    src_abs="$PLAYBOOK_ROOT/$src"
    if [[ ! -e "$src_abs" ]]; then
      echo "warning: syncmap source missing — skip: $src" >&2
      continue
    fi
    if [[ -f "$src_abs" ]]; then
      sync_one_map_file "$src_abs" "$dest" "$src=>$dest"
      [[ -z "$host" ]] || ensure_source_block "$host" "$dest"
    elif [[ -d "$src_abs" ]]; then
      [[ -z "$host" ]] || echo "warning: host field ignored for directory entry: $src" >&2
      local map_folder="${src}/" map_conflicts=0 dest_f
      if [[ "$STATS" -ne 1 ]]; then
        while IFS= read -r -d '' f; do
          rel="$(rel_under "$src_abs" "$f")"
          dest_f="$dest/$rel"
          [[ -f "$dest_f" ]] || continue
          same_file "$f" "$dest_f" && continue
          same_bytes "$f" "$dest_f" && continue
          map_conflicts=$((map_conflicts + 1))
        done < <(find -P "$src_abs" -type f -print0)
        if [[ "$map_conflicts" -gt 0 ]]; then
          ensure_folder_conflict_policy "$map_folder" 0 "$map_conflicts"
        fi
      fi
      while IFS= read -r -d '' f; do
        rel="$(rel_under "$src_abs" "$f")"
        dest_f="$dest/$rel"
        sync_one_map_file "$f" "$dest_f" "$src/$rel=>$dest_f" "$map_folder"
      done < <(find -P "$src_abs" -type f -print0)
    else
      echo "warning: syncmap source not file/dir — skip: $src" >&2
    fi
  done <"$map"
  if [[ "$STATS" -eq 1 ]]; then
    print_stats "syncmap @ $MACHINE_ID"
    return 0
  fi
  print_report "syncmap @ $MACHINE_ID"
  local exit_code=0
  [[ ${#CONFLICTS[@]} -eq 0 ]] || exit_code=1
  [[ ${#FAILURES[@]} -eq 0 ]] || exit_code=1
  return "$exit_code"
}

# --- main ---

CWD="$(pwd -P 2>/dev/null || pwd)"
OVERALL_EXIT=0

# Playbook cwd: same sync script path as this process (handles path aliasing).
is_playbook_cwd() {
  [[ -f "$CWD/scripts/sync-playbook.sh" ]] && same_file "$CWD/scripts/sync-playbook.sh" "$SCRIPT_DIR/sync-playbook.sh"
}

if [[ "$MACHINE_MODE" -eq 1 ]]; then
  resolve_machine
  process_syncmap || OVERALL_EXIT=$?
  exit "$OVERALL_EXIT"
fi

if is_playbook_cwd; then
  resolve_machine
  local_lines=0
  # sync_one_target reassigns PROJECT; keep the --project filter separately.
  PROJECT_FILTER="$PROJECT"
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" == \#* ]] && continue
    local_proj="${line%%:*}"
    local_path="${line#*:}"
    if [[ "$local_proj" == "$line" || -z "$local_proj" || -z "$local_path" ]]; then
      echo "warning: bad projects.txt line (want project:/abs/path): $line" >&2
      continue
    fi
    if [[ -n "$PROJECT_FILTER" && "$local_proj" != "$PROJECT_FILTER" ]]; then
      continue
    fi
    local_lines=1
    if ! dir_has_git "$local_path"; then
      new_path=""
      if new_path="$(handle_missing_path "$local_proj" "$local_path" "$line")"; then
        local_path="$new_path"
      else
        continue
      fi
    fi
    sync_one_target "$local_proj" "$local_path" || OVERALL_EXIT=$?
  done <"$MACHINE_DIR/projects.txt"
  if [[ "$local_lines" -eq 0 ]]; then
    if [[ -n "$PROJECT_FILTER" ]]; then
      echo "error: no paths for project '$PROJECT_FILTER' on machine '$MACHINE_ID'" >&2
      exit 1
    fi
    echo "note: no project paths in machines/${MACHINE_ID}/projects.txt — nothing to sync"
  fi
  exit "$OVERALL_EXIT"
fi

# Target-cwd mode
if [[ -z "$PROJECT" ]]; then
  echo "error: --project is required when run from a target repo" >&2
  usage >&2
  exit 2
fi
if ! dir_has_git "$CWD"; then
  echo "error: current directory is not a git repo root (missing .git file or directory): $CWD" >&2
  exit 1
fi

resolve_machine
load_ignores_for_project "$PROJECT"
[[ "$STATS" -eq 1 ]] || register_machine_path "$PROJECT" "$CWD"
sync_one_target "$PROJECT" "$CWD" || OVERALL_EXIT=$?
exit "$OVERALL_EXIT"
