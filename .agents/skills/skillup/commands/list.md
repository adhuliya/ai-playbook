# list / details (natural language)

Mode: any. Read-only for details without resume.

Reads: policy/contracts.md, templates.md

- **List** activities: table from first ~10 lines of each `learning.md`
  (slug/level/mode/notes) plus compact `doc` / `tutor` status when those track
  files exist (`—` if not). Prefer `rg`. Recurse into `learning/`.
- **Details** (no resume): full path + first ~20 lines of `learning.md`, plus
  track status lines if present; stop.

Template: `templates.md` — List / Details output.
