#!/usr/bin/env bash
# Print the closest applicable guide for each path, grouping shared guides.
if [ "$#" -eq 0 ]; then
  printf 'Usage: %s PATH [PATH ...]\n' "${0##*/}" >&2
  exit 2
fi

# Normalize lexically without requiring the final path to exist.
normalize_path() {
  local input=$1 part result=
  local -a parts stack
  case $input in /*) ;; *) input=$PWD/$input ;; esac
  IFS=/ read -r -a parts <<< "$input"
  stack=()
  for part in "${parts[@]}"; do
    case $part in ''|.) ;; ..) if ((${#stack[@]})); then unset 'stack[${#stack[@]}-1]'; fi ;; *) stack[${#stack[@]}]=$part ;; esac
  done
  for part in "${stack[@]}"; do result=$result/$part; done
  NORMALIZED=${result:-/}
}

guides=() paths=() missing=()
for input in "$@"; do
  normalize_path "$input"
  target=$NORMALIZED
  if [ -d "$target" ]; then described=$target; else described=${target%/*}; described=${described:-/}; fi
  found=
  while :; do
    owner=$described
    while :; do
      if [ "$owner" = / ]; then relative=${described#/}; else relative=${described#"$owner"}; relative=${relative#/}; fi
      candidate=${owner%/}/.dev-notes/dev-guides
      if [ -n "$relative" ]; then candidate=$candidate/$relative; fi
      candidate=$candidate/dev-guide.md
      if [ -f "$candidate" ] && [ -r "$candidate" ]; then found=$candidate; break; fi
      [ "$owner" = / ] && break
      owner=${owner%/*}; owner=${owner:-/}
    done
    [ -n "$found" ] && break
    [ "$described" = / ] && break
    described=${described%/*}; described=${described:-/}
  done
  if [ -z "$found" ]; then missing[${#missing[@]}]=$input; continue; fi
  match=-1
  for ((i=0; i<${#guides[@]}; i++)); do
    if [ "${guides[$i]}" = "$found" ]; then match=$i; break; fi
  done
  if [ "$match" -lt 0 ]; then
    match=${#guides[@]}; guides[$match]=$found; paths[$match]=$input
  else
    paths[$match]=${paths[$match]}$'\n'$input
  fi
done
for ((i=0; i<${#guides[@]}; i++)); do
  printf 'Guide: %s\nPaths:\n%s\nContent:\n' "${guides[$i]}" "${paths[$i]}"
  cat -- "${guides[$i]}" 2>/dev/null || :
  printf '\n'
done
for input in "${missing[@]}"; do printf 'No guide: %s\n' "$input"; done
