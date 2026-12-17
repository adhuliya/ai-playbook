#!/usr/bin/env python3
"""Prepare or install a version 2 workon activity from a version 1 record."""

import argparse
from pathlib import Path
import re
import tempfile


LIMITS = {"spec-def.md": 400, "spec-design.md": 400, "agent-plan.md": 400,
          "conventions.md": 400, "notes-by-user.md": 400}
UNIT_LIMITS = {"rd": 150, "dd": 120, "dc": 120, "milestones": 200}
LEGACY = (
    "agent-activity.md", "agent-journal.md", "spec-req-def.md", "spec-design-choices.md",
    "spec-plan-outline.md", "spec-design.md", "reviews.md", "references.md",
)


def read(root, name):
    path = root / name
    return path.read_text(encoding="utf-8") if path.is_file() else ""


def entries(content, pattern):
    matches = list(re.finditer(pattern, content, re.MULTILINE))
    for index, match in enumerate(matches):
        end = matches[index + 1].start() if index + 1 < len(matches) else len(content)
        yield match, content[match.end():end].strip()


def new_metadata(header):
    rows = [line for line in header if line.startswith("|")][2:]
    fields = {}
    for line in rows:
        cells = line.split("|")
        if len(cells) != 4 or cells[1].strip() in fields:
            raise ValueError(f"Invalid or duplicate metadata row: {line}")
        fields[cells[1].strip()] = cells[2].strip()
    if fields.get("workon", "0") not in {"0", "1"}:
        raise ValueError(f"Unsupported combined record version: {fields['workon']}")
    required = {"status", "slug", "branch", "ticket", "notes"}
    missing = sorted(required - fields.keys())
    if missing:
        raise ValueError(f"Missing metadata: {', '.join(missing)}")
    valid_statuses = {"Planning", "Approved", "Active", "Paused", "Blocked", "Complete"}
    if fields["status"] not in valid_statuses:
        raise ValueError(f"Unknown status: {fields['status']}")
    if fields.get("kind", "full") not in {"thin", "full"}:
        raise ValueError("Kind must be thin or full")
    if fields.get("stage", "design") not in {"requirements", "design"}:
        raise ValueError("Stage must be requirements or design")
    defaults = {
        "kind": "full", "stage": "design", "continue": "ask", "base-branch": "main",
        "review-comments": "off" if fields["status"] == "Complete" else "on",
        "conventions": "ok" if fields.get("kind", "full") == "full"
        and fields["status"] in {"Active", "Paused", "Blocked", "Complete"} else "pending",
    }
    for name, value in defaults.items():
        fields.setdefault(name, value)
    fields.pop("synced", None)
    fields["workon"] = "2"
    order = ("workon", "status", "kind", "stage", "conventions", "review-comments",
             "continue", "slug", "branch", "base-branch", "ticket", "notes")
    rows = ["| Key | Value |", "|---|---|"]
    rows.extend(f"| {name} | {fields[name]} |" for name in order)
    return fields, rows


def sections(content, depth):
    return {
        match[1]: body
        for match, body in entries(content, rf"^{depth} ([^\n]+)$")
    }


def document(title, body):
    return f"# {title}\n\n{body.strip()}\n"


def split_entries(outputs, directory, content, pattern):
    for match, body in entries(content, pattern):
        name = f"{directory}/{match[1]}.md"
        if name in outputs:
            raise ValueError(f"Duplicate {match[1]}")
        outputs[name] = document(f"{match[1]}: {match[2]}", body)


