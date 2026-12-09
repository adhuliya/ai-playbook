# Record contracts

Shapes: [`templates.md`](../templates.md).

## `learning.md`

Shared overall definition only. Title + metadata table in first ~10 lines.
Required rows: `mode`, `slug`, `level`, `notes`. **No** global `status`.
Mode: `topic-doc` | `tutor-me` (last confirmed focus; default proposal
`topic-doc`).

Required sections (order): Goal, Foundations, References. Optional: Project Lab
(after Goal). `# Foundations` near-fixed after tutor planning. Pointers to
`doc.md` / `tutor.md` may live under References.

## `doc.md`

Topic-doc track. Create on first `topic-doc` confirm. Metadata: `status`
(`Idle` | `Active` | `Paused`), `path`, `formats`, `next`. `# Registry` holds
Topic Docs rows (slug|title|status|ties-to|last updated) in `topics.list` order
once `docs/` exists. Optional `# Notes`.

## `tutor.md`

Tutor-me track. Create on first `tutor-me` confirm. Metadata: `status`
(`Planning` | `Approved` | `Active` | `Maintaining` | `Paused`), `next`.
Required sections (order): Curriculum, Milestones, Mastery, Mental Models, Next
Steps. Optional `# Notes`.

## `journal.md`

Append-only, **dated**, concise. One short heading per session/quiz/review/
topic-doc change / pause. Shared across tracks; note which track when relevant.

## `notes.md`

Optional scratch; not load-bearing for handoff. Absolute lab paths live here.

## Artifacts

Under `knowledge/artifacts/`: resources/, topic-research/, sessions/, quizzes/.
Keep learner answers verbatim.

## Portability

`learning.md` + present track files + `journal.md` are the handoff core. Read
`conventions.md` when present before changing docs/tutorials. Repo-relative
paths; verifiable evidence.

## Soft sync

Tracks are independent. Carry items doc↔tutor only when the learner asks. Do
not auto-offer sync, auto-rewrite the other track, or require ties-to.

## Update cadence

Update shared/track files at checkpoints (after session/quiz/review, mastery
change, curriculum change, topic-doc mutate, before pause). One dated journal
entry per such event. Sync the **current** track before `pause-work` or handoff.

## List / details

- **List:** table from `learning.md` first ~10 lines (slug/level/mode/notes) plus
  compact `doc` / `tutor` status when those files exist (`—` if not). Prefer `rg`.
- **Details (no resume):** full path + first ~20 lines of `learning.md`, plus
  track status lines if present; stop.
