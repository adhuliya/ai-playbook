---
name: skillup
description: >-
  Durable learning activity under the learning root (default
  .dev-notes/learning/<slug>/; override with skillup.dir.txt). Two modes:
  topic-doc (default) authors a multi-chapter readable reference under docs/
  via add/list/update/remove/reorder/rename-topic (dev-doc report+html);
  tutor-me runs graded practice (curriculum, learn-session, quiz-me, mastery).
  Switch with topic-doc / tutor-me; help explains commands. Modes stay synced via
  Foundations/curriculum ties. Optional Project Lab for codebase locate/trace/
  patch. Mental models + Learning principles. Use when authoring topic docs,
  tutoring/practice, reviewing progress, or issuing skillup keywords.
disable-model-invocation: true
---

# skillup

Turns a subject into a durable, resumable learning activity organized around
**mental models**. Two modes share one activity folder:

| Mode | Keyword | Job |
|---|---|---|
| **topic-doc** (default) | `topic-doc` | Grow a readable multi-chapter reference under `docs/` |
| **tutor-me** | `tutor-me` | Graded practice: curriculum, sessions, quizzes, mastery |

`help` explains the current mode and commands. Modes stay synced via Foundations /
curriculum ties (see Topic Docs — Sync). Optional **Project Lab** for codebase
locate/trace/patch (mainly under `tutor-me`). Sibling of `workon`; records are
the deliverable — resumable months later.

## Mental models (the organizing principle)

A **mental model** is a cognitive framework for how something works — complex
reality compressed into a reusable problem-solving tool. Learning here is built
around forming and reinforcing strong mental models so recall and transfer come
naturally, not by rote.

Every mental model this skill builds MUST answer four questions:

1. **When to use it** — situations that call for it.
2. **What to expect** — what it does / predicts.
3. **What NOT to expect** — its limits; what it is not (defuse misconceptions).
4. **How it relates** — connections to similar models, kept distinctly clear
   (contrast, don't blur).

**Project** each model so it sticks with one or more: a **story**, a **diagram**,
an **analogy**, or a **catchy phrase**. All memory tools (mnemonics included)
serve this one goal — a mental model that is **practical in the long run** —
never decoration.

## Learning principles (MUST)

Teaching and topic-doc authoring keep these principles in mind (single home;
sessions, cheatsheets, and Topic Docs point here):

1. Enable first-principles thinking.
2. Explain using top-down iterative decomposition. Start at Level 0 by mapping
   the end-to-end data/control flow and boundary definitions of the primary
   components. Treat each component using black-box abstraction and define
   strict Input/Output (I/O) contracts (Inputs, Outputs, and Core
   Transformation/Logic) before progressively drilling down into Level 1 and
   lower sub-components with the same contract structure. Avoid low-level
   implementation details until the macro architecture is complete.
3. When learning about a system or a code-base, explain the data and the
   operations on it from the base skeleton that holds everything together to
   the gradual addition of details.
4. Create simple mental models to help hang the details off it.
5. Help build a complete end-to-end picture.
6. Focus on when, why and how to use a concept or tool.

**Teaching devices (MUST):** use **diagrams**, **tables**, and **quick learning
tips** as first-class aids — not decoration — wherever they clarify structure,
contracts, or usage. Topic chapters apply the mental-model when / what /
what-NOT / how-it-relates spine at document scale.

**Scale the shape to the subject:** principles 2–3 (I/O contracts, skeleton→detail)
apply when the topic has components, pipelines, or a codebase. For language,
theory, or skill drills, lead with mental models + when/why/how; use contracts
only where a real boundary exists. Do not force a systems chapter onto a
non-systems topic.

## Hard constraints (MUST)

- **Mental models are the spine (MUST).** Organize every lesson around a durable
  mental model with its when / what / what-NOT / how-it-relates (see above), so
  core principles and usage stand out and are reinforced.
- **Basics first, always.** Every session reinforces the pinned `# Foundations`
  (the core mental models) and relates new material back to them. No lesson
  floats free of the fundamentals.
- **Memory tools serve the model (MUST).** Project each model with a story,
  diagram, analogy, or catchphrase; mnemonics and other tricks all target one
  goal — a model practical in the long run — never decoration.
- **Learning principles (MUST).** Sessions, cheatsheets, and Topic Docs follow
  **Learning principles** above; topic chapters MUST use diagrams, tables, and
  quick learning tips where they clarify structure, contracts, or usage.
- **Modes (MUST).** Chat focus is `topic-doc` or `tutor-me`. Default is
  **`topic-doc`**. Switch only via exact keywords `topic-doc` / `tutor-me`.
  Record `mode` in `learning.md` metadata. Wrong-mode keywords: do not run —
  prompt the switch keyword or `help`.
- **Topic Docs scaffold (MUST).** Do not scaffold `<slug>/docs/` until
  `add-topic` (in `topic-doc` mode). Formats `report` + `html` only via
  [`dev-doc`](../dev-doc/SKILL.md).
- **Tutor gates (MUST).** In `tutor-me`, `approve-plan` / `Paused` gate sessions
  (`learn-session`). Topic-doc keywords do not require `approve-plan`. Keep modes
  synced via Foundations/curriculum ties and `review-progress` (see Sync).
- **Surface the essentials (MUST).** For every module/command/feature, capture
  the most common/important concepts, combinations, and commands/args — the
  day-to-day 20% that covers 80% of use — in a dedicated, practiceable
  `knowledge/essentials.md` (see Knowledge library), so the skill is usable in
  daily work, not just study.
- **Learn by practice (`tutor-me`).** Every tutoring session includes graded
  exercises (not just exposition): complete-the-code, complete-the-command,
  explain-a-concept, predict-output, from-scratch; with a Project Lab also
  locate-and-explain, trace-path, patch-and-verify. Exposition enables practice.
- **Evidence-gated mastery.** Never advance a topic's mastery level without
  exercise/quiz evidence. Prose confidence is not evidence.
- **Dated progress.** Journal entries and milestone/quiz completions carry dates
  (this skill overrides the usual no-dates default).
- **Portable core.** `learning.md` + `journal.md` are a self-contained handoff: a
  fresh agent on another machine can assess and continue with no chat memory,
  host paths, or local state. The `knowledge/` tree is the durable library (see
  [`knowledge`](../knowledge/SKILL.md)).
- **One focused learning activity per chat** (memory only; no focus file).
- **Save the learner's work.** Archive each session (exercises, the learner's
  verbatim answers, grade + comments, mental model + projection offered) so they
  can revisit it.
