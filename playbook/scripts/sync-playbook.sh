#!/usr/bin/env bash
# Sync machine configuration by profile, or explicitly install shared user assets.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
PLAYBOOK_DIR="$(cd "$SCRIPT_DIR/.." && pwd -P)"
PLAYBOOK_ROOT="$(cd "$PLAYBOOK_DIR/.." && pwd -P)"

usage() {
  cat <<'USAGE'
Usage:
  sync-playbook.sh [--machine <name>] [--yes] [--force]
  sync-playbook.sh --user-assets [--prune]

Default mode syncs machine configuration from the current hostname profile.
--machine <name> selects another profile in playbook/machines/<name>/syncmap.txt.
--user-assets explicitly installs playbook-authored dev- rules, skills, and Codex
agents into this user's home directories. Source-backed assets overwrite the
installed copy. Destination-only dev- assets are reported and preserved unless
--prune is also supplied.

Machine options:
  --yes    Skip conflicting mapped files.
  --force  Replace conflicting mapped files without prompting.
USAGE
}

MODE=machine
MACHINE_NAME="${SYNC_PLAYBOOK_HOSTNAME:-$(hostname)}"
MACHINE_EXPLICIT=0
YES=0
FORCE=0
PRUNE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --machine)
      [[ $# -ge 2 && -n "$2" ]] || { echo 'error: --machine requires a profile name' >&2; exit 2; }
      MACHINE_NAME="$2"; MACHINE_EXPLICIT=1; shift 2 ;;
    --user-assets) MODE=user-assets; shift ;;
    --prune) PRUNE=1; shift ;;
    --yes) YES=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --project|--ignore-submodules|--stats)
      echo "error: $1 is no longer supported; sync-playbook manages machine configuration and explicit user assets only" >&2
      exit 2 ;;
    *) echo "error: unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ "$MODE" == user-assets ]]; then
  [[ "$MACHINE_EXPLICIT" -eq 0 ]] || { echo 'error: --machine cannot be combined with --user-assets' >&2; exit 2; }
  [[ "$YES" -eq 0 && "$FORCE" -eq 0 ]] || { echo 'error: --yes and --force apply only to machine configuration sync' >&2; exit 2; }
elif [[ "$PRUNE" -eq 1 ]]; then
  echo 'error: --prune is available only with --user-assets' >&2
  exit 2
fi

fail() { echo "error: $*" >&2; exit 1; }

# Machine profile sync -------------------------------------------------------

read_tty() { read -r "$@" </dev/tty; }

same_bytes() { [[ -f "$1" && -f "$2" ]] && cmp -s "$1" "$2"; }

install_machine_file() {
  local src="$1" dest="$2" label="$3" answer tmp
  if [[ -L "$dest" || ( -e "$dest" && ! -f "$dest" ) ]]; then
    echo "error: destination is not a regular file: $dest" >&2
    return 1
  fi
  if [[ -f "$dest" ]] && same_bytes "$src" "$dest"; then
    echo "in sync: $label"
    return 0
  fi
  if [[ -e "$dest" ]]; then
    if [[ "$FORCE" -eq 1 ]]; then
      answer=y
    elif [[ "$YES" -eq 1 || ! -t 0 ]]; then
      answer=n
    else
      printf 'Replace changed config %s? [y/N] ' "$dest" >&2
      read_tty answer
    fi
    case "$answer" in y|Y|yes|YES) ;; *) echo "kept: $dest"; return 0 ;; esac
  fi
  mkdir -p "$(dirname "$dest")"
  tmp="$dest.sync-playbook.tmp.$$"
  cp -p "$src" "$tmp"
  mv -f "$tmp" "$dest"
  echo "synced: $label -> $dest"
}

source_block_kind() {
  case "${1##*/}" in
    *zshrc|*bashrc|*profile|*.sh) echo sh ;;
    *vimrc|*.vim) echo vim ;;
    *tmux.conf) echo tmux ;;
    *.md|*.txt) echo plain ;;
  esac
}

render_source_block() {
  local kind="$1" path="$2" comment='#'
  if [[ "$kind" == plain ]]; then
    printf 'Always read and follow the instructions in `%s` before starting a task.\n' "$path"
    return
  fi
  [[ "$kind" == vim ]] && comment='"'
  printf '%s >>> ai-playbook >>>\n' "$comment"
  case "$kind" in
    sh) printf '[[ -f "%s" ]] && source "%s"\n' "$path" "$path" ;;
    vim) printf "if filereadable('%s')\n  execute 'source' fnameescape('%s')\nendif\n" "$path" "$path" ;;
    tmux) printf 'source-file -q "%s"\n' "$path" ;;
  esac
  printf '%s <<< ai-playbook <<<\n' "$comment"
}

