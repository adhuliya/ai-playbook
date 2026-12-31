#!/bin/sh

if [ "$#" -ne 1 ]; then
    printf 'usage: %s <activity-directory>\n' "$0" >&2
    exit 2
fi

journal=$1/journal.md
if [ -f "$journal" ]; then
    tail -n 20 "$journal"
fi
