#!/usr/bin/env bash
# Probe: syntax-check every .c under a benchmark's old src dir with given flags.
# Usage (in container): probe_bench.sh <srcdir> <flags...>
# Prints failing files with first error line, and a count.
src=$1; shift
cd "$src" || exit 2
find . -name '*.c' ! -name '*.c.c' | sort | xargs -P8 -I{} sh -c 'out=$(clang -fsyntax-only -w '"$*"' {} 2>&1); [ $? -eq 0 ] && echo "OK {}" || { echo "FAIL {}"; echo "$out" | grep -m1 "error" | sed "s/^/    /"; }' | sort | awk '/^OK/{ok++;next}{print} END{print "ok:",ok+0}'