def project(root):
    original = {name: read(root, name) for name in LEGACY}
    activity = original["agent-activity.md"]
    if read(root, "activity.md") or (root / "activity.md").exists():
        raise ValueError("activity.md already exists")
    if (root / "artifacts/inflight.md").exists():
        raise ValueError("Resolve the inflight pipeline before migrating")
    if not activity.startswith("# "):
        raise ValueError("A combined agent-activity.md is required")
    header = activity.splitlines()[:16]
    fields, metadata = new_metadata(header)

    act = sections(activity, "#")
    requirements = sections(original["spec-req-def.md"], "##")
    design = sections(original["spec-design.md"], "##")
    problem = next(
        ((title, body) for title, body in requirements.items() if title.startswith("Problem:")),
        ("Problem", ""),
    )
    goal = act.get("Goal", "")
    if not goal.strip():
        raise ValueError("Missing Goal")
    scope = act.get("Scope", "")
    definition = "\n\n".join(part for part in (
        problem[0].removeprefix("Problem: ").strip() if problem[1] else "",
        problem[1], goal if goal != problem[1] else "", scope,
    ) if part)
    mapping = design.get("Current Design", "")
    if not mapping and fields["stage"] == "design" and fields["kind"] == "full":
        raise ValueError("Full design-stage activity needs a Current Design map")
    if re.search(r"\b(?:DD|DC|RD)\d+\b", mapping):
        raise ValueError("Summarize Current Design in plain words without DD/DC/RD pointers")
    outputs = {
        "spec-def.md": document("Problem", definition),
        "spec-design.md": document("Design", mapping or "TBD (design stage)"),
        "journal.md": original["agent-journal.md"] or "# Journal\n",
    }
    patterns = (
        ("rd", "spec-req-def.md", r"^## (RD\d+):\s*([^\n]+)$"),
        ("dd", "spec-design.md", r"^### (DD\d+):\s*([^\n]+)$"),
        ("dc", "spec-design-choices.md", r"^## (DC\d+):\s*([^\n]+)$"),
        ("ref", "references.md", r"^- (REF\d+):\s*([^\n]+)$"),
        ("reviews", "reviews.md", r"^## (RU\d+):\s*([^\n]+)$"),
    )
    for directory, name, pattern in patterns:
        content = original[name]
        if directory == "dd":
            content = design.get("Decisions", "")
        if directory == "reviews":
            content = re.split(r"(?m)^## Renumber\b", content, maxsplit=1)[0]
        if directory == "ref":
            content = re.split(r"(?m)^- `?derived-from:", content, maxsplit=1)[0]
        split_entries(outputs, directory, content, pattern)

    current = "none"
    plan_lines = []
    milestones = re.compile(r"^- (?:\[([ xX])\] )?(M\d+):\s*([^\n]+)$", re.MULTILINE)
    for match, body in entries(act.get("Milestones", ""), milestones.pattern):
        mark, unit, title = match.groups()
        if title.startswith("TBD (design stage)"):
            continue
        state = "checked" if mark in ("x", "X") else "pending"
        if title.startswith(("removed:", "superseded:")):
            state = title.partition(":")[0]
        if current == "none" and state == "pending":
            current = unit
        reads = re.search(r"(?m)^\s*- reads:\s*([^\n]+)", body)
        if reads:
            body = body[:reads.start()] + body[reads.end():]
        trace = [
            row for row in design.get("Traceability", "").splitlines()
            if re.search(rf"\b{unit}\b", row)
        ]
        ids = reads[1] if reads else " ".join(
            entry for row in trace for entry in re.findall(r"\bRD\d+\b", row)
        )
        raw_labels = list(dict.fromkeys(re.findall(r"\b(?:RD|DD|REF)\d+\b", ids)))
        labels = [entry for entry in raw_labels
                  if f"{entry.lower().rstrip('0123456789')}/{entry}.md" in outputs]
        unresolved = set(raw_labels) - set(labels)
        if unresolved:
            raise ValueError(f"{unit} has unresolved reads: {', '.join(sorted(unresolved))}")
        destination = f"milestones/{unit}.md"
        if destination in outputs:
            raise ValueError(f"Duplicate {unit}")
        outputs[destination] = document(
            f"{unit}: {title}", f"status: {state}\nreads: {', '.join(labels) or 'none'}\n\n{body.strip()}"
        )
        plan_lines.append(f"- {unit}: {title}")

    if fields["stage"] == "design":
        outline = original["spec-plan-outline.md"].strip()
        plan = outline if outline else document(
            "Plan", "\n\n".join((act.get("Current Plan", ""), "\n".join(plan_lines)))
        )
        outputs["agent-plan.md"] = plan.rstrip() + "\n"
    next_step = next((line[3:] for line in act.get("Next Steps", "").splitlines()
                      if line.startswith("1. ")), "resume-work")
    outputs["activity.md"] = "\n".join((
        header[0], "", *metadata, "", f"Goal: {' '.join(goal.split())}",
        f"Current milestone: {current}", f"Next: {next_step}", "",
    ))
    return outputs, original


def install(root, outputs, originals):
    # Publish the new header only after installing all unit files.
    with tempfile.TemporaryDirectory(prefix=".workon-", dir=root) as temp:
        staging = Path(temp)
        for name, content in outputs.items():
            path = staging / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding="utf-8")
        archive = root / "artifacts/workon-v1"
        moved = []
        installed = []
        created_dirs = []
        try:
            if not archive.parent.exists():
                archive.parent.mkdir()
                created_dirs.append(archive.parent)
            archive.mkdir()
            created_dirs.append(archive)
            for name in originals:
                source = root / name
                if source.is_file():
                    source.rename(archive / name)
                    moved.append(name)
            ordered = [name for name in outputs if name != "activity.md"] + ["activity.md"]
            for name in ordered:
                destination = root / name
                if not destination.parent.exists():
                    destination.parent.mkdir()
                    created_dirs.append(destination.parent)
                if destination.exists() or destination.is_symlink():
                    raise ValueError(f"Destination appeared during migration: {name}")
                (staging / name).rename(destination)
                installed.append(destination)
        except BaseException:
            for path in reversed(installed):
                path.unlink()
            for name in reversed(moved):
                (archive / name).rename(root / name)
            for directory in reversed(created_dirs):
                directory.rmdir()
            raise


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("activity", type=Path)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    root = args.activity.resolve()
    try:
        outputs, originals = project(root)
        if (root / "artifacts/workon-v1").exists():
            raise ValueError("artifacts/workon-v1 already exists")
        conflicts = [
            name for name in outputs
            if (((root / name).exists() or (root / name).is_symlink()) and name not in originals)
            or (root / name).parent.is_symlink()
        ]
        if (root / "artifacts").is_symlink():
            raise ValueError("artifacts is a symbolic link")
        if conflicts:
            raise ValueError(f"Destination already exists: {', '.join(conflicts[:10])}")
        for name in ("conventions.md", "notes-by-user.md"):
            if not (root / name).is_file():
                raise ValueError(f"Missing {name}")
        counts = {name: len(content.split()) for name, content in outputs.items()}
        counts.update({name: len(read(root, name).split()) for name in ("conventions.md", "notes-by-user.md")})
        oversized = []
        for name, count in counts.items():
            cap = LIMITS.get(name, UNIT_LIMITS.get(name.split("/")[0]))
            if cap is not None and count > cap:
                oversized.append(f"{name} ({count} > {cap} words)")
        if oversized:
            raise ValueError(f"Shorten or split before migrating: {', '.join(oversized[:8])}"
                             f" ({len(oversized)} oversized)")
        if args.apply:
            install(root, outputs, originals)
        print(f"{'Migrated' if args.apply else 'Ready to migrate'} {root.name}: {len(outputs)} records")
    except (OSError, ValueError) as error:
        parser.exit(1, f"workon migration stopped: {error}\n")


if __name__ == "__main__":
    main()
