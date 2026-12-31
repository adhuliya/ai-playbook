# `check-parent`

Run the version gate first. Then run this skill's `scripts/check_parent.py` with the current parent root as `--root`; resolve the script from the installed skill directory, which may be user-level. Report errors and warnings as-is and explain the next command when there is a repairable issue. This check is read-only; it does not initialize submodules, repair files, or write inside children. If the marker is invalid, stop before the script and prompt `fix-parent`.