- **Answer worksheets (MUST).** Before collecting graded answers in
  `learn-session` or `quiz-me`, write a pre-filled prompt worksheet (see
  **Answer worksheets** below). Do not ask the learner to invent a blank file or
  paste long answers only in chat.
- **No micro-edits**: update `learning.md` at meaningful checkpoints, not on
  every step. `notes.md` is exempt (free scratch).
- **Project Lab is optional.** Only when the learner names a repo/path (or
  attaches one later). Non-code subjects stay unchanged.
- **Lab records stay in the notes home.** Never auto-create the learning root
  inside a third-party lab tree. Mode `in-repo` means exercises use that project
  as lab root/cwd only.
- **Guides for relevant subtrees only (MUST).** When a Project Lab is bound,
  `dev-guide.md` files SHALL exist only for **learning-relevant** paths (see
  `# Project Lab` `relevant-paths`), created/audited via [`dev-guides`](../dev-guides/SKILL.md).
  Do not guide the whole upstream tree.
- **Read/navigate by default; writes opt-in.** Prefer locate/explain/trace.
  `patch-and-verify` uses a lesson branch (user or agent may create); agent
  MUST ask once per session before creating/switching branches unless the
  learner already delegated branch handling.
- **No surprise git submodule add.** Mode `submodule`: ask the user for the
  location; record it; multiple learnings MAY share one lab path. Do not run
  `git submodule add` unless the learner asks.

## Model reminders

- Planning/replanning (create, `replan-learning`) and large `add-topic` /
  `update-topic` work: remind to use a **strong** model.
- Running sessions/quizzes/reviews can use a lighter model; note this once when
  planning is approved. Remind once per phase change.

## Modes

Exact keywords. Memory + `learning.md` metadata row `mode` (default `topic-doc`
if missing). One mode at a time per chat.

| Keyword | Effect |
|---|---|
| `topic-doc` | Enter topic-doc mode (default). Set `mode` in `learning.md`. Author/update `docs/`. |
| `tutor-me` | Enter tutor-me mode. Set `mode` in `learning.md`. Curriculum, sessions, quizzes. |
| `help` | Print current mode, what each mode is for, and the commands available now. |

**On skillup start / resume:** if `mode` is unset, set `topic-doc` in metadata and
say so once. Mode switches update the metadata row (no journal noise unless useful).
**Cross-mode intent:** if the learner asks for a keyword outside the current mode,
refuse the action and prompt, e.g.:
> You're in `topic-doc` mode. Write `tutor-me` to switch to practice, or `help`.

Shared (either mode): `help`, `pause-work`, `resume-work`, `query-work` /
`no-query-work`, `imported-learning`, natural-language create/switch/list/details.

### `help` (MUST)

Print a short guide (no file writes except none). Include:

1. Current `mode` and activity slug.
2. One line each: what `topic-doc` vs `tutor-me` is for.
3. Commands for the **current** mode (exact keywords).
4. How to switch (`topic-doc` / `tutor-me`).
5. If confused about tutoring vs docs: docs = readable map you keep updating;
   tutor = graded practice with evidence.

Template: [`templates.md`](templates.md) — help output.

## Gating policy

- Interact freely in natural language for discussion and study within the mode.
- Gated transitions require their exact reserved keyword **and** the matching
  mode (or a mode switch first). When intent is detected, do not perform it
  silently; prompt the exact command, e.g.:
  > To start a graded session, write `tutor-me` (if needed), then `learn-session`.

## Storage and identity

**Learning root (MUST resolve first).** Default: `.dev-notes/learning/`. If
`.dev-notes/learning/skillup.dir.txt` exists, that file names the actual learning
root. Resolve it before listing, creating, or opening any learning activity:

1. Read the file. Use the first non-empty line; ignore the rest.
2. Strip surrounding whitespace and at most one trailing `/`.
3. The line MUST be a relative path (no leading `/`, no `~`). Resolve it against
   the directory that contains the file (`.dev-notes/learning/`). Example:
   `../../learning` (trailing slash optional) → repo-root `learning/`.
4. Normalize `..`. The result MUST stay inside the repository (the directory that
   contains `.dev-notes/`). If it would escape, stop and ask.
5. That directory is the **learning root**. Do not mix slugs from
   `.dev-notes/learning/` with the redirected root. `skillup.dir.txt` is a
   pointer, not an activity; the learner places it — do not create it unasked.
6. If the file exists but the line is empty or absolute, or the resolved
   directory is missing when listing/resuming, stop and tell the learner — do not
   silently fall back to the default. Create the resolved directory when creating
   a new activity if it is missing.

```text
<learning-root>/<slug>/
    learning.md              # current truth (rewritable)
    journal.md               # append-only, dated history
    notes.md                 # optional complementary notes (learner + agent)
    docs/                    # optional Topic Docs (dev-doc report+html; see Topic Docs)
        report.md              # YAML + how-to-use + derived spine/TOC
        topics/<topic-slug>.md # one chapter per topic (peer H1; no YAML)
        topics.list            # order source of truth
        preview/report-browser.md  # stitched MD for HTML (regenerated on build)
        scripts/build.sh       # PDF + stitch preview MD from topics.list
        …                      # rest of standard dev-doc scaffold
    knowledge/               # durable note library (see Knowledge library)
        knowledge.md           # root index (per `knowledge` skill)
        essentials.md          # skillup: daily-use 20% (drillable)
        lab-maps/              # optional; Project Lab breadcrumbs
        <topic>/               # optional subtrees; each folder has knowledge.md
        *.md                   # atomic notes, cross-linked
        cheatsheets/*.md
        artifacts/             # sole raw-file store for this tree
            resources/         # books, docs, tool refs
            topic-research/    # optional research packs before stitching a chapter
            quizzes/           # <date>-<topic>.md (+ <date>-<topic>-worksheet.md)
            sessions/          # <date>-<topic>.md (+ <date>-<topic>-worksheet.md)
    scripts/                 # optional per-activity helpers
    learning/<child>/        # optional child sub-journey (max depth 2)
```

