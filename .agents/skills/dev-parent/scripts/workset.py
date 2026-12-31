#!/usr/bin/env python3
"""Inspect and validate aggregate feature worksets."""
from __future__ import annotations

import argparse
from datetime import datetime
import hashlib
import json
import os
import re
import stat
import subprocess
import sys
import tempfile
from pathlib import Path, PurePosixPath

from check_parent import child_entries, git_root, parent_kind, valid_branch

SCHEMA_VERSION = 1
WORKSET_FENCE = re.compile(r"(?s)```json\s*\n(.*?)\n```")


def run_git(root: Path, *args: str, check: bool = True) -> str:
    result = subprocess.run(
        ["git", "-C", str(root), *args], text=True, capture_output=True,
    )
    if check and result.returncode:
        raise ValueError(result.stderr.strip() or f"git {' '.join(args)} failed")
    return result.stdout.strip()


def workset_filename(branch: str) -> str:
    readable = re.sub(r"[^A-Za-z0-9._-]+", "-", branch).strip(".-_").lower()
    readable = readable[:56] or "branch"
    digest = hashlib.sha256(branch.encode("utf-8")).hexdigest()[:12]
    return f"{readable}-{digest}.md"


def require_aggregate(root: Path) -> None:
    root = root.resolve()
    if git_root(root) != root:
        raise ValueError(f"not a Git repository root: {root}")
    kind, error = parent_kind(root)
    if error:
        raise ValueError(error)
    if kind != "aggregate":
        raise ValueError(f"feature worksets require an aggregate parent; found {kind!r}")


def discover(root: Path) -> list[dict[str, object]]:
    root = root.resolve()
    require_aggregate(root)
    results: list[dict[str, object]] = [{
        "path": ".", "role": "aggregate", "initialized": True,
        "branch_declaration": None,
    }]

    def descend(parent_root: Path, parent_rel: PurePosixPath, kind: str) -> None:
        entries, error = child_entries(parent_root)
        if error:
            raise ValueError(f"{parent_rel}: {error}")
        for _, child_path, branches in entries:
            parts = PurePosixPath(child_path)
            if len(parts.parts) != 2 or parts.parts[0] != "modules" or parts.is_absolute() or ".." in parts.parts:
                raise ValueError(f"child path must be modules/<name>: {child_path}")
            if len(branches) != 1 or not valid_branch(parent_root, branches[0]):
                raise ValueError(f"child {child_path} requires one valid submodule default-branch declaration")
            child_rel = PurePosixPath(child_path) if str(parent_rel) == "." else parent_rel / child_path
            child_root = parent_root / child_path
            initialized = child_root.is_dir() and git_root(child_root) == child_root.resolve()
            role = "exclusive-parent" if kind == "aggregate" else "project"
            results.append({
                "path": str(child_rel), "role": role, "initialized": initialized,
                "branch_declaration": branches[0] if len(branches) == 1 else None,
            })
            if kind == "aggregate" and initialized:
                child_kind, child_error = parent_kind(child_root)
                if child_error:
                    raise ValueError(f"{child_rel}: {child_error}")
                if child_kind != "exclusive":
                    raise ValueError(f"aggregate child {child_rel} must be an exclusive parent")
                descend(child_root, child_rel, child_kind)

    descend(root, PurePosixPath("."), "aggregate")
    return results


def read_workset(path: Path) -> tuple[str, dict[str, object]]:
    text = path.read_text(encoding="utf-8")
    matches = list(WORKSET_FENCE.finditer(text))
    if len(matches) != 1:
        raise ValueError(f"expected exactly one fenced JSON workset block; found {len(matches)}")
    try:
        data = json.loads(matches[0].group(1))
    except json.JSONDecodeError as exc:
        raise ValueError(f"invalid workset JSON: {exc}") from exc
    if not isinstance(data, dict):
        raise ValueError("workset JSON must be an object")
    return text, data


