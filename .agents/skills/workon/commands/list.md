# `list`

Status: n/a; read-only.

Reads: shapes/list.md

Read activity headers in bounded batches (first 16 lines per record). Include directories without a canonical record. Build the
table from the metadata rows and the H1 title. Skip `Complete` activities
unless the user asks for them (`list --all`). Show the table. Report directories with a missing or incompatible record by slug and prompt `fix-activity`. For their details, show only the path and version issue. For one
activity, follow **Details**.

**Details** (no resume): check the version before showing the full path plus the first ~20 lines of
`activity.md`, then stop.