- Slug: kebab-case, top-level at `<learning-root>/<slug>/`.
- Child ref: `parent-slug/child-slug` → `.../<parent>/learning/<child>/`. Max depth 2.
- Commit the learning root (including useful `knowledge/` and `docs/` when
  present) and `.dev-notes/learning/skillup.dir.txt` when present. Do not assume
  a huge lab checkout under the notes home is committed — learner owns submodule
  / ignore choices.
- Ambiguous slug: list matches and ask; never guess.
- Browse knowledge via the [`knowledge`](../knowledge/SKILL.md) skill
  (`serve-knowledge`), passing the resolved learning root. Per-activity
  `scripts/` is optional.

## Reserved lifecycle commands

Honor only these exact keywords (ordinary words do not trigger them). **Mode**
column: which mode must be active (or `any`).

| Keyword | Mode | Action |
|---|---|---|
| `help` | any | Guide: current mode + available commands. |
| `topic-doc` | any | Switch to topic-doc mode (default). |
| `tutor-me` | any | Switch to tutor-me mode. |
| `add-topic` | topic-doc | Add a chapter under `docs/` (scaffold on first use); rebuild. |
| `list-topic` | topic-doc | List registered chapters (read-only; ok under `query-work`). |
| `update-topic` | topic-doc | Revise a chapter (growing understanding); rebuild. |
| `remove-topic` | topic-doc | Unregister and archive/delete a chapter; rebuild. |
| `reorder-topic` | topic-doc | Change chapter order; rebuild. |
| `rename-topic` | topic-doc | Rename slug/title; rebuild. |
| `approve-plan` | tutor-me | Mark curriculum approved; ready for sessions. |
| `learn-session` | tutor-me | Run one graded learning session. |
| `quiz-me` | tutor-me | Standalone graded quiz. |
| `review-progress` | tutor-me | Review curriculum + progress + Topic Docs sync; grill. |
| `create-cheatsheet` | tutor-me | Focused cheatsheet in `knowledge/`. |
| `replan-learning` | tutor-me | Re-open curriculum; re-grill scope. |
| `pause-work` | any | Pause protocol (blocks new tutor sessions until resume). |
| `resume-work` | any | Resume protocol. |
| `query-work` / `no-query-work` | any | Enter/exit read-only query mode. |
| `imported-learning` | any | Adopt `learning.md` + `journal.md` from elsewhere. |

Natural language initiates create/switch/list/details and Project Lab
attach/change/detach. Mode-scoped keywords require the matching mode first.
Topic-doc keywords do **not** require `approve-plan`. Lab spine acceptance is via
`approve-plan` (tutor planning) or journal + `guide-spine: accepted` at first lab
session after a mid-journey attach.

## State model

`Planning → Approved → Active → Maintaining`, with optional `Paused`.

- Applies to **tutor-me** progress (curriculum approval, sessions, mastery).
- `Active`: actively progressing through the curriculum.
- `Maintaining`: curriculum substantially covered; ongoing reinforcement,
  spaced review, and refresher quizzes. Learning subjects rarely "complete".
- Reopen to `Planning` (via `replan-learning`) for a major curriculum change.
- **topic-doc** is not a separate status machine; it uses the same activity
  folder and is not blocked by `Planning` / `Paused`. Chat **mode** is separate
  (`mode` metadata): default `topic-doc`.

## Create sequence

Default path is **topic-doc**. Remind strong model. Write `learning.md` with
`mode: topic-doc`, seed `journal.md` and `knowledge/knowledge.md`.

### topic-doc create (default)

1. **Motivation + level**: why this subject now, current level, target outcome.
2. **Foundations**: agree core mental models (`# Foundations`) — shared spine for
   docs and later tutoring.
3. **Resources**: shortlist; record in `# References`; files under
   `knowledge/artifacts/resources/`.
4. **Project Lab** only if a repo/path is mentioned (bind grill); else skip.
5. File review of Goal / Foundations / References.
6. Point at `add-topic` to scaffold `docs/` and write the first chapter. Do not
   scaffold until that keyword.
7. Mention `tutor-me` + `help` if they later want graded practice (curriculum /
   `approve-plan` happen in tutor-me, not required to start docs).

### tutor-me create / first enter

When the learner switches to `tutor-me` and curriculum is missing or thin:

1. Run the Planning quality bar (motivation refresh, foundations check,
   incremental curriculum with practice + evidence).
2. Project Lab guide spine if bound (see Project Lab).
3. File review of `# Curriculum`.
4. `approve-plan` before the first `learn-session`.

## `learning.md` contract (current truth)

Keep title + metadata table in the first ~10 lines (greppable for listing).

```markdown
# <Human Title>

| Key | Value |
|---|---|
| status | Planning |
| mode | topic-doc |
| slug | learn-x86-asm |
| level | beginner |
| notes | |

# Goal
...
```

Status tokens (exact): `Planning` | `Approved` | `Active` | `Maintaining` | `Paused`.
Mode tokens (exact): `topic-doc` | `tutor-me` (default `topic-doc` if missing).
Required metadata rows: `status`, `mode`, `slug`, `level`, `notes`.

Required sections (order):

1. `# Goal` — target outcome and why.
2. `# Foundations` — the pinned **core mental models**, each with a `last
   reviewed` date. Shared spine for docs and tutoring.
3. `# Curriculum` — tutor-me practice steps (MAY be a short placeholder until
   first `tutor-me` planning). Each step names mental model, practice, evidence,
   foundations tie. Lab steps MAY cite `relevant-paths` + tour.
4. `# Milestones` — MECE outcomes with evidence; dated when reached (MAY be
   empty until tutor-me).
5. `# Mastery` — weak/strong + per-topic level, evidence-gated (MAY be empty
   until tutor-me).