def validate_workset(data: dict[str, object], root: Path | None = None) -> None:
    if data.get("schema_version") != SCHEMA_VERSION:
        raise ValueError(f"unsupported workset schema: {data.get('schema_version')!r}")
    feature = data.get("feature")
    aggregate = data.get("aggregate")
    participants = data.get("participants")
    if not isinstance(feature, dict) or not feature.get("name") or not feature.get("description"):
        raise ValueError("workset feature requires a name and short description")
    if not isinstance(aggregate, dict):
        raise ValueError("workset aggregate identity is missing")
    for key in ("branch", "base_branch", "worktree_root", "git_common_dir", "head"):
        if not isinstance(aggregate.get(key), str) or not aggregate[key]:
            raise ValueError(f"workset aggregate.{key} is required")
    for key in ("branch", "base_branch"):
        if not valid_branch(Path(str(aggregate["worktree_root"])), str(aggregate[key])):
            raise ValueError(f"workset aggregate.{key} is not a valid branch name")
    if root is not None and Path(str(aggregate["worktree_root"])).resolve() != root.resolve():
        raise ValueError("workset belongs to a different aggregate worktree")
    if root is not None:
        require_aggregate(root)
        common_dir = Path(run_git(root, "rev-parse", "--git-common-dir"))
        if not common_dir.is_absolute():
            common_dir = (root / common_dir).resolve()
        if common_dir != Path(str(aggregate["git_common_dir"])).resolve():
            raise ValueError("workset belongs to a different aggregate Git directory")
    if not isinstance(participants, list) or not participants:
        raise ValueError("workset requires at least the aggregate participant")
    seen: set[str] = set()
    aggregate_count = 0
    for item in participants:
        if not isinstance(item, dict):
            raise ValueError("each participant must be an object")
        path = item.get("path")
        role = item.get("role")
        if not isinstance(path, str) or not path or path in seen:
            raise ValueError(f"participant path is missing or duplicated: {path!r}")
        seen.add(path)
        if role not in {"aggregate", "exclusive-parent", "project"}:
            raise ValueError(f"invalid participant role at {path}: {role!r}")
        if path == "." and role == "aggregate":
            aggregate_count += 1
        elif role == "aggregate":
            raise ValueError(f"aggregate role is only valid at path '.'; found {path}")
        else:
            parsed = PurePosixPath(path)
            if parsed.is_absolute() or ".." in parsed.parts or str(parsed) != path:
                raise ValueError(f"participant path must be normalized and aggregate-relative: {path}")
            if len(parsed.parts) % 2 or any(parsed.parts[i] != "modules" for i in range(0, len(parsed.parts), 2)):
                raise ValueError(f"participant path must follow nested modules/<name> layers: {path}")
        for key in ("branch", "base_branch"):
            if not isinstance(item.get(key), str) or not item[key]:
                raise ValueError(f"participant {path} requires {key}")
            if not valid_branch(Path(str(aggregate["worktree_root"])), str(item[key])):
                raise ValueError(f"participant {path} has invalid {key}")
        changes = item.get("changes")
        if not isinstance(changes, list) or not changes or any(x not in {"content", "gitlink"} for x in changes):
            raise ValueError(f"participant {path} requires changes from content/gitlink")
    if aggregate_count != 1:
        raise ValueError("workset requires exactly one aggregate participant at path '.'")
    if not isinstance(data.get("membership_changes", []), list):
        raise ValueError("membership_changes must be a list")
    for change in data.get("membership_changes", []):
        if not isinstance(change, dict):
            raise ValueError("each membership change must be an object")
        owner = change.get("owner_path")
        child = change.get("child_path")
        action = change.get("action")
        state = change.get("state")
        timestamp = change.get("timestamp")
        if not isinstance(owner, str) or (owner != "." and not valid_module_path(owner)):
            raise ValueError(f"invalid membership owner_path: {owner!r}")
        if not isinstance(child, str) or not valid_module_path(child) or len(PurePosixPath(child).parts) != 2:
            raise ValueError(f"membership child_path must be modules/<name>: {child!r}")
        if action not in {"add", "remove"}:
            raise ValueError(f"invalid membership action: {action!r}")
        if state not in {"proposed", "verified", "applied", "rejected"}:
            raise ValueError(f"invalid membership state: {state!r}")
        if not isinstance(timestamp, str):
            raise ValueError("membership timestamp is required")
        try:
            parsed_timestamp = datetime.fromisoformat(timestamp.replace("Z", "+00:00"))
        except ValueError as exc:
            raise ValueError(f"invalid membership timestamp: {timestamp!r}") from exc
        if parsed_timestamp.tzinfo is None or parsed_timestamp.utcoffset().total_seconds() != 0:
            raise ValueError("membership timestamp must use UTC")
        if action == "add":
            if not isinstance(change.get("url"), str) or not change["url"]:
                raise ValueError("membership add requires url")
            if not isinstance(change.get("default_branch"), str) or not valid_branch(root or Path.cwd(), change["default_branch"]):
                raise ValueError("membership add requires a valid default_branch")


