# Migrate workon records to version 2

Run only from the migration branch of `fix-activity`. Inspect old metadata here. For a combined `agent-activity.md` record with version 1, 0, or no version, try the split preview first. If the record predates that layout, normalize the applicable legacy cases below and retry. Report missing, ambiguous, or unsupported records.

An inflight pipeline must be settled before migrating. If the prior skill is available, finish there. Otherwise ask the user to abandon after its agents have stopped. Restore comment snapshots for a comment pipeline, then clear its inflight marker. Preserve status and checked work. Resume migration only on a new `fix-activity`.

Run `python3 .agents/skills/dev-workon/scripts/migrate.py <activity-directory>` for a read-only preview. Resolve reported blockers without cutting meaning. If a cap cannot be met using existing facts, ask the user to resolve scope or split the work. Repeat with `--apply` after a successful preview. The script keeps the original records under `artifacts/workon-v1/`. Migrated RD files without trace fields remain valid; add fields when next updating them. Verify the new header and name the keyword to retry.

## Normalize historical records to version 1

Apply only the relevant cases. Read older record policies as needed. Preserve status, checked milestones, and journal history. If destinations conflict or a required field is unresolved, stop before stamping the version.

**Record filenames.** Do this before the other fixes. `git mv` when the
file is tracked. If the new path already exists, do not overwrite; tell
the user.

| Old name | New name |
|---|---|
| `activity.md` | `agent-activity.md` |
| `journal.md` | `agent-journal.md` |
| `plan-outline.md` | `spec-plan-outline.md` |
| `requirement-def.md` | `spec-req-def.md` |
| `design.md` | `spec-design.md` |
| `design-choices.md` | `spec-design-choices.md` |
| `spec-design-choice.md` | `spec-design-choices.md` |
| `guide-for-users.md` (activity root) | `artifacts/guide-for-users.md` |

Replace those filename tokens in markdown under the slug, including the
journal and `artifacts/`. Longest token first. A `design-choices.md`
match inside `spec-design-choices.md` stays. Do not change
`detailed-design.md` or a name that is already new. Do not rewrite
sentences, regenerate sections, or renumber. When `kind` is missing, add
`kind | full`. That row is the only new text.

**Current-layout renames and moves:**

- `user-guide.md`: rename to `artifacts/guide-for-users.md` (`git mv` if tracked).
- Numbered milestones: in `# Milestones`, rewrite `<n>. [ ] <text>` as
  `- [ ] M<n>: <text>` and `<n>. removed: <why>` as `- M<n>: removed: <why>`.
  Keep the checked state. Update milestone citations in `agent-activity.md` and
  `reviews.md` (`milestone 3` → `M3`). Leave old `artifacts/bg/milestone-<n>/`
  and `artifacts/review/milestone-<n>.md` for `delete-tmp-files`.
- `# References` in `agent-activity.md`: move each bullet to `references.md` in the
  **References** shape and number any bullet without a `REF<n>`. Remove the
  section from `agent-activity.md`. Keep `derived-from:` as the last entry.
- `synced` row: delete it. When `refs/workon/<slug>` exists, remove it with
  `git update-ref -d refs/workon/<slug>`.
- `spec-plan-outline.md` missing: the splitter can derive the plan from
  `# Current Plan` and `# Milestones`.
- `spec-design.md` missing: skip this when `kind`
  is `thin` (the gap pass creates the H1 only). Otherwise create it with the `# Design`
  H1. Migrate the body
  of `agent-activity.md`'s `# Current Design` section into its Current Design
  section. Synthesize Decisions as `### DD<n>:` blocks from
  `spec-design-choices.md` by level, each with `- cites:` set to the `DC` it
  comes from. Add an empty Test Plan (`TBD` lines per RD) and an empty
  Traceability section (`TBD` rows from RD). Then
  replace `# Current Design` in `agent-activity.md` with the one-line pointer
  `See \`spec-design.md\`.`. Show the new `spec-design.md` once.

**Older layouts:**

- Legacy `notes.md`: map each old `##` to the file whose H1 matches
  (Requirement Definition, Design Decisions, Conventions); the rest goes to
  `notes-by-user.md`. Promote `###` to `##`. Add an empty `## Setup, build,
  test and install notes` if missing. Delete `notes.md`.
- Legacy `user-notes.md`: rename to `notes-by-user.md` (`git mv` if
  tracked) and change the H1 `# User Notes` to `# Notes by User`. Keep the
  body.
- Legacy `requirements.md`: rename to `spec-req-def.md` (`git mv` if
  tracked). Keep the body.
- `spec-req-def.md` without a **Problem header**: draft one from
  `# Scope`, `# Goal`, and `.dev-notes/definition.md`. Show it once and ask
  the user to confirm or correct it.
- Entries or References bullets without **IDs**: number them in file
  order; rewrite title-based `replaces:` to IDs.
- Legacy IDs: rename `R<n>` → `RD<n>` (same number). Merge `UR<n>`,
  `SR<n>`, and `RRD<n>` cycles into one `RU<n>` sequence in file order.
  Update every reference in the scope files. Append the map as a
  **Renumber log**.
- Legacy `artifacts/self-review.md` and `artifacts/self-review/` are old
  review records. Do not apply them; `delete-tmp-files` lists them
  (default delete).

**Milestone reads and DD.** Run when `spec-design.md` Decisions has a `- DC`
bullet and no `### DD` heading, or when `stage` is `design` and a real
milestone (not `TBD (design stage)`, not `removed`, not `superseded`) has no `reads:` line.
Skip the `reads:` fill while `stage` is `requirements`.

1. In Decisions, replace each `- DC<nn>` bullet with the next `### DD<n>:
   <title>` in file order, a `- cites: DC<nn>` bullet, and the old line as
   the body. A summary bullet with no `DC` id becomes a `DD` with no
   `cites:` line. Leave a `TBD` Decisions section as `TBD`.
2. For each real design-stage milestone that lacks `reads:`, set the line
   from Traceability: every `RD` whose row has a case tagged with that `M`
   (`planned for`, `done by`, or `implemented by`). Do not add `DD` ids.
   When no row matches, write `reads: none`.
3. Tell the user which milestones have `reads:` and no `DD`.

Do not renumber in this pass. the current-version audit can renumber.

## Fill gaps after legacy conversions

- **Missing notes file:** create it with its H1 only. `spec-req-def.md`:
   `# Requirement Definition`. `spec-design-choices.md`: `# Design Decisions`.
   `conventions.md`: `# Conventions` plus the empty `## Setup, build, test and
   install notes`. `notes-by-user.md`: `# Notes by User`. `references.md`:
   `# References`. Missing `spec-design.md` is a legacy case (above), not a
   plain gap; do not create it here. When `kind` is `thin` and
   `spec-design.md` is missing, create the H1 only; do not run the legacy
   design migration.
- **Missing `artifacts/.gitignore`:** create `artifacts/` if needed and seed
   the standard body (**Artifacts gitignore**). Do not rewrite a file that
   already exists.
- **Missing row:** add its default. `continue`: `ask`. `kind`: `full` (tell the user once).
  `conventions`: `pending` when `kind` is `thin`; otherwise `ok` when the
  status is `Active`, `Paused`, `Blocked`, or `Complete`, else `pending`.
  `review-comments`: `off` when `Complete`, else `on`. `base-branch`: `main`
  (tell the user once). `stage`: `design`. A missing `status`, `slug`,
  `branch`, `ticket`, or `notes` row has no default; ask for it.

Confirm the required metadata and records for the kind and stage. Stamp the single `workon` row with `1` only after success. Report what changed and name the keyword to retry.
