# .dev-notes/activities -- Dev-Guide

`workon` activity folders for a synced project. Top-level siblings only
(no `activities/<child>/`).

## Notes

- Catalog: `activities.md` — `rg '^## <slug>:'`; do not bulk-read.
- Activity `journal.md` lives at `<slug>/journal.md`.
- Per-activity notes: `agent-activity.md` holds the activity definition (first 11 lines), `# Problem`, `# Requirements` (`RD<n>`), and `# Plan Outline`. `spec-design-choices.md`, `conventions.md` (rules + Setup; `conventions-ok` gates `start-building`), `notes-by-user.md`. Lazy `reviews.md` (`RU<n>.<m>` review cycles). `references.md`, and optional `artifacts/guide-for-users.md` from `create-guide`. Entries use stable IDs (`RD<n>`, `DC<nn>`, `CONV<n>`, `REF<n>`). Next step: `help`; basics: `help intro`; command list: `help all`. Legacy `notes.md` / `user-notes.md` / `spec-req-def.md` / `spec-plan-outline.md` are repaired on first `workon` touch.
- Milestone evidence: unit tests per part, integration tests per boundary, e2e on the last milestone; extend existing tests when goals match.
- Reserved artifacts `verify-plan/` (`critic-negative.md`, `critic-positive.md`, `synthesis.md`; optional slices), `bg/`, `review/`, `comments/`, `fix/` are committable; deleted via `delete-tmp-files` (also run by `mark-completed`) after confirm.

## Artifacts

| Name | Description |
|------|-------------|
| `.dev-notes/activities/` | Per-activity working context |
| `.dev-notes/activities/activities.md` | High-level catalog (heading + short para per activity); create lazily via `workon` |
| `.dev-notes/activities/<slug>/artifacts/` | Context copies at the root; reserved `verify-plan/`, `bg/`, `review/`, `comments/`, `fix/` |