def valid_module_path(value: str) -> bool:
    path = PurePosixPath(value)
    return (
        not path.is_absolute()
        and str(path) == value
        and ".." not in path.parts
        and len(path.parts) % 2 == 0
        and all(path.parts[index] == "modules" for index in range(0, len(path.parts), 2))
    )


def current_branch(root: Path) -> str | None:
    value = run_git(root, "symbolic-ref", "--quiet", "--short", "HEAD", check=False)
    return value or None


def pinned_child_commit(parent_root: Path, child_path: str) -> str | None:
    result = run_git(parent_root, "ls-tree", "HEAD", "--", child_path, check=False)
    if not result:
        return None
    metadata = result.split("\t", 1)[0].split()
    if len(metadata) != 3 or metadata[1] != "commit":
        return None
    return metadata[2]


def indexed_child_commit(parent_root: Path, child_path: str) -> str | None:
    result = run_git(parent_root, "ls-files", "--stage", "--", child_path, check=False)
    if not result:
        return None
    metadata = result.split("\t", 1)[0].split()
    if len(metadata) != 3 or metadata[0] != "160000" or metadata[2] != "0":
        return None
    return metadata[1]


def declared_child_branch(parent_root: Path, child_path: str) -> str | None:
    entries, error = child_entries(parent_root)
    if error:
        raise ValueError(error)
    for _, path, branches in entries:
        if path == child_path:
            return branches[0] if len(branches) == 1 else None
    return None


def child_url(parent_root: Path, child_path: str) -> str | None:
    config = parent_root / ".gitmodules"
    if not config.is_file():
        return None
    result = subprocess.run(
        ["git", "config", "--file", str(config), "--get-regexp", r"^submodule\..*\.url$"],
        text=True, capture_output=True,
    )
    if result.returncode not in {0, 1}:
        raise ValueError(result.stderr.strip() or "could not read .gitmodules URLs")
    urls: dict[str, str] = {}
    for line in result.stdout.splitlines():
        key, _, value = line.partition(" ")
        if key.startswith("submodule.") and key.endswith(".url"):
            urls[key[len("submodule."):-len(".url")]] = value
    entries, error = child_entries(parent_root)
    if error:
        raise ValueError(error)
    for name, path, _ in entries:
        if path == child_path:
            return urls.get(name)
    return None


def membership_status(data: dict[str, object], root: Path) -> list[dict[str, object]]:
    changes = data.get("membership_changes", [])
    assert isinstance(changes, list)
    latest: dict[tuple[str, str], int] = {}
    for index, change in enumerate(changes):
        assert isinstance(change, dict)
        latest[(str(change["owner_path"]), str(change["child_path"]))] = index
    results: list[dict[str, object]] = []
    for index, change in enumerate(changes):
        assert isinstance(change, dict)
        owner_rel = str(change["owner_path"])
        owner = root if owner_rel == "." else root / PurePosixPath(owner_rel)
        if not owner.is_dir() or git_root(owner) != owner.resolve():
            raise ValueError(f"membership owner is not an initialized repository: {owner_rel}")
        child_path = str(change["child_path"])
        entries, error = child_entries(owner)
        if error:
            raise ValueError(f"{owner_rel}: {error}")
        matches = [(name, path, branches) for name, path, branches in entries if path == child_path]
        config_present = bool(matches)
        url = child_url(owner, child_path) if config_present else None
        pinned = pinned_child_commit(owner, child_path)
        indexed = indexed_child_commit(owner, child_path)
        worktree_exists = (owner / child_path).exists()
        action = str(change["action"])
        state = str(change["state"])
        superseded = latest[(owner_rel, child_path)] != index
        if superseded or state == "rejected":
            matches_target = None
        elif state == "applied":
            matches_target = config_present and indexed is not None if action == "add" else not config_present and indexed is None
        else:
            matches_target = (not config_present and indexed is None and not worktree_exists) if action == "add" else config_present and indexed is not None
        results.append({
            "owner_path": owner_rel,
            "child_path": child_path,
            "action": action,
            "state": state,
            "configured": config_present,
            "url": url,
            "head_gitlink": pinned,
            "index_gitlink": indexed,
            "worktree_path_present": worktree_exists,
            "matches_state": matches_target,
            "superseded": superseded,
        })
    return results