6. `# Mental Models` — catalog of models (when/what/not/relate + projection).
7. `# Next Steps` — safest next action (doc or tutor).
8. `# References` — resources, related slugs, `knowledge/knowledge.md` link.

Optional sections:

- `# Project Lab` — when a codebase lab is bound; place **after `# Goal`**.
  Binding kind, portable clone recipe, `relevant-paths`, lesson-branch
  convention, guide-spine status. Absolute machine paths stay in `notes.md`
  only. See Project Lab.
- `# Topic Docs` — when `docs/` exists; place **after `# References`**. Path
  `docs/`, formats, and a topic **metadata** table (slug | title | status |
  ties-to | last updated). Row order MUST match `topics.list`. See Topic Docs.

`# Foundations` is near-fixed after planning (a major change → `replan-learning`).
Template: [`templates.md`](templates.md)

## Project Lab (optional codebase teaching)

Bind a real project tree so lessons can navigate files/symbols, use
learning-relevant `dev-guide.md` files for orientation, and optionally patch on
a lesson branch with an oracle check. Durable learning notes stay under this
activity's `knowledge/`; guides live **in the lab repo** (owned by
[`dev-guides`](../dev-guides/SKILL.md)).

### When to bind

- **At create:** only if the learner mentions a repo/path; do not interrupt
  non-code journeys.
- **Later:** attach or change a lab in natural language (no new keyword). Full
  `replan-learning` only if goals/foundations change because of the lab.
- **Shared labs:** multiple learning slugs MAY record the same lab location.

### Binding kinds (`binding` field)

| Kind | Meaning |
|---|---|
| `in-repo` | Exercises use the project as lab root/cwd. Skillup records stay in the **notes home**; do not auto-write the learning root into the lab. |
| `submodule` | Lab is (or will be) a **git submodule of the notes-home** repo at a **user-chosen** path. Ask for the location; do not surprise-`git submodule add`. Record relative path + remote URL. |
| `path` | **External checkout** (not necessarily a submodule of notes-home). Record portable clone recipe; keep absolute path in `notes.md` only. |

### `# Project Lab` (portable) vs `notes.md` (local)

In `learning.md` record:

- `binding`: `in-repo` | `submodule` | `path`
- `remote` / clone recipe and default ref (when applicable)
- `lab-path-rel`: notes-home-relative path when `binding` is `submodule`;
  otherwise `(n/a)` (resolve checkout via `notes.md` absolute path)
- `relevant-paths`: learning-relevant subtrees (seed at bind; **grow with curriculum**)
- `branch-prefix`: suggested lesson-branch prefix (default `skillup/<slug>/`)
- `guide-spine`: `pending` | `accepted` (and what was accepted: which guides)
- links to lab-map notes under `knowledge/` once they exist

**MUST NOT** put machine-absolute paths in `learning.md`. Resolve on resume; stash
the working absolute path in `notes.md`.

### Relevant paths + `dev-guides`

- Seed a minimal `relevant-paths` list from the learning goal (e.g. LLVM backend
  paths, not all of LLVM).
- Grow the list when a curriculum step needs a new subtree; before the heavy lab
  task for that subtree, create/audit its guide via `dev-guides`.
- `dev-guide.md` SHALL be required **only** for project subtrees relevant to this
  learning activity (plus a repo-root guide only if needed for orientation).
- **Division of labor (MUST):**
  - **Guides** (`dev-guides`): sparse orientation — layout, invariants, build
    entrypoints, selective artifacts. No tutorials / API dumps (skill anti-bloat).
  - **`knowledge/`**: mental models, thin lab-map breadcrumbs (path/symbol →
    concept), session-grown only (see Knowledge library). Cite guide paths and
    source symbols; do not mirror the tree.

### Guide spine gate

- **Hard gate once per lab:** before the first heavy lab exercise after bind (or
  when Planning includes a lab, as part of `approve-plan`), the guide spine for
  current `relevant-paths` must be created/audited and marked `guide-spine:
  accepted` (journal the acceptance).
- **Later sessions:** soft-check factual staleness (paths/commands); fix small
  factual drift per `dev-guides` rules. Material hierarchy/placement changes
  still go through `dev-guides` + grill — skillup MUST NOT silently redesign guides.
- If spine is not ready: refuse `locate-and-explain` / `trace-path` /
  `patch-and-verify`; prompt invoking `dev-guides` / finishing placement. Other
  non-lab session work may continue.

### Lab exercise types

Add to the practice menu when a Project Lab is bound:

| Type | Role |
|---|---|
| `locate-and-explain` | Open named files/symbols (via guides + tour); answer guided questions. |
| `trace-path` | Follow call/data flow across a small hop count. |
| `patch-and-verify` | Opt-in write on a lesson branch; verify with an oracle. |

**Soft cap (MUST):** at most **one** heavy lab task (`trace-path` *or*
`patch-and-verify`) per ~20-minute `learn-session`, plus light foundations recall.

**Navigation default:** sessions follow the deepest applicable `dev-guide.md`, then
the step's tour (ordered file:symbol list). Free `rg`/wide search only when stuck
or on `review-progress`, or when the learner asks to widen one hop.

### Lesson branches (writes)

- Suggest `skillup/<slug>/<step-or-topic>` (or the recorded `branch-prefix`).
- Always record the **actual** branch name in the session artifact and `# Next Steps`.
- User or agent MAY create branches and save progress there.
- Agent MUST ask once per session before `checkout -b` / branch switch unless the
  learner already said the agent can handle branches this session.
- Prefer not leaving the learner's primary checkout dirty as the lesson vehicle.

### Oracles (`patch-and-verify`)

Every write exercise declares:

- **Success criterion** (plain language) — always.
- **Oracle:** `agent-review` | `diff-hint` | `test/build` — use the strongest
  practical option.
- **Runner:** `agent` | `learner` | `either` — default **learner** for heavy
  builds; agent for tiny/safe checks.

If `test/build` will not fit the time box, **downgrade** to `agent-review` and
record “build verification pending” rather than inventing a green check. Grade
with the usual 0–5 rubric; archive diff summary + oracle output in the session
artifact.

