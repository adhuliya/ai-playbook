---
name: dev-skillup
description: >-
  Durable learning activity under the learning root (default
  .dev-notes/learning/<slug>/; override with skillup.dir.txt). Parallel tracks:
  topic-doc authors a multi-chapter reference under docs/ (doc.md; add/list/
  update/remove/reorder/rename-topic; dev-doc report+html); tutor-me runs graded
  practice (tutor.md; curriculum, learn-session, quiz-me, mastery). Ask mode,
  then load that pack; switch with topic-doc / tutor-me. Soft sync is user-driven.
  Optional Project Lab; Mental models + Learning principles; optional
  conventions.md. Use when authoring topic docs, tutoring/practice, reviewing
  progress, or issuing skillup keywords.
disable-model-invocation: true
---

# dev-skillup

Turns a subject into a durable, resumable learning activity organized around
**mental models**. One activity folder; **two parallel tracks** with separate
status and detail files:

| Mode | Keyword | Track file | Job |
|---|---|---|---|
| **topic-doc** (default proposal) | `topic-doc` | `doc.md` | Grow a readable multi-chapter reference under `docs/` |
| **tutor-me** | `tutor-me` | `tutor.md` | Graded practice: curriculum, sessions, quizzes, mastery |

`learning.md` holds only the shared definition (Goal / Foundations / References /
optional Project Lab). Soft sync between tracks is **user-driven** — the learner
says what crosses; the agent does not auto-couple them. Optional **Project Lab**
for codebase locate/trace/patch (mainly under `tutor-me`). Sibling of `workon`;
records are the deliverable — resumable months later.

## How to read this skill

`SKILL.md` is the only file the harness loads. Read the rest with the Read
tool. Skip a file already read this session while its text is still in context.
Never bulk-read a folder.

1. **Every turn:** map the user's words to a keyword (table below), then read
   `commands/<keyword>.md` and the files on its `Reads:` line (paths relative to
   this skill folder). Natural language maps to `create`, `list` (list/details),
   or Project Lab attach/change/detach (`policy/project-lab.md`).
   `query-work` / `no-query-work` share `commands/query-work.md`.
2. **When a command names a step,** read the file that step names just before
   you reach it. A `Reads:` line is the up-front set; steps name the rest.
3. **Mode packs:** after the learner confirms a mode, read
   `modes/topic-doc.md` or `modes/tutor-me.md` once for that focus. Do not load
   a pack on guess.
4. **Shapes / templates:** [`templates.md`](templates.md).

## Learning principles (MUST)

Default pedagogy for sessions, cheatsheets, and Topic Docs (single home).
`conventions.md` MAY shift emphasis/style; MUST NOT weaken these or Hard
constraints below.

1. Enable first-principles thinking.
2. Break every topic using top-down iterative decomposition. Start at Level 0 by
   mapping the end-to-end data/control flow and boundary definitions of the
   primary components. Treat each component using black-box abstraction and
   define strict Input/Output (I/O) contracts (Inputs, Outputs, and Core
   Transformation/Logic) before progressively drilling down into Level 1 and
   lower sub-components with the same contract structure. Avoid low-level
   implementation details until the macro architecture is complete.
3. When learning about a system or a code-base, explain the data and the
   operations on it from the base skeleton that holds everything together to
   the gradual addition of details.
4. Create simple mental models to help hang the details off it such that it
   becomes a natural tool to think and tackle problems. Avoid overfitting
   models.
5. Help build a complete end-to-end picture at the beginning and enforce it at
   the end.
6. Focus on when, why and how to use a concept, tool, artifact etc.
7. Apply the principles above as applicable to the topic at hand.

**Mental model spine (principle 6 + limits/relations):** every model answers
**When / Why / How / What NOT / Relates**. Prefer **few durable** Foundations
models; hang detail on them (principles 1, 4). **Project** with story, diagram,
analogy, or catchphrase — memory tools serve the model, never decoration.

**Apply:**
- Open with Level 0 / Foundations map; close by restating it (principle 5).
- Reinforce `# Foundations` each session; return to Level 0 / Foundations when stuck.
- **Teaching devices (MUST):** diagrams, tables, quick learning tips. Chapters
  apply the spine at document scale.
- **Scale the shape (principle 7):** principles 2–3 when the topic has components,
  pipelines, or a codebase. Language / theory / drills: lead with mental models +
  when/why/how; contracts only at real boundaries. Prefer primitives over rote
  (principle 1).