def branch_state(repo: Path, branch: str, remote_names: list[str], remote_refs: set[str]) -> dict[str, object]:
    local_exists = subprocess.run(
        ["git", "-C", str(repo), "show-ref", "--verify", "--quiet", f"refs/heads/{branch}"],
        text=True, capture_output=True,
    ).returncode == 0
    remote_matches = [f"{name}/{branch}" for name in remote_names if f"{name}/{branch}" in remote_refs]
    comparisons = []
    if local_exists:
        for remote_ref in remote_matches:
            result = subprocess.run(
                ["git", "-C", str(repo), "rev-list", "--left-right", "--count",
                 f"refs/remotes/{remote_ref}...refs/heads/{branch}"],
                text=True, capture_output=True,
            )
            if result.returncode == 0:
                counts = result.stdout.split()
                if len(counts) == 2:
                    behind, ahead = map(int, counts)
                    comparisons.append({
                        "remote_ref": remote_ref,
                        "ahead": ahead,
                        "behind": behind,
                        "diverged": ahead > 0 and behind > 0,
                    })
    remote_checks = []
    for name in remote_names:
        try:
            result = subprocess.run(
                ["git", "-C", str(repo), "ls-remote", "--heads", name, f"refs/heads/{branch}"],
                text=True, capture_output=True, timeout=15,
                env={**os.environ, "GIT_TERMINAL_PROMPT": "0"},
            )
            exists = bool(result.stdout.strip()) if result.returncode == 0 else None
            error = result.stderr.strip() if result.returncode else None
        except subprocess.TimeoutExpired:
            exists = None
            error = "remote lookup timed out"
        remote_checks.append({
            "remote": name,
            "branch_exists": exists,
            "error": error,
        })
    return {
        "local_exists": local_exists,
        "known_remote_refs": remote_matches,
        "comparisons": comparisons,
        "remote_checks": remote_checks,
    }


def observe(data: dict[str, object], root: Path) -> dict[str, object]:
    participants = data["participants"]
    assert isinstance(participants, list)
    observations: dict[str, object] = {}
    for participant in participants:
        assert isinstance(participant, dict)
        rel = str(participant["path"])
        repo = root if rel == "." else root / PurePosixPath(rel)
        if not repo.is_dir() or git_root(repo) != repo.resolve():
            observations[rel] = {"initialized": False}
            continue
        intended = str(participant["branch"])
        remotes = set(run_git(repo, "for-each-ref", "--format=%(refname:short)", "refs/remotes").splitlines())
        remote_names = run_git(repo, "remote").splitlines()
        intended_state = branch_state(repo, intended, remote_names, remotes)
        base_state = branch_state(repo, str(participant["base_branch"]), remote_names, remotes)
        parent_pinned = None
        declared = None
        if rel != ".":
            rel_path = PurePosixPath(rel)
            owner_rel = PurePosixPath(*rel_path.parts[:-2]) if len(rel_path.parts) > 2 else PurePosixPath(".")
            owner = root if str(owner_rel) == "." else root / owner_rel
            child_path = str(PurePosixPath(*rel_path.parts[-2:]))
            parent_pinned = pinned_child_commit(owner, child_path) if owner.is_dir() else None
            declared = declared_child_branch(owner, child_path) if owner.is_dir() else None
        checked_out = current_branch(repo)
        upstream = run_git(repo, "rev-parse", "--abbrev-ref", "@{upstream}", check=False) or None
        current_comparison = None
        if upstream:
            result = subprocess.run(
                ["git", "-C", str(repo), "rev-list", "--left-right", "--count", f"{upstream}...HEAD"],
                text=True, capture_output=True,
            )
            if result.returncode == 0:
                counts = result.stdout.split()
                if len(counts) == 2:
                    behind, ahead = map(int, counts)
                    current_comparison = {
                        "ahead": ahead,
                        "behind": behind,
                        "diverged": ahead > 0 and behind > 0,
                    }
        observations[rel] = {
            "initialized": True,
            "current_branch": checked_out,
            "current_upstream": upstream,
            "current_comparison": current_comparison,
            "head": run_git(repo, "rev-parse", "HEAD"),
            "dirty": bool(run_git(repo, "status", "--porcelain")),
            "intended_branch": intended_state,
            "base_branch": base_state,
            "declared_base_branch": declared,
            "parent_pinned_commit": parent_pinned,
        }
    return observations


