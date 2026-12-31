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


def child_entries(root: Path) -> tuple[list[tuple[str, str, list[str]]], str | None]:
    config = root / ".gitmodules"
    if not config.exists():
        return [], None

    def rows(suffix: str) -> tuple[dict[str, list[str]], str | None]:
        result = subprocess.run(
            ["git", "config", "--file", str(config), "--get-regexp", rf"^submodule\..*\.{suffix}$"],
            text=True, capture_output=True,
        )
        if result.returncode == 1 and not result.stdout.strip():
            return {}, None
        if result.returncode:
            return {}, result.stderr.strip() or f"could not read .gitmodules {suffix} rows"
        values: dict[str, list[str]] = {}
        for line in result.stdout.splitlines():
            pieces = line.split(None, 1)
            if len(pieces) != 2 or not pieces[0].startswith("submodule.") or not pieces[0].endswith(f".{suffix}"):
                return {}, f"malformed .gitmodules {suffix} row: {line}"
            name = pieces[0][len("submodule."):-len(f".{suffix}")]
            values.setdefault(name, []).append(pieces[1])
        return values, None

    paths, error = rows("path")
    if error:
        return [], error
    branches, error = rows("branch")
    if error:
        return [], error
    entries: list[tuple[str, str, list[str]]] = []
    for name, values in paths.items():
        if len(values) != 1:
            return [], f"expected exactly one submodule.{name}.path declaration; found {len(values)}"
        entries.append((name, values[0], branches.get(name, [])))
    for name in branches.keys() - paths.keys():
        return [], f"submodule {name!r} declares a branch without a path"
    return entries, None


def valid_branch(root: Path, branch: str) -> bool:
    if not branch or branch == ".":
        return False
    result = subprocess.run(
        ["git", "check-ref-format", "--branch", branch],
        cwd=root, text=True, capture_output=True,
    )
    return result.returncode == 0


def inspect_children(root: Path, kind: str, errors: list[str], warnings: list[str]) -> None:
    entries, error = child_entries(root)
    if error:
        errors.append(error)
        return
    seen_paths: set[str] = set()
    for name, value, declared_branches in entries:
        rel = PurePosixPath(value)
        if len(rel.parts) != 2 or rel.parts[0] != "modules" or rel.is_absolute() or ".." in rel.parts:
            errors.append(f"child path must be modules/<name>: {value}")
            continue
        if value in seen_paths:
            errors.append(f"duplicate child path: {value}")
            continue
        seen_paths.add(value)
        if len(declared_branches) != 1:
            errors.append(f"expected exactly one submodule.{name}.branch declaration; found {len(declared_branches)}")
        elif not valid_branch(root, declared_branches[0]):
            errors.append(f"invalid submodule.{name}.branch declaration: {declared_branches[0]!r}")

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
            else:
                inspect_children(child, child_kind, errors, warnings)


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

    inspect_children(root, kind, errors, warnings)

    print(f"Parent: {root} ({kind}, dev-parent v{VERSION})")
    entries, _ = child_entries(root)
    if entries:
        print(f"Children: {len(entries)} (.gitmodules)")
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
