# `fix-parent`

This command runs only after the user types `fix-parent`.

1. Inspect marker paths and classify the issue. If only root `PARENT.md` exists and has exactly one v1 `dev-parent` row and one valid `kind` row in its first 16 lines, move it to `playbook/parent/PARENT.md` without changing its contents. If both marker paths exist, stop and show the conflict. If a marker's version is greater than `1`, stop and ask for a newer `dev-parent` skill; never downgrade it. If a marker has unknown content or a format with no documented migration, show the issue and stop rather than replacing it.
2. For a missing or malformed v1 row at the new path where `kind` is still clear, prepare a v1 manifest using the existing `kind`. If `kind` is missing or ambiguous, ask whether the parent is `exclusive` or `aggregate`.
3. Read the current parent's `.gitmodules` paths and inspect initialized children read-only. Do not change a child, its pointer, or `.gitmodules`. For an aggregate, report child markers that are missing, malformed, unsupported, or not `exclusive`; offer a separate `fix-parent` in that child repository.
4. Show the parent-only repair and apply it within this explicit `fix-parent` command. Create missing `playbook/parent/`, `.dev-notes/`, or `modules/` directories as needed; add `.gitkeep` in `.dev-notes/` or `modules/` when they would otherwise be empty. Do not remove or rewrite child entries.
5. Run `check-parent` and report the parent changes and any child issues left for separate work.

There is no earlier published v1 migration for legacy formats such as `EXCLUSIVE.md`. Report those files and ask for a design decision.