def replace_json_block(text: str, data: dict[str, object]) -> str:
    match = WORKSET_FENCE.search(text)
    if match is None:
        raise ValueError("workset JSON block disappeared")
    rendered = "```json\n" + json.dumps(data, indent=2, ensure_ascii=False) + "\n```"
    return text[:match.start()] + rendered + text[match.end():]


def validate_filename(path: Path, data: dict[str, object]) -> None:
    aggregate = data.get("aggregate")
    if not isinstance(aggregate, dict):
        raise ValueError("workset aggregate identity is missing")
    branch = aggregate.get("branch")
    if not isinstance(branch, str) or path.name != workset_filename(branch):
        raise ValueError("workset filename does not match its aggregate branch")


def atomic_write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    mode = stat.S_IMODE(path.stat().st_mode) if path.exists() else 0o644
    fd, temporary = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        os.chmod(temporary, mode)
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            stream.write(text)
        os.replace(temporary, path)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)

    path_parser = sub.add_parser("path", help="print the deterministic workset path for a branch")
    path_parser.add_argument("--root", type=Path, required=True)
    path_parser.add_argument("--branch", required=True)

    discover_parser = sub.add_parser("discover", help="list nested participants in an aggregate")
    discover_parser.add_argument("--root", type=Path, required=True)

    validate_parser = sub.add_parser("validate", help="validate one workset")
    validate_parser.add_argument("file", type=Path)
    validate_parser.add_argument("--root", type=Path)

    refresh_parser = sub.add_parser("refresh", help="refresh observed Git state in one workset")
    refresh_parser.add_argument("file", type=Path)
    refresh_parser.add_argument("--root", type=Path)

    membership_parser = sub.add_parser("membership-status", help="compare membership proposals with .gitmodules and gitlinks")
    membership_parser.add_argument("file", type=Path)
    membership_parser.add_argument("--root", type=Path)

    args = parser.parse_args()
    try:
        if args.command == "path":
            root = args.root.resolve()
            require_aggregate(root)
            if not valid_branch(root, args.branch):
                raise ValueError(f"invalid aggregate branch name: {args.branch!r}")
            print(root / ".dev-notes" / "branches" / workset_filename(args.branch))
        elif args.command == "discover":
            print(json.dumps(discover(args.root), indent=2))
        elif args.command == "validate":
            text, data = read_workset(args.file)
            del text
            validate_filename(args.file, data)
            root = args.root.resolve() if args.root else None
            if root is None:
                aggregate = data.get("aggregate")
                root = Path(str(aggregate.get("worktree_root"))) if isinstance(aggregate, dict) else None
            validate_workset(data, root)
            print("OK: workset is valid")
        elif args.command == "refresh":
            text, data = read_workset(args.file)
            validate_filename(args.file, data)
            aggregate = data.get("aggregate")
            if not isinstance(aggregate, dict):
                raise ValueError("workset aggregate identity is missing")
            root = args.root.resolve() if args.root else Path(str(aggregate.get("worktree_root"))).resolve()
            validate_workset(data, root)
            data["observed"] = observe(data, root)
            atomic_write(args.file, replace_json_block(text, data))
            print(f"Refreshed observed state in {args.file}")
        else:
            _, data = read_workset(args.file)
            validate_filename(args.file, data)
            aggregate = data.get("aggregate")
            if not isinstance(aggregate, dict):
                raise ValueError("workset aggregate identity is missing")
            root = args.root.resolve() if args.root else Path(str(aggregate["worktree_root"])).resolve()
            validate_workset(data, root)
            print(json.dumps(membership_status(data, root), indent=2))
    except (OSError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