### Resume when the lab is missing

- Non-lab learning (recall, quiz, knowledge review) continues from `learning.md`
  + `knowledge/`.
- For lab work: **rebind** path, **reclone** from recorded remote, or **detach**
  the lab — never invent a path. Update `notes.md` / `# Project Lab` accordingly.

### Detach / change lab

Natural language. Update `# Project Lab` + journal. If foundations/goal shift,
route to `replan-learning`. Clearing `guide-spine: accepted` is required when
`relevant-paths` change materially (re-accept after guide create/audit).

## The learning session (`learn-session`)

The core loop. **Time-boxed to ~20 minutes** (a focused block). In exceptional
cases it MAY run up to 30 minutes; never longer. Break the curriculum into
session-sized chunks: scope each step so its recall + concept + graded practice
comfortably fit the 20-minute box. If a topic is too big, split it across
sessions (part 1/2/...) rather than overrunning. When the box is nearly spent,
wind down — grade, record, and stop — even if the concept is unfinished; carry
the remainder to the next session's `# Next Steps`.

Fixed shape (rough budget within the box):

1. **Foundations recall** (~3 min) — resurface the stalest foundation(s) with a
   quick recall or micro-quiz; update their `last reviewed` date. Reinforce basics.
2. **Build the mental model** (~6 min) — teach the next curriculum step by
   forming its mental model: state when to use it, what to expect, what NOT to
   expect, and how it relates to (and differs from) similar models. Relate it
   back to the foundations. Project it with a story / diagram / analogy /
   catchphrase (MUST); add mnemonics for CLI options, process, and gotchas — all
   in service of the model.
3. **Graded practice** (~8 min) — pose mixed exercises (complete-the-code,
   complete-the-command, explain-a-concept, predict-output, from-scratch; with a
   Project Lab also `locate-and-explain`, `trace-path`, `patch-and-verify`). Pick
   types that fit the topic. **At most one** heavy lab task per session.
   **Before collecting answers:** create
   `knowledge/artifacts/sessions/<date>-<topic>-worksheet.md` with every prompt
   and stable item IDs (`1.A`, `3.2`, …) plus empty **Your answer:** blocks (see
   **Answer worksheets**). Tell the learner the path; they fill the worksheet and
   reply when done — do not reveal solutions first. For code edits, also point at
   files under `practice/` when applicable. For lab types: navigate via
   learning-relevant `dev-guide.md` + step tour; enforce guide-spine gate; for
   patches use lesson branch + oracle (see Project Lab).
4. **Grade + review** (~3 min) — score each worksheet item 0–5 with a short comment;
   call out a weak point and a strong point; update `# Mastery` (evidence-gated).
5. **Record** — append a **dated** `journal.md` entry (concise: covered,
   scores, weak/strong, next). Save the graded transcript to
   `knowledge/artifacts/sessions/<date>-<topic>.md` (link the worksheet path;
   copy or quote verbatim answers from the filled worksheet). Capture the mental
   model in `# Mental Models`. For the durable `knowledge/` note + index updates,
   [`curate-knowledge`](../curate-knowledge/SKILL.md) (`add-knowledge`). Grow thin
   lab-map notes when new entry points were taught. If the step introduced a
   heavily-used construct/command/arg combo, add it to `knowledge/essentials.md`.
   Fix only factual guide staleness touched this session; do not dump tutorials
   into `dev-guide.md`.

Grading rubric (0–5): 0 no attempt · 1 major gaps · 2 partial · 3 correct with
help · 4 correct, minor slips · 5 fluent and correct. Advance mastery only on
repeated ≥4 evidence.

## `quiz-me`

Standalone graded quiz (broader than one session).

1. Ask scope (topic(s) / whole curriculum / weak spots / `essentials.md` drill)
   and length.
2. Create `knowledge/artifacts/quizzes/<date>-<topic>-worksheet.md` with prompts
   and **Your answer:** blocks (see **Answer worksheets**); tell the learner the
   path. Collect answers from the filled worksheet — do not reveal solutions first.
3. Grade with the rubric; comment on each; summarize weak/strong.
4. Save quiz + grades to `knowledge/artifacts/quizzes/<date>-<topic>.md` (link the
   worksheet; quote verbatim answers from it).
5. Update `# Mastery` (evidence-gated) and append a dated journal line.

## `review-progress`

Reconcile the learning plan against reality; grill on weak spots.

1. Read `learning.md`, recent `journal.md`, `notes.md`, and recent
   `knowledge/artifacts/sessions` or `knowledge/artifacts/quizzes` to gather evidence.
2. Surface: covered vs planned, mastery vs evidence, stale foundations, recurring
   weak points, drift between plan and actual progress; if Project Lab: path
   resolve, `relevant-paths` vs curriculum, guide factual drift; if Topic Docs:
   registry drift, missing/stale **ties-to**, draft chapters behind covered
   curriculum (see Topic Docs — Sync with tutoring).
3. **Grill** the learner on weak areas (use `grill-me` for a deeper drill);
   ask them to explain or re-solve where mastery is claimed but thin.
4. Update `# Curriculum` (reorder/insert reinforcement), `# Mastery`,
   `# Foundations` review dates, and `# Next Steps`. Sharpen the mental model for
   sticky weak spots — clarify what-it-is-not and how-it-relates, and add a
   stronger projection (story/diagram/analogy/catchphrase). For lab drift, invoke
   `dev-guides` audit on affected `relevant-paths` and refresh thin lab-map notes.
   For Topic Docs drift, offer `update-topic` / `reorder-topic` / `remove-topic`
   (do not silently rewrite chapters).
5. If the change is a major scope/curriculum shift, route to `replan-learning`.
6. Append a dated journal entry with the review outcome.

## Knowledge library (`knowledge/`)

Durable note store. **Layout / navigate / serve:** [`knowledge`](../knowledge/SKILL.md) (MUST). **Create / maintain / restructure:** [`curate-knowledge`](../curate-knowledge/SKILL.md) exclusively (`add-knowledge`, `refine-structure`). When the learner needs knowledge written or reorganized, invoke that skill; do not reinvent its workflows here.

