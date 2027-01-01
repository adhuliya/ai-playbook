#!/usr/bin/env bash
# Print the closest applicable guide for each path, grouping shared guides.
verbose=0 trace=0
inputs=()
while [ "$#" -gt 0 ]; do
  case $1 in
    -v) verbose=1 ;;
    --trace) trace=1 ;;
    --help)
      printf 'Usage: %s [-v] [--trace] [--] [PATH ...]\n' "${0##*/}"
      printf 'Find the nearest guide for each path (default: .).\n  -v       Show absolute guide locations.\n  --trace  Show lookup attempts and access issues.\n  --help   Show this help.\n  --       Treat remaining arguments as paths.\n'
      exit 0 ;;
    --) shift; while [ "$#" -gt 0 ]; do inputs[${#inputs[@]}]=$1; shift; done; break ;;
    -*) printf 'Unknown option: %s. Use --help for options.\n' "$1"; exit 0 ;;
    *) inputs[${#inputs[@]}]=$1 ;;
  esac
  shift
done
if [ "${#inputs[@]}" -eq 0 ]; then inputs[0]=.; fi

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

trace_access_issue() {
  local probe=${1%/*}
  while :; do
    if [ -d "$probe" ] && [ ! -x "$probe" ]; then
      printf 'Cannot access directory: %s\n' "$probe"
      return
    fi
    [ "$probe" = / ] && return
    probe=${probe%/*}; probe=${probe:-/}
  done
}

guides=() locations=() contents=() paths=() missing=()
for input in "${inputs[@]}"; do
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
      if [ "$trace" -eq 1 ]; then printf 'Trying: %s\n' "$candidate"; fi
      if [ -f "$candidate" ] && [ -r "$candidate" ]; then
        if content=$(cat -- "$candidate" 2>/dev/null && printf '\001'); then content=${content%?}; found=$candidate; location=${candidate#"${owner%/}/.dev-notes/dev-guides/"}; break; fi
        if [ "$trace" -eq 1 ]; then printf 'Unable to read: %s\n' "$candidate"; fi
      elif [ "$trace" -eq 1 ]; then
        if [ -e "$candidate" ]; then printf 'Unavailable or unreadable: %s\n' "$candidate"; else trace_access_issue "$candidate"; fi
      fi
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
    match=${#guides[@]}; guides[$match]=$found; locations[$match]=$location; contents[$match]=$content; paths[$match]=$input
  else
    paths[$match]=${paths[$match]}$'\n'$input
  fi
done
for ((i=0; i<${#guides[@]}; i++)); do
  printf 'Guide location: %s\n' "${locations[$i]}"
  if [ "$verbose" -eq 1 ]; then printf 'Absolute guide location: %s\n' "${guides[$i]}"; fi
  printf 'For Paths:\n%s\nContent:\n%s\n' "${paths[$i]}" "${contents[$i]}"
done
for input in "${missing[@]}"; do printf 'No guide: %s\n' "$input"; done
exit 0