## Hard constraints (MUST)

- **Pedagogy.** Follow **Learning principles** above (+ `conventions.md` when
  present).
- **Activity conventions.** If `conventions.md` exists, read/follow on
  create/resume and whenever Topic Docs or tutoring materials change. MUST NOT
  weaken modes, keywords, evidence gates, worksheets, registry, or Project Lab
  safety.
- **Modes / ask-mode.** Focus is `topic-doc` or `tutor-me`. Ask which mode
  (propose `topic-doc`); load that mode pack only after explicit confirmation —
  never on guess. Resume continues the previously selected mode (`learning.md`
  `mode`). Switch only via exact keywords. Wrong-mode: do not run — prompt
  switch or `help`.
- **Parallel tracks.** `doc.md` and `tutor.md` are independent; create each on
  first confirm of that mode. Soft sync is user-driven only.
- **Topic Docs scaffold.** No `<slug>/docs/` until `add-topic`. Formats
  `report` + `html` only via [`dev-doc`](../dev-doc/SKILL.md).
- **Tutor gates.** `approve-plan` / tutor-track `Paused` gate `learn-session` in
  `tutor-me`. Topic-doc keywords do not need `approve-plan`.
- **Surface the essentials.** Daily-use 20% in `knowledge/essentials.md`.
- **Learn by practice (`tutor-me`).** Every tutoring session includes graded
  exercises; exposition enables practice.
- **Evidence-gated mastery.** Never advance without exercise/quiz evidence.
- **Dated progress.** Journal and milestone/quiz completions carry dates.
- **Portable core.** `learning.md` + track files + `journal.md` hand off to a
  fresh agent. `knowledge/` is the durable library
  ([`dev-knowledge`](../dev-knowledge/SKILL.md)).
- **One focused learning activity per chat** (memory only; no focus file).
- **Save the learner's work.** Archive sessions with verbatim answers.
- **Answer worksheets.** Before graded answers in `learn-session` / `quiz-me`,
  write a pre-filled worksheet (`policy/answer-worksheets.md`).
- **No micro-edits.** Update shared/track files at meaningful checkpoints;
  `notes.md` is exempt.
- **Project Lab is optional.** Only when the learner names a repo/path.
- **Lab records stay in the notes home.** Never auto-create the learning root
  inside a third-party lab tree.
- **Guides for relevant subtrees only.** Via [`dev-guides`](../dev-guides/SKILL.md).
- **Read/navigate by default; writes opt-in.** Ask once per session before
  lesson-branch create/switch unless already delegated.
- **No surprise git submodule add.**

## Model reminders

- Planning/replanning and large `add-topic` / `update-topic`: remind **strong**
  model.
- Sessions/quizzes/reviews: lighter model ok; note once when planning is
  approved. Remind once per phase change.

## Modes and gating

Exact keywords. Chat focus is one mode at a time. Memory + `learning.md`
metadata row `mode` = last confirmed focus (default proposal `topic-doc`).

**Ask-mode (MUST):** On start of a new activity chat (or when mode is unset),
ask which mode to use; propose `topic-doc`. Load `modes/<mode>.md` only after
confirm. On **resume**, continue the stored `mode` and load that pack — do not
re-ask unless the learner wants to switch.

**On confirm of a mode:** set `learning.md` `mode`; create that track file if
missing (`doc.md` or `tutor.md`); read the mode pack.

Interact freely in natural language within the mode. Gated transitions require
the exact reserved keyword **and** the matching mode (or a mode switch first).
When intent is detected, do not perform it silently; prompt the exact command.

| Keyword | Mode | Command file |
|---|---|---|
| `help` | any | `commands/help.md` |
| `topic-doc` | any | `commands/topic-doc.md` |
| `tutor-me` | any | `commands/tutor-me.md` |
| `add-topic` | topic-doc | `commands/add-topic.md` |
| `list-topic` | topic-doc | `commands/list-topic.md` |
| `update-topic` | topic-doc | `commands/update-topic.md` |
| `remove-topic` | topic-doc | `commands/remove-topic.md` |
| `reorder-topic` | topic-doc | `commands/reorder-topic.md` |
| `rename-topic` | topic-doc | `commands/rename-topic.md` |
| `approve-plan` | tutor-me | `commands/approve-plan.md` |
| `learn-session` | tutor-me | `commands/learn-session.md` |
| `quiz-me` | tutor-me | `commands/quiz-me.md` |
| `review-progress` | tutor-me | `commands/review-progress.md` |
| `create-cheatsheet` | tutor-me | `commands/create-cheatsheet.md` |
| `replan-learning` | tutor-me | `commands/replan-learning.md` |
| `pause-work` | any | `commands/pause-work.md` |
| `resume-work` | any | `commands/resume-work.md` |
| `query-work` / `no-query-work` | any | `commands/query-work.md` |
| `imported-learning` | any | `commands/imported-learning.md` |
| create / list / details (NL) | — | `commands/create.md`, `commands/list.md` |