**Skillup add-ons (on top):**

- **`essentials.md` (MUST):** daily-use 20% — common concepts, commands/args; compact, tabular, drillable (`quiz-me`); cross-link to fuller notes; link from root `knowledge/knowledge.md`. After `curate-knowledge` adds heavily-used constructs, update `essentials.md`.
- Notes that capture mental models: prefer when/what/not/relate + projection + "watch out"; link to `# Foundations`.
- **Lab maps (when Project Lab bound):** thin orientation notes (entry points, key files, “start here” tours) that link path/symbol → concept and cite lab `dev-guide.md` paths. Grow **only** from what sessions cover (and essentials) — no proactive full-tree catalog; the live repo + guides are authoritative for layout.
- After bulk ingest via `add-knowledge`: reconcile with curriculum; suggest `learn-session` / `quiz-me` when useful (do not silently expand scope).
- **Do not** put tutorials into lab `dev-guide.md` files; invoke [`dev-guides`](../dev-guides/SKILL.md) only to create/audit orientation guides for `relevant-paths`.

### `create-cheatsheet`

Build a focused cheatsheet for the content the user describes, saved in
`knowledge/` for later reference through the server.

1. **Scope it**: confirm the focus (topic/tool/language subset) and the intended
   use (quick recall, exam prep, daily reference). Keep it tight — a cheatsheet
   overviews the essentials, not everything.
2. **Curate the essentials**: the most important constructs, commands, arguments/
   flags, and principles for that focus. Pull from `knowledge/` and chosen
   resources; prefer what recurs and what the learner is weak on (`# Mastery`).
3. **Make it graspable fast (MUST)**: project items with stories, diagrams,
   analogies, catchphrases, and mnemonics, plus tiny examples and "watch out"
   callouts, so the sheet builds a working mental model quickly. Ground each
   grouping in the relevant `# Foundations` mental model. Use compact tables and
   short groupings, not prose.
4. **Save under `knowledge/`** at a descriptive path
   (`knowledge/cheatsheets/<focus>.md`). Link it from
   `knowledge/cheatsheets/knowledge.md` and root `knowledge/knowledge.md`.
5. Cross-link the cheatsheet to the fuller notes it summarizes; keep it lean and
   refresh it as understanding grows. Append a dated journal line.
6. Add any new mental models/projections to `learning.md` `# Mental Models`.

Browse via [`knowledge`](../knowledge/SKILL.md) `serve-knowledge` (prefer the
resolved learning root for a global index across activities).

## Topic Docs (`docs/`)

Primary deliverable in **`topic-doc` mode**: a multi-chapter personal reference
that grows as understanding grows. Built with [`dev-doc`](../dev-doc/SKILL.md)
formats **`report` + `html` only**. Root `docs/report.md` collects ordered topic
chapters (via `topics.list`) into one stitched book. Chapters follow **Learning
principles**. Do not duplicate full chapter bodies into `knowledge/`; link from
the knowledge index when useful.

### Modes (see Modes)

topic-doc is default. Switch with `topic-doc` / `tutor-me`; `help` if confused.
Topic-doc keywords work whenever the activity exists (incl. `Planning` /
`Paused`). Tutor sessions still need `approve-plan` and are blocked while
`Paused` until `resume-work`.

### Sync with tutoring (MUST)

- Every chapter records **ties-to** in `# Topic Docs`: Foundation name(s) and/or
  curriculum step id(s). Prefer explicit ties; `(none yet)` only briefly.
- After a `learn-session` that materially changes a mental model covered by a
  chapter, **offer** `update-topic` (do not silently rewrite).
- `review-progress` MUST check Topic Docs when `docs/` exists: missing ties,
  draft chapters that lag covered curriculum, and chapters whose ties point at
  removed/renamed steps (mark or fix).
- Curriculum/`replan-learning` does not auto-edit chapters; surface drift and
  route to `update-topic` / `reorder-topic` / `remove-topic` as needed.

### Registry (single writer path) (MUST)

Three views, one write path — never edit one alone:

| Artifact | Role |
|---|---|
| `docs/topics.list` | **Order source of truth** (build order; one path per line) |
| `learning.md` `# Topic Docs` | **Metadata** (slug, title, status, ties-to, last updated); rows in `topics.list` order |
| `docs/report.md` topic map | **Derived spine** — regenerate from `topics.list` + metadata on every mutating topic command |

On conflict (manual edit, partial write): repair from `topics.list` + chapter
files, then rewrite `# Topic Docs` rows and the spine. Do not invent order from
the metadata table.

**Chapter files:** body only — no YAML frontmatter on `topics/*.md` (YAML lives
only on `report.md`). Unique peer `#` H1 titles across chapters.

### Layout

```text
docs/
  report.md                 # YAML + how-to-use + derived spine/TOC
  topics/<topic-slug>.md    # one chapter per topic (peer `#` H1; no YAML)
  topics.list               # order SoT (paths after report.md)
  preview/report-browser.md # stitched MD for HTML preview (regenerated on build)
  scripts/build.sh          # PDF from report.md + topics.list; then stitch preview MD
  …                         # rest of standard dev-doc scaffold
```

Template skeletons: [`templates.md`](templates.md).

### Scaffold (first `add-topic` only)

When `docs/` is missing:

1. Invoke [`dev-doc`](../dev-doc/SKILL.md): scaffold at
   `<learning-root>/<slug>/docs` with `--formats=report,html` only (no deck,
   poster, cheatsheet, docx, or latex starters).
2. Create `docs/topics/` and empty `docs/topics.list`.
3. Rewrite `docs/scripts/build.sh` so (a) `run_report` pandocs `report.md` then
   every non-empty line of `topics.list` (bash-3-safe loop; see templates), and
   (b) after PDF, regenerate `preview/report-browser.md` by concatenating the
   same inputs (strip duplicate YAML from chapter files — chapters have none).
   Keep scaffold font/include flags.
4. Replace the scaffold sample body in `report.md` with a short how-to-use +
   empty topic map (templates).
5. Add `# Topic Docs` to `learning.md`.

### Build outputs (MUST)

