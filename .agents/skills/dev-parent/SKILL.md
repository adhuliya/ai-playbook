---
name: dev-parent
description: Create and manage exclusive or aggregate parent repositories and their Git submodules; use when initializing, adding, updating, removing, listing, checking, or repairing a parent.
---

# dev-parent

Use the current Git repository root as the parent root. Parent workspaces are clones, forks, or branches of the playbook; this skill creates the parent-specific layer and manages its children. Do not add parent files to a project child repository.

This is the sole skill for parent and child management: parent markers, child membership, feature worksets, branch coordination, validation, and repair. Other skills may select an activity home from a valid parent layout, but must not duplicate these commands or repair flows.

## Parent marker and version gate

A module-enabled parent has `playbook/parent/PARENT.md`. Its v1 fields are shown in [`templates/PARENT.md`](templates/PARENT.md): one `dev-parent` version row and one `kind` row (`exclusive` or `aggregate`). `.gitmodules` is the only child-membership list. Keep child paths under `modules/<name>` and do not copy child names into `PARENT.md`.

Before any normal command reads parent structure, inspect the `dev-parent` row in the first 16 lines of `playbook/parent/PARENT.md`. Require exactly one row with version `1`. A missing, malformed, duplicate, or unsupported row blocks the normal command; prompt for the exact `fix-parent` command. A legacy root `PARENT.md` also blocks normal commands and requires `fix-parent`. Do not inspect `.gitmodules` or child contents before this gate. `init-parent` is allowed only when neither marker path exists. `fix-parent` is the only command that handles the legacy location or an invalid marker. A marker newer than this skill must not be downgraded.

For a read-only structural check, run this skill's `scripts/check_parent.py` with the parent root as `--root`. Resolve the script from the installed skill directory; do not assume the parent repository contains a local copy. It validates the marker, minimum folders, and `.gitmodules` paths; for initialized children in an aggregate, it reads the child's marker without writing there.

## Parent kinds

- **Exclusive:** `modules/<name>` is the project's Git repository. The exclusive parent owns that project's notes and guides, including when the project repo has none.
- **Aggregate:** each `modules/<name>` is an exclusive parent. The project repository stays nested inside that exclusive parent. Aggregate parents do not create competing project notes or guides.

A branch's ordinary Git history determines which `.gitmodules` entries and submodule commit pointers it contains. Do not build a second project registry or add per-project orchestration.

## Commands

Read only the selected command card and its named `Reads:` files:

- `init-parent` — [`commands/init-parent.md`](commands/init-parent.md)
- `add-child` — [`commands/add-child.md`](commands/add-child.md)
- `update-child` — [`commands/update-child.md`](commands/update-child.md)
- `remove-child` — [`commands/remove-child.md`](commands/remove-child.md)
- `list-children` — [`commands/list-children.md`](commands/list-children.md)
- `check-parent` — [`commands/check-parent.md`](commands/check-parent.md)
- `fix-parent` — [`commands/fix-parent.md`](commands/fix-parent.md)
- `start-feature` — [`commands/start-feature.md`](commands/start-feature.md)
- `verify-feature` — [`commands/verify-feature.md`](commands/verify-feature.md)
- `update-membership` — [`commands/update-membership.md`](commands/update-membership.md)
- `integrate-feature` — [`commands/integrate-feature.md`](commands/integrate-feature.md)

`fix-parent` is never automatic. It writes only in the current parent. Inspect child repositories read-only and offer a separate child-scoped repair when needed.