ensure_source_block() {
  local host="$1" dest="$2" source="$3" kind comment='#' block tmp block_file answer
  kind="$(source_block_kind "$host")"
  [[ -n "$kind" ]] || { echo "warning: unsupported host file type: $host" >&2; return 0; }
  [[ "$host" != "$dest" ]] || { echo "error: host and destination are the same file: $host" >&2; return 1; }
  [[ "$kind" != vim ]] || comment='"'
  block="$(render_source_block "$kind" "$dest")"
  if [[ -L "$host" || ( -e "$host" && ! -f "$host" ) ]]; then
    echo "error: host config is not a regular file: $host" >&2
    return 1
  fi
  mkdir -p "$(dirname "$host")"
  if [[ -f "$host" && -f "$source" && "$host" -ef "$source" ]]; then
    if [[ "$FORCE" -eq 1 ]]; then
      rm -f "$host"
    elif [[ "$YES" -eq 1 || ! -t 0 ]]; then
      echo "kept legacy hard-linked host config: $host"
      return 0
    else
      printf 'Replace hard-linked host config %s with only its source block? [y/N] ' "$host" >&2
      read_tty answer
      case "$answer" in y|Y|yes|YES) rm -f "$host" ;; *) echo "kept: $host"; return 0 ;; esac
    fi
  fi
  if [[ ! -f "$host" ]]; then
    printf '%s\n' "$block" >"$host"
    echo "added source block: $host"
    return 0
  fi
  if [[ "$kind" == plain ]]; then
    if grep -qxF "$block" "$host"; then return 0; fi
    if grep -qF 'Always read and follow the instructions in `' "$host"; then
      tmp="$host.sync-playbook.tmp.$$"
      if ! awk -v block="$block" '/^Always read and follow the instructions in `/ { print block; next } { print }' "$host" >"$tmp"; then
        rm -f "$tmp"
        echo "error: failed to update source pointer: $host" >&2
        return 1
      fi
      mv -f "$tmp" "$host" || return 1
      echo "updated source pointer: $host"
      return 0
    fi
    [[ ! -s "$host" ]] || { [[ -z "$(tail -c 1 "$host")" ]] || printf '\n' >>"$host"; printf '\n' >>"$host"; }
    printf '%s\n' "$block" >>"$host"
    return 0
  fi
  if grep -qFx "$comment >>> ai-playbook >>>" "$host"; then
    if ! grep -qFx "$comment <<< ai-playbook <<<" "$host"; then
      echo "error: incomplete ai-playbook source block in $host" >&2
      return 1
    fi
    tmp="$host.sync-playbook.tmp.$$"
    block_file="$tmp.block"
    if ! printf '%s\n' "$block" >"$block_file"; then
      rm -f "$tmp" "$block_file"
      echo "error: failed to prepare source block: $host" >&2
      return 1
    fi
    if ! awk -v start="$comment >>> ai-playbook >>>" -v end="$comment <<< ai-playbook <<<" -v blockfile="$block_file" '
      $0 == start { while ((getline line < blockfile) > 0) print line; close(blockfile); skip = 1; next }
      skip && $0 == end { skip = 0; next }
      !skip { print }
    ' "$host" >"$tmp"; then
      rm -f "$tmp" "$block_file"
      echo "error: failed to update source block: $host" >&2
      return 1
    fi
    rm -f "$block_file"
    mv -f "$tmp" "$host" || return 1
    echo "updated source block: $host"
  else
    [[ ! -s "$host" ]] || { [[ -z "$(tail -c 1 "$host")" ]] || printf '\n' >>"$host"; printf '\n' >>"$host"; }
    printf '%s\n' "$block" >>"$host"
    echo "added source block: $host"
  fi
}