- **PDF** (`report.pdf`): stitched book — primary readable deliverable.
- **HTML preview**: serve via `BUILD.md` / `serve-preview.sh`. After every
  successful topic build, regenerate `preview/report-browser.md` from the same
  `report.md` + `topics.list` inputs so the browser MD matches the PDF chapter
  set (not spine-only). Typst PDF compare remains the page-faithful view.

### Authoring flow (`add-topic` / `update-topic`) (MUST)

1. Confirm focus, depth, and **ties-to** (`# Foundations` / curriculum step ids).
2. If Project Lab is bound and relevant: prefer the lab pin + official docs as
   authority; sparse path+symbol citations when locking source claims (no line
   numbers).
3. Optional research pack at
   `knowledge/artifacts/topic-research/<topic-slug>.md` when the topic is large;
   stitch into the chapter — packs are not the shipped product.
4. Write/revise `topics/<topic-slug>.md` under **Learning principles**, scaled
   to the subject (systems → Level 0 I/O contracts; otherwise mental model +
   when/why/how). Always include diagrams/tables/quick tips where they help.
5. Run **Registry** update: `topics.list`, `# Topic Docs` metadata, derived spine.
6. Build PDF + regenerate stitched `preview/report-browser.md`. Fix failures
   before claiming done.
7. Append a dated journal line; link the chapter from `knowledge/knowledge.md`
   when useful.

### `add-topic`

1. Remind strong model when the chapter is large or architectural.
2. Grill scope (title, slug, depth, ties-to). Refuse duplicate slugs.
3. Scaffold `docs/` if missing (above).
4. Run the authoring flow; status starts as `draft`, then `ready` after a
   successful build.
5. Tell the learner the chapter path; `list-topic` shows the registry.

### `list-topic`

Read-only (allowed under `query-work`). Print rows in `topics.list` order from
`# Topic Docs` (fallback: list + chapter H1s): slug | title | status | ties-to |
path | last updated. No file writes.

### `update-topic`

Primary path for capturing growing understanding in an existing chapter.

1. Resolve the topic (ask if ambiguous).
2. Confirm what changed (scope, depth, corrections, new ties).
3. Run the authoring flow on that chapter; bump last updated; rebuild.

### `reorder-topic`

1. Show current order (`list-topic` / `topics.list`).
2. Confirm the new order (slugs or positions).
3. Rewrite `topics.list`; refresh `# Topic Docs` row order + derived spine; rebuild.

### `rename-topic`

1. Confirm old slug → new slug and/or new title.
2. Refuse if the new slug already exists.
3. `git mv` / rename `topics/<old>.md` → `topics/<new>.md`; rewrite that line in
   `topics.list`; update `# Topic Docs` + spine + any in-repo links to the old
   path; rebuild.

### `remove-topic`

1. Confirm the slug with the learner.
2. Remove its line from `topics.list`; refresh `# Topic Docs` + derived spine.
3. Move `topics/<slug>.md` to
   `knowledge/artifacts/topic-research/removed-<slug>.md` (or delete if the
   learner asks). Rebuild if any chapters remain; if none remain, leave
   `docs/` scaffold with an empty map (do not delete `docs/` unless asked).
4. Journal the removal.

## `journal.md` contract (history)

- Append-only, **dated** entries (this skill wants dates), concise.
- One short heading per session/quiz/review/topic-doc change; skip noise.
- Record: what was covered, scores, weak/strong points, decisions, next action
  (topic-doc: slug, status, build result).

## `notes.md` contract (complementary, optional)

- Free-form scratch for learner + agent (open questions, links, half-ideas).
- Not load-bearing for handoff; fold decided items into `learning.md` and prune.
- Free to edit; exempt from checkpoint cadence.

## Artifacts (`knowledge/artifacts/`)

- `resources/` — chosen books/docs/tools (learner-supplied + agent-vetted);
  large sources distilled into `knowledge/`, not read wholesale each time.
- `topic-research/` — optional packs before stitching a Topic Docs chapter;
  also archived removed chapters (`removed-<slug>.md`).
- `sessions/<date>-<topic>-worksheet.md` — session prompts + learner answers
  (filled before grade; canonical verbatim source).
- `sessions/<date>-<topic>.md` — graded session transcript (links worksheet;
  grades, comments, mental model, lab metadata).
- `quizzes/<date>-<topic>-worksheet.md` — quiz prompts + learner answers.
- `quizzes/<date>-<topic>.md` — graded quiz (links worksheet).
- Keep the learner's answers verbatim so they can revisit and self-assess later.

## Answer worksheets

Pre-written markdown files for graded `learn-session` and `quiz-me` work. The agent
writes prompts; the learner fills **Your answer:** blocks.

**Paths (MUST):**

| Kind | Worksheet | Graded artifact |
|------|-----------|-----------------|
| Session | `knowledge/artifacts/sessions/<YYYY-MM-DD>-<topic>-worksheet.md` | `…/<YYYY-MM-DD>-<topic>.md` |
| Quiz | `knowledge/artifacts/quizzes/<YYYY-MM-DD>-<topic>-worksheet.md` | `…/<YYYY-MM-DD>-<topic>.md` |

**Workflow (MUST):**

1. After teaching the mental model (session) or scoping the quiz, write the
   worksheet with stable item IDs matching the grade table.
2. Tell the learner the repo-relative path; they edit the file and reply when done.
3. Grade from the filled worksheet; record scores in the graded artifact.
4. Do **not** ask for a blank file the learner invents, and do **not** rely on
   chat-only answers for multi-item graded work.

**Hands-on code:** pair the worksheet with `practice/<step-slug>/` when the step
includes `complete-the-code` or `from-scratch` builds; prose answers stay in the
worksheet.

Template: [`templates.md`](templates.md) — `*-worksheet.md`.

## Portability

`learning.md` + `journal.md` are the whole handoff; assume a fresh agent, new
machine, no chat memory. `knowledge/`, `docs/` (when present), and `notes.md`
enrich but must not be required to resume graded practice.

- Self-contained truth; repo-relative paths; verifiable evidence (a new session
  can re-run the check or re-pose the exercise).
