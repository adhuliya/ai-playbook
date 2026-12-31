# `traceability-matrix`

Status: any; requires a focused activity. Honor the version gate, query mode, and inflight stops. This command is independent: no other operation requires its output.

Read the activity's `rd/RD<n>.md` files and the DD and milestone files needed to resolve their references. Write or refresh `artifacts/traceability-matrix.md` as a derived, human-readable snapshot. Include the activity slug and `Last updated: YYYY-MM-DD` using the current local date. List every RD in a Markdown table with its requirement, related DD IDs, AC IDs and checks if present, and TC IDs with their milestone IDs and brief test scope. Link IDs to their source files with relative paths. Preserve the recorded relationships; do not infer relationships from a milestone's `reads:`. Mark absent or unresolved references as `not recorded` or `unresolved` rather than claiming no coverage. For legacy RD files without trace fields, show `not recorded`. If there are no requirements, state that explicitly. Do not edit source records, change status, journal, or update `.gitignore`.

Report the artifact path and any unresolved references. Re-running refreshes this generated snapshot; it does not run tests or establish that they pass.
