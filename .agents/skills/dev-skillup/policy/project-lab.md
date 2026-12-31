# Project Lab policy

Optional codebase teaching. Bind a real project tree so lessons can navigate
files/symbols, use learning-relevant `dev-guide.md` files, and optionally patch
on a lesson branch with an oracle. Durable notes stay under the activity
`knowledge/`; guides live under the lab’s `.dev-notes/dev-guides/` ([`dev-guides`](../../dev-guides/SKILL.md)).

Natural language: attach / change / detach (no keyword). Full `replan-learning`
only if goals/foundations change because of the lab.

## When to bind

- **At create:** only if the learner mentions a repo/path.
- **Later:** attach or change in natural language.
- **Shared labs:** multiple learning slugs MAY record the same lab location.

## Binding kinds

| Kind | Meaning |
|---|---|
| `in-repo` | Exercises use the project as lab root/cwd. Records stay in the notes home. |
| `submodule` | Lab is (or will be) a git submodule of the notes-home at a **user-chosen** path. Ask; do not surprise-`git submodule add`. |
| `path` | External checkout. Portable clone recipe in `learning.md`; absolute path in `notes.md` only. |

## `# Project Lab` vs `notes.md`

In `learning.md`: `binding`, `remote`/clone recipe, `lab-path-rel`,
`relevant-paths` (seed; grow with curriculum), `branch-prefix` (default
`skillup/<slug>/`), `guide-spine` (`pending` | `accepted`), links to lab-maps.

**MUST NOT** put machine-absolute paths in `learning.md`.

## Relevant paths + `dev-guides`

- Seed minimal `relevant-paths` from the learning goal; grow with curriculum.
- Before heavy lab task for a new subtree: create/audit guide via `dev-guides`.
- **Guides:** sparse orientation only. **`knowledge/`:** mental models + thin
  lab-map breadcrumbs (session-grown).

## Guide spine gate

- Hard gate once per lab before first heavy lab exercise (or as part of
  `approve-plan` when Planning includes a lab): `guide-spine: accepted`.
- Later: soft-check factual staleness. Material guide redesign → `dev-guides` +
  grill — skillup MUST NOT silently redesign guides.
- If spine not ready: refuse `locate-and-explain` / `trace-path` /
  `patch-and-verify`; other non-lab work may continue.

## Lab exercise types

| Type | Role |
|---|---|
| `locate-and-explain` | Open named files/symbols; guided questions. |
| `trace-path` | Follow call/data flow across a small hop count. |
| `patch-and-verify` | Opt-in write on lesson branch; oracle check. |

**Soft cap:** at most one heavy lab task per ~20-minute `learn-session`.

**Navigation default:** deepest applicable `dev-guide.md`, then step tour.
Wide search only when stuck, on `review-progress`, or learner asks.

## Lesson branches

- Suggest `skillup/<slug>/<step-or-topic>` (or recorded `branch-prefix`).
- Record actual branch in session artifact and `# Next Steps`.
- Agent MUST ask once per session before `checkout -b` / switch unless learner
  already delegated branch handling this session.

## Oracles (`patch-and-verify`)

Declare success criterion; oracle `agent-review` | `diff-hint` | `test/build`;
runner `agent` | `learner` | `either` (default learner for heavy builds).
If `test/build` won't fit the time box, downgrade to `agent-review` and record
"build verification pending".

## Resume / detach

- Lab missing: non-lab learning continues; for lab work rebind / reclone / detach
  — never invent a path.
- Detach/change: update `# Project Lab` + journal. Material `relevant-paths`
  change clears `guide-spine: accepted` (re-accept after guide create/audit).