- `# Next Steps` names the safest next learning action for a newcomer.
- Project Lab: portable `# Project Lab` (kind, remote/clone recipe,
  `relevant-paths`, branch prefix, guide-spine status). Absolute lab paths live
  only in `notes.md`; on resume re-resolve (ask / existing checkout) or
  rebind/reclone/detach — never invent a path.
- Topic Docs: when `docs/` exists, `topics.list` (order) + `# Topic Docs`
  (metadata) + `docs/topics/` bodies are enough to list and rebuild; regenerate
  the spine from the registry write path.

## Update cadence

- Update `learning.md` at checkpoints: after a session/quiz/review, on a
  mastery change, on curriculum change, after topic-doc add/update/remove,
  before pausing.
- Append one dated journal entry per session/quiz/review/topic-doc change.
- `notes.md` is free scratch (exempt). Sync durable items into `learning.md`.
- Always sync before `pause-work` or handing off.

## List / details output

- **List** learning activities: default show `Active` / `Maintaining` / `Paused`
  (exclude nothing by status unless asked); recurse into `learning/`; build a
  table from the first ~10 lines (title/slug/status/mode/level). Prefer `rg`.
- **Details** (no resume): show full path + first ~20 lines of `learning.md`, stop.

## Planning quality bar

(applies to create and `replan-learning`)

- **Motivation + level first**: why now, current level, target, time budget,
  learning style.
- **Foundations rule (MUST)**: agree the core mental models up front; they anchor
  the whole curriculum and are reinforced every session.
- **Mental-model rule (MUST)**: frame each curriculum step as a mental model with
  when-to-use / what-to-expect / what-NOT-to-expect / how-it-relates, projected by
  a story, diagram, analogy, or catchphrase.
- **Incremental rule**: curriculum is ordered small steps, each with practice and
  concrete evidence, each tied back to the foundations.
- **Project Lab (when applicable)**: choose binding kind; ask submodule/path
  location (user-chosen; sharable); seed `relevant-paths`; plan guide spine via
  `dev-guides`; keep absolute paths out of `learning.md`.
- Grill vague input: scope in/out, prerequisites, target depth, evidence of done.
- Use `grill-me` when attached or when a fuller design grill is wanted.
- Define resources and what goes to `knowledge/artifacts/resources/` vs distilled into
  `knowledge/`.
- Plan the projection strategy: which stories/diagrams/analogies/catchphrases
  will make each mental model stick; mnemonics serve the models, not vice versa.
- Self-review curriculum for gaps, missing evidence, and missing basics ties.

Required first prompt (motivation, or equivalent):
> Before the plan: why learn this now, what's your current level, target outcome,
> and time budget — and how do you learn best?

Required foundations prompt (or equivalent):
> What are the core mental models (basic principles) of this subject we should
> pin as Foundations and reinforce every session — and for each, when to use it,
> what to expect, what it is not, and how it relates to nearby ideas?

Required Project Lab prompt when a repo/path is in play (or equivalent):
> Project Lab: binding `in-repo` | `submodule` | `path`? Where is (or will) the
> checkout live? Remote/clone ref? Which subtrees are in-scope for this learning
> (`relevant-paths`)?

## `replan-learning`

Use on a major curriculum/scope change (minor edits do not need it).

1. Remind strong model.
2. Re-run the Planning quality bar: motivation/level, foundations, curriculum.
3. Rewrite `# Curriculum` and affected sections; preserve mastery/progress history.
4. If status is not `Planning`, reopen to `Planning` and journal the reason (dated).
5. File review + `approve-plan` before the next session.

## `approve-plan`

1. Validate the curriculum is written and reviewed.
2. If `# Project Lab` is present: confirm binding fields + seeded `relevant-paths`;
   ensure the guide spine for those paths is created/audited via `dev-guides` (or
   explicitly deferred with `guide-spine: pending` and `# Next Steps` pointing at
   guide work). When the spine is ready, set `guide-spine: accepted` and journal it.
   Planning-time acceptance of the lab spine is part of this keyword — no separate
   lab keyword.
3. Set `status` to `Approved`.
4. Append a dated journal entry (curriculum approved; lab spine note if any).
5. Note planning is done (learner may switch to a lighter model for sessions).
6. Ask the learner to run `learn-session` to begin (or finish guides first if
   `guide-spine: pending`).

## `pause-work` / `resume-work`

- `pause-work`: sync `learning.md`, set `status` `Paused`, append a dated journal
  entry with a Resume Hint, present a short summary. topic-doc keywords remain
  available while `Paused`; tutor sessions do not until `resume-work`.
- `resume-work`: read `learning.md` only, then recent `journal.md`. Output a
  concise resume summary (mode, goal, foundations, mastery, last covered, weak
  spots, next action; Project Lab / Topic Docs if present). If the lab path is
  missing, offer rebind/reclone/detach. If `Paused`/`Active`, wait before a
  **tutor** session (`learn-session`). topic-doc work may continue without that
  wait. Remind strong model if next is tutor planning/replan.

## `imported-learning`

Adopt a `learning.md` + `journal.md` brought from elsewhere.

1. Locate the pair (ask if ambiguous); treat files as sole truth.
2. Read `learning.md` fully, then recent `journal.md`.
3. Verify progress: re-pose a sample of milestone evidence exercises/quizzes;
   note drift between claimed mastery and demonstrated mastery.
4. Orientation summary: goal, foundations, claimed vs verified mastery, covered
   vs remaining, gaps, safest next action.
5. Place files under `<learning-root>/<slug>/`, reconcile drift, set
   `status` to `Planning` (or `Approved` if approved now). Append a dated import
   journal entry. Do not run a session until `approve-plan`.

## `query-work` / `no-query-work`

- `query-work`: read-only mode; answer questions, make no file/state changes.
  `list-topic` is allowed. Mutating topic keywords are not. Lasts until
  `no-query-work` or session end.
- `no-query-work`: exit; changes allowed again.

## Token economy

- Keep `learning.md` and `journal.md` lean; they load on resume.
- Distill big resources into `knowledge/`; link, don't dump.
- Prefer concise bullets; delete stale prose when rewriting `learning.md`.