sync_machine_profile() {
  local profile="$PLAYBOOK_DIR/machines/$MACHINE_NAME/syncmap.txt" line src dest host source_abs f rel target
  [[ "$MACHINE_NAME" != */* && "$MACHINE_NAME" != '.' && "$MACHINE_NAME" != '..' ]] || fail "machine profile name must be one path component: $MACHINE_NAME"
  [[ -f "$profile" ]] || fail "no machine profile '$MACHINE_NAME' ($profile)"
  echo "machine profile: $MACHINE_NAME"
  python3 "$SCRIPT_DIR/reconcile-machine.py" "$PLAYBOOK_DIR" "$profile" "$HOME/.playbook" || return 1
  while IFS=: read -r src dest host || [[ -n "${src:-}" ]]; do
    [[ -z "${src:-}" || "$src" == \#* ]] && continue
    if [[ -z "${dest:-}" || "$src" == /* || "$src" == *../* || "$dest" != /* ]]; then
      echo "warning: bad syncmap row (want playbook-rel:/absolute-destination[:/absolute-host]): $src:${dest:-}" >&2
      continue
    fi
    source_abs="$PLAYBOOK_DIR/$src"
    if [[ ! -e "$source_abs" ]]; then
      echo "warning: missing config source: $source_abs" >&2
      continue
    fi
    if [[ -f "$source_abs" ]]; then
      install_machine_file "$source_abs" "$dest" "$src" || return 1
      [[ -z "${host:-}" ]] || ensure_source_block "$host" "$dest" "$source_abs" || return 1
    elif [[ -d "$source_abs" ]]; then
      [[ -z "${host:-}" ]] || echo "warning: host field ignored for directory source: $src" >&2
      while IFS= read -r -d '' f; do
        rel="${f#"$source_abs"/}"
        target="$dest/$rel"
        install_machine_file "$f" "$target" "$src/$rel" || return 1
      done < <(find -P "$source_abs" -type f -print0)
    else
      echo "warning: unsupported config source: $source_abs" >&2
    fi
  done <"$profile"
}

# User asset sync ------------------------------------------------------------

ASSET_REPORT=()

install_dev_file() {
  local src="$1" dest="$2" tmp
  mkdir -p "$(dirname "$dest")"
  tmp="$dest.sync-playbook.tmp.$$"
  cp -p "$src" "$tmp"
  mv -f "$tmp" "$dest"
  echo "installed: ${src#"$PLAYBOOK_ROOT"/} -> $dest"
}

install_dev_skill() {
  local src="$1" dest="$2" name
  name="${src##*/}"
  [[ -d "$src" && "$name" == dev-* ]] || return 0
  rm -rf "$dest/$name"
  mkdir -p "$dest"
  cp -R "$src" "$dest/$name"
  echo "installed: ${src#"$PLAYBOOK_ROOT"/} -> $dest/$name"
}

source_has_file() { [[ -f "$1" ]]; }

scan_stale_files() {
  local source_dir="$1" dest_dir="$2" file name
  [[ -d "$dest_dir" ]] || return 0
  for file in "$dest_dir"/dev-*; do
    [[ -e "$file" && -f "$file" ]] || continue
    name="${file##*/}"
    if ! source_has_file "$source_dir/$name"; then
      ASSET_REPORT+=("$file")
      if [[ "$PRUNE" -eq 1 ]]; then rm -f "$file"; echo "pruned: $file"; else echo "not pruned: $file"; fi
    fi
  done
}

scan_stale_skills() {
  local source_dir="$1" dest_dir="$2" dir name
  [[ -d "$dest_dir" ]] || return 0
  for dir in "$dest_dir"/dev-*; do
    [[ -e "$dir" && -d "$dir" ]] || continue
    name="${dir##*/}"
    [[ -d "$source_dir/$name" ]] && continue
    ASSET_REPORT+=("$dir")
    if [[ "$PRUNE" -eq 1 ]]; then rm -rf "$dir"; echo "pruned: $dir"; else echo "not pruned: $dir"; fi
  done
}

sync_user_assets() {
  local src dest item tool_dir
  local HOME_DIR="${HOME:?HOME must be set}"
  local CODEX_HOME_DIR="${CODEX_HOME:-$HOME_DIR/.codex}"
  local rules_src="$PLAYBOOK_ROOT/.agents/rules" skills_src="$PLAYBOOK_ROOT/.agents/skills"
  local codex_src="$PLAYBOOK_ROOT/.codex/agents"
  local rules_dest="$HOME_DIR/.agents/rules" skills_dest="$HOME_DIR/.agents/skills"
  local codex_dest="$CODEX_HOME_DIR/agents"
  echo 'user asset sync: dev- rules, skills, and Codex agents'
  if [[ -d "$rules_src" ]]; then
    for src in "$rules_src"/dev-*; do
      [[ -e "$src" && -f "$src" ]] || continue
      install_dev_file "$src" "$rules_dest/${src##*/}"
    done
  fi
  if [[ -d "$skills_src" ]]; then
    for src in "$skills_src"/dev-*; do
      [[ -e "$src" && -d "$src" ]] || continue
      install_dev_skill "$src" "$skills_dest"
    done
  fi
  if [[ -d "$codex_src" ]]; then
    for src in "$codex_src"/dev-*; do
      [[ -e "$src" && -f "$src" ]] || continue
      install_dev_file "$src" "$codex_dest/${src##*/}"
    done
  fi

  scan_stale_files "$rules_src" "$rules_dest"
  scan_stale_skills "$skills_src" "$skills_dest"
  scan_stale_files "$codex_src" "$codex_dest"
  for tool_dir in .claude .cursor; do
    [[ -d "$PLAYBOOK_ROOT/$tool_dir" ]] || continue
    while IFS= read -r -d '' item; do
      echo "uninstalled unverified tool asset: ${item#"$PLAYBOOK_ROOT"/}"
    done < <(find -P "$PLAYBOOK_ROOT/$tool_dir" \( -type f -o -type d \) -name 'dev-*' -print0)
  done
  if [[ "$PRUNE" -eq 0 && ${#ASSET_REPORT[@]} -gt 0 ]]; then
    echo "preserved ${#ASSET_REPORT[@]} destination-only dev- asset(s); pass --prune to remove them"
  fi
}

if [[ "$MODE" == user-assets ]]; then
  sync_user_assets
else
  sync_machine_profile
fi
