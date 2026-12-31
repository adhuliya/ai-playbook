# Layout

Tree and artifact names: `shapes/layout.md`. Slugs are
kebab-case and top-level only; siblings sit side by side. On an ambiguous
slug, list the matches and ask.

Commit the resolved activity home’s `activities/` records, including useful `artifacts/` copies,
`artifacts/.gitignore`, and the reserved `verify-plan/`, `review/`,
`comments/`, `fix/`, and `bg/` records, but not `inflight.md` or
`sub-agents-log.txt` (scratch; listed in that `.gitignore`). The agent
does not `git add` or commit unless asked. Huge generated trees stay out
of the repo. A gitignored `.dev-notes/` is valid.

**Artifacts gitignore.** Keep `artifacts/.gitignore` so scratch and
regenerable build junk stay untracked. Seed the standard body from
`shapes/layout.md` when the activity is created (`create`,
`capture-work`, `create-sibling`), on `make-full` or `import-activity`
when the file is missing, and during explicit migration when missing. Do not
rewrite a customized existing file. Append a pattern when this activity
creates new regenerable junk. Do not ignore by default the reserved
pipeline dirs or resume-needed packets, reports, guides, notes, or cited
copies. A very bulky resume-useful tree stays tracked unless it is also
regenerable; then ask once before appending a pattern.

Status tokens (exact): `Planning` | `Approved` | `Active` | `Paused` |
`Blocked` | `Complete`. Preferred lifecycle: `Planning → Approved → Active →
Complete`, with optional `Paused` / `Blocked`. Never `Complete` → `Active`.
