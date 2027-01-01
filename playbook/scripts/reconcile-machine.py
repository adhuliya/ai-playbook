#!/usr/bin/env python3
"""Validate a machine profile and reconcile the sync-owned directory."""
import os
import shutil
import sys
from pathlib import Path

playbook, profile, owned = map(Path, sys.argv[1:])
owned = Path(os.path.abspath(owned))
files = {}


def fail(message):
    raise ValueError(message)


def add(source, destination):
    if destination in files and files[destination].read_bytes() != source.read_bytes():
        fail(f"conflicting sources for {destination}")
    files[destination] = source


def main():
    for number, line in enumerate(profile.read_text().splitlines(), 1):
        if not line or line.startswith('#'):
            continue
        row = line.split(':')
        if len(row) not in (2, 3) or not row[0] or not row[1]:
            fail(f"invalid profile row {number}")
        src, dst = row[:2]
        source, destination = playbook / src, Path(dst)
        if Path(src).is_absolute() or '..' in Path(src).parts or not destination.is_absolute() or '..' in destination.parts:
            fail(f"invalid paths in profile row {number}")
        if len(row) == 3 and (not row[2] or not Path(row[2]).is_absolute() or '..' in Path(row[2]).parts):
            fail(f"invalid host in profile row {number}")
        if not source.exists() or source.is_symlink():
            fail(f"missing or symlinked source: {source}")
        if destination == owned or owned in destination.parents:
            if source.is_file():
                add(source, destination)
            elif source.is_dir():
                for root, dirs, names in os.walk(source, followlinks=False):
                    if any((Path(root) / d).is_symlink() for d in dirs):
                        fail(f"symlinked source directory: {root}")
                    for name in names:
                        item = Path(root) / name
                        if item.is_symlink() or not item.is_file():
                            fail(f"unsupported source: {item}")
                        add(item, destination / item.relative_to(source))
            else:
                fail(f"unsupported source: {source}")
    if owned.is_symlink() or (owned.exists() and not owned.is_dir()):
        fail(f"owned path is not a directory: {owned}")
    if owned.exists():
        for root, dirs, names in os.walk(owned, topdown=True, followlinks=False):
            for name in dirs + names:
                item = Path(root) / name
                if item.is_symlink():
                    fail(f"symlink in owned directory: {item}")
    for target in files:
        if target == owned or any(parent in files for parent in target.parents):
            fail(f"file/directory conflict: {target}")
        if target.exists() and not target.is_file():
            fail(f"destination is not a file: {target}")
    owned.mkdir(parents=True, exist_ok=True)
    for target, source in files.items():
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.is_file() and target.read_bytes() == source.read_bytes():
            continue
        tmp = target.with_name(target.name + f'.sync-playbook.tmp.{os.getpid()}')
        try:
            shutil.copy2(source, tmp)
            os.replace(tmp, target)
        finally:
            tmp.unlink(missing_ok=True)
        print(f"synced: {target}")
    for root, dirs, names in os.walk(owned, topdown=False):
        for name in names:
            item = Path(root) / name
            if item not in files:
                item.unlink()
                print(f"removed: {item}")
        for name in dirs:
            item = Path(root) / name
            if not any(item.iterdir()):
                item.rmdir()


try:
    main()
except (OSError, ValueError) as exc:
    print(f"error: {exc}", file=sys.stderr)
    sys.exit(1)
