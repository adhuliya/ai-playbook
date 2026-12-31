#!/usr/bin/env python3
"""Read-only structural check for a dev-parent v1 workspace."""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path, PurePosixPath

VERSION = 1


def git_root(path: Path) -> Path | None:
    result = subprocess.run(
        ["git", "-C", str(path), "rev-parse", "--show-toplevel"],
        text=True, capture_output=True,
    )
    if result.returncode:
        return None
    return Path(result.stdout.strip()).resolve()


def table_value(path: Path, key: str, *, limit: int = 16) -> tuple[str | None, str | None]:
    if not path.is_file():
        return None, f"missing {path.name}"
    rows: list[str] = []
    for line in path.read_text(encoding="utf-8").splitlines()[:limit]:
        match = re.match(r"^\|\s*" + re.escape(key) + r"\s*\|\s*([^|]*?)\s*\|\s*$", line)
        if match:
            rows.append(match.group(1).strip())
    if len(rows) != 1:
        return None, f"expected exactly one {key!r} row in the first {limit} lines; found {len(rows)}"
    return rows[0], None


def parent_kind(path: Path) -> tuple[str | None, str | None]:
    marker = path / "playbook" / "parent" / "PARENT.md"
    version, error = table_value(marker, "dev-parent")
    if error:
        return None, error
    if version != str(VERSION):
        return None, f"unsupported dev-parent version {version!r}; expected {VERSION}"
    kind, error = table_value(marker, "kind")
    if error:
        return None, error
    if kind not in {"exclusive", "aggregate"}:
        return None, f"invalid parent kind {kind!r}; expected exclusive or aggregate"
    return kind, None


def child_paths(root: Path) -> tuple[list[str], str | None]:
    config = root / ".gitmodules"
    if not config.exists():
        return [], None
    result = subprocess.run(
        ["git", "config", "--file", str(config), "--get-regexp", r"^submodule\..*\.path$"],
        text=True, capture_output=True,
    )
    if result.returncode == 1 and not result.stdout.strip():
        return [], None
    if result.returncode:
        return [], result.stderr.strip() or "could not read .gitmodules"
    paths = []
    for line in result.stdout.splitlines():
        pieces = line.split(None, 1)
        if len(pieces) != 2:
            return [], f"malformed .gitmodules path row: {line}"
        paths.append(pieces[1])
    return paths, None


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path.cwd(), help="parent root (default: current directory)")
    args = parser.parse_args()
    root = args.root.resolve()
    errors: list[str] = []
    warnings: list[str] = []

    top = git_root(root)
    if top is None:
        print(f"ERROR: not inside a Git repository: {root}")
        return 1
    if top != root:
        print(f"ERROR: run from the repository root: {top}")
        return 1
    kind, error = parent_kind(root)
    if error:
        print(f"ERROR: {error}")
        return 1
    assert kind is not None
    for name in (".dev-notes", "modules"):
        if not (root / name).is_dir():
            errors.append(f"missing required directory {name}/")

    paths, error = child_paths(root)
    if error:
        errors.append(error)
    seen: set[str] = set()
    for value in paths:
        rel = PurePosixPath(value)
        if len(rel.parts) != 2 or rel.parts[0] != "modules" or rel.is_absolute() or ".." in rel.parts:
            errors.append(f"child path must be modules/<name>: {value}")
            continue
        if value in seen:
            errors.append(f"duplicate child path: {value}")
            continue
        seen.add(value)
        child = root / value
        if not child.is_dir() or git_root(child) != child.resolve():
            warnings.append(f"uninitialized child: {value}")
            continue
        if kind == "aggregate":
            child_kind, child_error = parent_kind(child)
            if child_error:
                errors.append(f"aggregate child {value}: {child_error}")
            elif child_kind != "exclusive":
                errors.append(f"aggregate child {value} has kind {child_kind!r}; expected 'exclusive'")

    print(f"Parent: {root} ({kind}, dev-parent v{VERSION})")
    if paths:
        print(f"Children: {len(paths)} (.gitmodules)")
    else:
        print("Children: none (.gitmodules)")
    for warning in warnings:
        print(f"WARN: {warning}")
    for error in errors:
        print(f"ERROR: {error}")
    if errors:
        return 1
    print("OK: parent layout is valid")
    return 0


if __name__ == "__main__":
    sys.exit(main())