Topic-doc keywords do **not** require `approve-plan`. Lab spine acceptance is via
`approve-plan` or journal + `guide-spine: accepted` at first lab session after a
mid-journey attach. `pause-work` / `resume-work` affect the **current track
only**.

## State model

- **`tutor.md`:** `Planning → Approved → Active → Maintaining`, with optional
  `Paused`.
- **`doc.md`:** `Idle` | `Active` | `Paused` (chapter draft/ready is per-row in
  the registry).
- **`learning.md`:** no global status; `mode` is last focus only.

Tracks advance independently. Tutor Planning/Paused does not block topic-doc
keywords.

## Storage and identity

**Learning root (MUST resolve first).** Default: `.dev-notes/learning/`. If
`.dev-notes/learning/skillup.dir.txt` exists, that file names the actual learning
root. Resolve before listing, creating, or opening any activity:

1. First non-empty line; strip whitespace and at most one trailing `/`.
2. Relative path only (no leading `/`, no `~`); resolve against
   `.dev-notes/learning/`.
3. Normalize `..`; MUST stay inside the repository (directory that contains
   `.dev-notes/`). If it would escape, stop and ask.
4. Do not mix slugs from `.dev-notes/learning/` with the redirected root.
   `skillup.dir.txt` is a pointer — do not create it unasked.
5. Empty/absolute line or missing resolved directory when listing/resuming:
   stop and tell the learner — do not silently fall back. Create the resolved
   directory when creating a new activity if missing.

```text
<learning-root>/<slug>/
    learning.md               # shared definition only
    doc.md                    # topic-doc track (create on first topic-doc confirm)
    tutor.md                  # tutor-me track (create on first tutor-me confirm)
    journal.md
    conventions.md            # optional global styles for docs/tutorials
    notes.md
    docs/                     # optional Topic Docs (see policy/topic-docs.md)
    knowledge/                # see policy/knowledge-library.md
    scripts/
    learning/<child>/         # max depth 2
```

- Slug: kebab-case. Child ref: `parent-slug/child-slug`.
- Ambiguous slug: list matches and ask; never guess.
- Commit the learning root and `skillup.dir.txt` when present; learner owns lab
  submodule / ignore choices.
- Browse knowledge via [`dev-knowledge`](../dev-knowledge/SKILL.md) `serve-knowledge`.

## Activity conventions (`conventions.md`)

Optional per-slug **global styles and rules** for documentation and tutorials.
Default when missing: skill Learning principles + mental-model spine.

**Read and follow when (MUST):** create/resume; and whenever Topic Docs or
tutoring materials are created or modified.

**MAY define:** principle emphasis; chapter/session shape; teaching/writing
style; domain vocabulary; how docs/tutorials stay aligned with external sources
of truth so later updates stay consistent.

**MUST NOT override:** modes/keywords, evidence gates, worksheets, Topic Docs
registry/build, portable paths, Project Lab safety.

Seed a stub on create unless the learner declines. Template: `templates.md` —
`conventions.md`.

## Policy index

| File | Owns |
|---|---|
| `modes/topic-doc.md` | Doc track pack (load after topic-doc confirm) |
| `modes/tutor-me.md` | Tutor track pack (load after tutor-me confirm) |
| `policy/topic-docs.md` | Registry, scaffold, authoring flow |
| `policy/project-lab.md` | Bindings, guide spine, lab exercises, oracles |
| `policy/planning-quality-bar.md` | Create / replan quality bar |
| `policy/answer-worksheets.md` | Worksheets + grading rubric |
| `policy/knowledge-library.md` | Skillup knowledge add-ons |
| `policy/contracts.md` | learning/doc/tutor/journal/notes/artifacts/list |

## Token economy

Keep `learning.md`, track files, and `journal.md` lean. Distill big resources
into `knowledge/`; link, don't dump. Prefer concise bullets.
