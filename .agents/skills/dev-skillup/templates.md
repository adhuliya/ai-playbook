# skillup templates

## Directory layout

Default learning root: `.dev-notes/learning/`. If
`.dev-notes/learning/skillup.dir.txt` exists, resolve that relative path first
(see skillup Storage). Layout below is under the resolved **learning root**.

```text
<learning-root>/<slug>/
    learning.md                  # shared definition only
    doc.md                       # topic-doc track (on first topic-doc confirm)
    tutor.md                     # tutor-me track (on first tutor-me confirm)
    journal.md
    conventions.md               # optional global styles for this slug's docs/tutorials
    notes.md                     # optional; complementary notes
    docs/                        # optional Topic Docs (dev-doc report+html)
        report.md                  # YAML + derived spine/TOC
        topics/<topic-slug>.md     # one chapter per topic (no YAML)
        topics.list                # order source of truth
        preview/report-browser.md  # stitched MD for HTML preview
        scripts/build.sh
    knowledge/                 # see `dev-knowledge` skill + skillup Knowledge library
        knowledge.md           # root index
        essentials.md            # skillup: daily-use 20%
        lab-maps/                # optional; Project Lab breadcrumbs
        <topic>/knowledge.md   # optional subtree indexes
        <topic>/<concept>.md
        cheatsheets/<focus>.md
        artifacts/
            resources/
            topic-research/        # optional packs / removed chapters
            quizzes/<date>-<topic>.md
            quizzes/<date>-<topic>-worksheet.md
            sessions/<date>-<topic>.md
            sessions/<date>-<topic>-worksheet.md
    learning/<child>/            # optional children (max depth 2)
```

## learning.md

Shared overall definition only. Keep the metadata table in the **first ~10
lines** so listing stays greppable. No global `status` — per-track status lives
in `doc.md` / `tutor.md`. `mode` = last confirmed focus.

```markdown
# <Human Title>

| Key | Value |
|---|---|
| mode | topic-doc |
| slug | learn-x86-asm |
| level | beginner |
| notes | |

# Goal

<Target outcome and why it matters now.>

# Project Lab

Optional. Only when learning against a codebase. Place after Goal. Absolute
machine paths go in `notes.md`, not here.

| Key | Value |
|---|---|
| binding | in-repo \| submodule \| path |
| remote | <clone URL or (none)> |
| default-ref | <branch/tag/commit or (default)> |
| lab-path-rel | <notes-home-relative path when binding=submodule; else (n/a)> |
| branch-prefix | skillup/<slug>/ |
| guide-spine | pending \| accepted |
| relevant-paths | `<path1>`, `<path2>`, … (seed; grow with curriculum) |

Notes: <clone recipe; shared-with other slugs; guide acceptance summary>.
Lab maps: `knowledge/<…>` (session-grown). Local absolute path: see `notes.md`.

# Foundations

Pinned **few** core models (per SKILL.md Learning principles). Near-fixed after
tutor planning (major change = `replan-learning`).

| Mental model | Essence (when / why / how / not / relates) | Last reviewed |
|---|---|---|
| <core model A> | <one-line: when, why, how, what it is not, nearby> | YYYY-MM-DD |
| <core model B> | <one-line essence> | (unreviewed) |

# References

- resources: see `knowledge/artifacts/resources/`
- knowledge: `knowledge/knowledge.md`
- conventions: `conventions.md` (skill defaults unless customized)
- project lab: see `# Project Lab` (guides live under the lab’s `.dev-notes/dev-guides/`)
- tracks: `doc.md` (topic-doc), `tutor.md` (tutor-me)
- <docs, courses, related slugs>
```

## doc.md

Topic-doc track. Create on first `topic-doc` confirm. Status: `Idle` | `Active`
| `Paused`. Chapter draft/ready is per registry row.

```markdown
# Topic Docs — <Human Title>

| Key | Value |
|---|---|
| status | Idle |
| path | docs/ |
| formats | report, html |
| next | <safest next doc action or (none)> |

# Registry

Optional until first `add-topic`. Row order MUST match `docs/topics.list`.

| Slug | Title | Status | Ties to | Last updated |
|---|---|---|---|---|
| <topic-slug> | <Human title> | draft \| ready | Foundations: <…>; optional note | YYYY-MM-DD |

Build: from `docs/`, `scripts/build.sh` (PDF + stitched `preview/report-browser.md`).

# Notes

<Doc-track notes; optional transfer log when the learner asks to sync with tutor.>
```

## tutor.md

Tutor-me track. Create on first `tutor-me` confirm. Status: `Planning` |
`Approved` | `Active` | `Maintaining` | `Paused`.

```markdown
# Tutor — <Human Title>

| Key | Value |
|---|---|
| status | Planning |
| next | <safest next tutor action> |

# Curriculum

Ordered incremental steps. Each names the mental model it builds, its practice,
its evidence, and how it ties back to the Foundations. Lab steps MAY add a short
tour (file:symbol list) inside `relevant-paths`.

1. [ ] <Step> — model: <mental model> — practice: <exercise type(s)> — evidence: <quiz/solution/explanation ≥ threshold> — ties to: <foundation>
2. [ ] <Step> — model: ... — practice: locate-and-explain \| trace-path \| patch-and-verify — tour: `<file>:<symbol>`, … — evidence: ... — ties to: ...

# Milestones

MECE learning outcomes with concrete evidence; dated when reached.

1. [ ] <Outcome> — evidence: `<check / quiz ≥ X / working solution>` — reached: <YYYY-MM-DD>

# Mastery

Living weak/strong list and per-topic level (evidence-gated).
Levels: novice → learning → solid → mastered.

| Topic | Level | Evidence | Notes |
|---|---|---|---|
| <topic> | learning | <session/quiz ref + score> | <weak/strong note> |

Strong points: <...>
Weak points: <... (targets for reinforcement)>

# Mental Models

Catalog (SKILL.md Mental model spine). Fields below are the schema.

## <Model name>
- When: <situations that call for it>
- Why: <what it predicts / does and why that matters>
- How: <minimal usage / practice pattern>
- Not: <its limits; what it is not>
- Relates to: <nearby models, and how to keep it distinct>
- Projection: <story / diagram (mermaid) / analogy / catchphrase>
- Mnemonics: <optional, serving the model>

# Next Steps

1. <Safest next tutor action>

# Notes

<Tutor-track notes; optional transfer log when the learner asks to sync with docs.>
```

## conventions.md

Optional per-slug **global styles** for documentation and tutorials. Refer to it
whenever docs or tutoring materials are created or modified. Seed on create;
leave as stub when skill defaults apply. See skillup **Activity conventions**
for MAY / MUST NOT.

```markdown
# Conventions — <Human Title>

Global styles and rules for this activity's documentation and tutorials.
Hard gates (modes, evidence, worksheets, registry, Project Lab safety) stay.

| Key | Value |
|---|---|
| status | default \| customized |
| last updated | YYYY-MM-DD |

## Principles

Default: skillup Learning principles 1–7 (verbatim in skill). List only
overrides or emphasis shifts:

- <e.g. Emphasize principle 2–3 (systems I/O) over language drills>
- <e.g. Prefer analogy-heavy projections; lighter tables>

## Documentation style

- Chapter shape: systems \| language-theory \| mixed \| <custom note>
- Diagram / table density: normal \| high \| low
- Citation / source-alignment rules: <how docs stay tied to labs, upstream trees,
  pinned refs, or other sources of truth so later updates stay consistent>
- Other writing norms: <…>

## Tutorial style

- Session bias: <e.g. more locate/trace; fewer from-scratch>
- Depth: <survey \| working fluency \| deep internals>
- Practice norms: <…>

## Domain notes

- Vocabulary / preferred terms: <…>
- Forbidden overfitting traps for this subject: <…>
- Other: <…>
```

## journal.md

Append-only, **dated** entries. Concise; essentials only.

```markdown
# Journal

## YYYY-MM-DD — <session / quiz / review title>

Covered: <topics>. Scores: <ex1 4/5, ex2 3/5>. Weak: <...>. Strong: <...>.
Decisions: <...>. Next: <...>. Transcript: `knowledge/artifacts/sessions/<date>-<topic>.md`.
```

### topic-doc entry shape

```markdown
## YYYY-MM-DD — Topic Docs: add|update|remove|reorder|rename <slug>

Chapter: `docs/topics/<slug>.md`. Status: draft|ready. Ties-to: <…>.
Build: ok|failed. Next: <…>.
```

### pause entry shape

```markdown
## YYYY-MM-DD — Pause: <doc|tutor> — <label>

Track status set to Paused. Progress / remaining. Resume Hint: <best next action>.
```

### import first entry

```markdown
## YYYY-MM-DD — Imported

Imported `learning.md` + `journal.md` from <origin>. Verified mastery vs claims:
<drift found>. Reconciled into current truth.
```

## notes.md

Optional, complementary scratch (learner + agent). Not part of the portable
handoff. Fold decided items into `learning.md` and prune.

```markdown
# Notes

<Complementary context: open questions, links, snippets, ideas. Light
attribution (learner: / agent:) when it helps.>

## Open questions
- <undecided thing>

## Parking lot
- <idea to revisit>

## Project Lab (local only)

- absolute-path: </abs/path/to/checkout>
- last-resolved: <YYYY-MM-DD or unknown>
```

## knowledge/knowledge.md

Root index for the tree (per [`dev-knowledge`](../dev-knowledge/SKILL.md) skill): heading,
fluid body (skillup sections below are conventional, not required by `knowledge`),
trailing `## Index` (Name | Description | Link).

```markdown
# <Subject> — Knowledge

Browse map for the whole subject. Start here.

## Foundations
- [<principle A>](foundations/principle-a.md)
- [<principle B>](foundations/principle-b.md)

## Topics
- [<topic 1>](topic-1/knowledge.md)
- [<topic 2>](topic-2.md)

## Daily use
- [essentials](essentials.md) — the practical 20% for day-to-day work

## Lab maps
- [<lab map>](lab-maps/overview.md) — entry points / tours (only if Project Lab)

## Cheatsheets
- [<focus>](cheatsheets/focus.md)

## Topic Docs
- Multi-chapter reference: `../docs/` (PDF via `docs/scripts/build.sh`; registry in `../doc.md`)

## How to browse
Run `serve-knowledge` ([`dev-knowledge`](../dev-knowledge/SKILL.md) skill), then open the printed URL.

## Index

| Name | Description | Link |
|------|-------------|------|
| essentials | Daily-use 20% | [essentials.md](essentials.md) |
| Foundations | Core principles | [foundations/](foundations/knowledge.md) |
| resources | Source materials | [artifacts/resources/](artifacts/resources/) |
```

## knowledge/lab-maps (optional, Project Lab)

Thin breadcrumbs only — path/symbol → concept; cite lab `dev-guide.md`. Grow from
sessions; do not mirror the tree.

```markdown
# Lab map — <focus>

Learning-relevant orientation. Guides in the lab repo are authoritative for layout.

| Path / symbol | Why it matters | → note | Lab guide |
|---|---|---|---|
| `lib/Foo.cpp` / `Foo::bar` | <one line> | [concept](../topic/x.md) | `.dev-notes/dev-guides/lib/dev-guide.md` |

Tours:
1. <file:symbol> → <file:symbol> — <what to notice>
```

## knowledge/essentials.md (daily-use index)

The practical 20%: per module/command/feature, the most common/important
concepts, combinations, and commands/args. Compact and drillable (a `quiz-me`
target). Grow it as heavily-used constructs are learned.

```markdown
# <Subject> — Essentials

Day-to-day quick reference. The 20% that covers 80% of use.

## <Module / command / feature>
| Item | Common use / combo | Watch out | → note |
|---|---|---|---|
| `<cmd/construct + args>` | <the frequent pattern> | <pitfall> | [details](topic/x.md) |

## <Another module>
| Item | Common use / combo | Watch out | → note |
|---|---|---|---|
| `<...>` | <...> | <...> | [details](...) |
```

## knowledge note (atomic, cross-linked)

```markdown
# <Concept>

<Crisp explanation. Relate to a Foundation. Fields = SKILL.md Mental model spine.>

- When: <situations>
- Why: <what it does / predicts and why that matters>
- How: <minimal usage / practice pattern>
- Not: <limits; what it is not>
- Relates to: <nearby concepts, kept distinct>

Projection: <story / diagram / analogy / catchphrase>.

Watch out: <common pitfalls>.

See also: [<related note>](../topic/other.md) · [<foundation>](../foundations/x.md)

Source: `artifacts/resources/<file-or-link>`
```

## knowledge/<topic>/knowledge.md (subtree index)

Per-folder index per [`dev-knowledge`](../dev-knowledge/SKILL.md): fluid body + trailing Index.

```markdown
# <Topic>

<One line: what this subtree covers.>

## Notes
Brief pointers (optional prose); durable discovery is the Index below.

## Index

| Name | Description | Link |
|------|-------------|------|
| general-purpose-registers | RAX/RBX/... roles and calling-convention uses | [general-purpose-registers.md](general-purpose-registers.md) |
| flags-register | RFLAGS bits and which instructions set them | [flags-register.md](flags-register.md) |
| addressing | Memory addressing modes | [addressing/knowledge.md](addressing/knowledge.md) |
```

## knowledge/cheatsheets/<focus>.md (cheatsheet)

Focused overview built by `create-cheatsheet`. Compact tables + mnemonics, not
prose. Must be graspable fast; ground groupings in a Foundation.

```markdown
# <Focus> cheatsheet

Focus: <what this covers>. Foundation: <the principle it rests on>.

## Constructs / commands
| Item | Does what | Watch out | Mnemonic |
|---|---|---|---|
| `<cmd/construct>` | <one line> | <pitfall> | <memory aid> |

## Key arguments / flags
| Flag | Meaning | Mnemonic |
|---|---|---|
| `-x` | <one line> | <aid> |

## Principles to remember
- <principle> — <mnemonic/analogy>

## Quick example
\`\`\`text
<tiny worked example>
\`\`\`

See also: [<fuller note>](../topic/concept.md)
```

## knowledge/artifacts/sessions/<date>-<topic>-worksheet.md

Pre-written prompts for `learn-session` graded practice (and foundations recall
when included). Learner fills **Your answer:** blocks; agent grades from this file.

```markdown
# Worksheet — <Topic>

| Key | Value |
|---|---|
| activity | cmake-cpp |
| type | learn-session |
| date | YYYY-MM-DD |
| curriculum step | <n> — <short title> |
| status | open \| filled |
| graded artifact | [sessions/<date>-<topic>.md](<date>-<topic>.md) |

**Instructions:** Fill each **Your answer:** block below. Save the file, then tell
the agent you are done. Do not peek at graded artifacts until after submit.

---

## 1. Foundations recall

### 1.A — <short label>

<prompt text>

**Your answer:**



### 1.B — <short label>

<prompt text>

**Your answer:**



---

## 3. Graded practice

### 3.1 — <exercise type> — <short label>

<prompt text>

**Your answer:**



### 3.2 — complete-the-code

<prompt + starter fence if any>

**Your answer:**



---

## Hands-on (optional)

If this step edits code under `practice/<step-slug>/`, note paths here:

- Code: `practice/<step-slug>/…`
- Build oracle: <command or (conceptual only)>
```

Same shape for quizzes at `knowledge/artifacts/quizzes/<date>-<topic>-worksheet.md`
(`type: quiz-me`; omit curriculum step).

## knowledge/artifacts/sessions/<date>-<topic>.md

Full session transcript; keep the learner's answers **verbatim** (source:
linked worksheet).

```markdown
# <YYYY-MM-DD> — <Topic> session

**Worksheet:** [sessions/<date>-<topic>-worksheet.md](<date>-<topic>-worksheet.md)

## Foundations recall
Q: <...>  A (learner): <verbatim>  — <grade + comment>

## New concept
Level 0 / E2E open: <one-line macro map or Foundations place>
<mental model built (when/why/how/not/relate) + projection offered>

## Exercises
### 1. <type> — <prompt>
Answer (learner): <verbatim>
Grade: <n>/5 — <comment>

### 2. patch-and-verify — <intent>
Branch: <actual-branch-name>
Oracle: agent-review \| diff-hint \| test/build
Runner: agent \| learner \| either
Success criterion: <plain language>
Diff summary: <files touched / key hunks>
Oracle result: <output or agent-review notes; or build verification pending>
Answer (learner): <verbatim notes / what they changed and why>
Grade: <n>/5 — <comment>

## Review
Weak: <...>  Strong: <...>  Mastery update: <topic → level>  Next: <...>
E2E close: <restate Level 0 / Foundations map; what opened vs still black-box>
Lab: paths/symbols opened: <...>; guides touched: <...>; guide factual fixes: <none|list>
```

## knowledge/artifacts/quizzes/<date>-<topic>.md

```markdown
# <YYYY-MM-DD> — <Topic> quiz

**Worksheet:** [quizzes/<date>-<topic>-worksheet.md](<date>-<topic>-worksheet.md)

Scope: <...>  Result: <total>/<max>

### 1. <prompt>
Answer (learner): <verbatim>
Grade: <n>/5 — <comment>

## Summary
Weak: <...>  Strong: <...>  Mastery update: <...>
```

## List output (agent → user)

Per-track status when the track file exists; `—` when not created yet.

```markdown
| slug | level | mode | doc | tutor | notes |
|---|---|---|---|---|---|
| learn-x86-asm | beginner | topic-doc | Active | — | 3 chapters |
| spanish-a2 | intermediate | tutor-me | Idle | Maintaining | weekly refresh |
```

## Details output (no resume)

1. Full path to `learning.md`
2. First ~20 lines of that file
3. If present: status line from `doc.md` / `tutor.md` metadata
4. Stop — user opens the files for the rest

## help output (agent → user)

```markdown
# skillup help

**Activity:** <slug> · **Mode:** topic-doc | tutor-me
**Tracks:** doc=<Idle|Active|Paused|—> · tutor=<Planning|Approved|Active|Maintaining|Paused|—>

| Mode | For |
|---|---|
| `topic-doc` (default proposal) | Readable multi-chapter reference under `docs/` (`doc.md`) |
| `tutor-me` | Graded practice: curriculum, sessions, quizzes, mastery (`tutor.md`) |

## Commands now (<current mode>)
- <exact keywords for this mode>

## Switch
- `topic-doc` — author the reference
- `tutor-me` — practice / quiz
- `help` — this guide

Confused? Docs = the map you maintain. Tutor = exercises with scores. Same
activity folder; tracks stay independent unless you ask to carry something across.
```

## docs/report.md (Topic Docs root spine)

YAML frontmatter comes from the `dev-doc` report scaffold. Body is spine only —
do not inline chapter bodies.

```markdown
# How to use this note

Working map for this learning journey. Read the spine, then open one topic
chapter at a time. Each chapter follows SKILL.md Learning principles (open and
close on the end-to-end picture).

# Topic map

1. [<Title A>](#title-a) — <one-line role>
2. [<Title B>](#title-b) — <one-line role>
```

## docs/topics.list

One path per line, relative to `docs/`, in build order. `report.md` is always
first on the pandoc command line and is **not** listed here.

```text
topics/tools-tour.md
topics/core-model.md
```

## docs/topics/<topic-slug>.md (chapter)

Peer top-level chapter; **no YAML frontmatter**. Follow SKILL.md Learning
principles (Scale the shape + Apply).

### Systems / codebase shape

```markdown
# <Topic title>

<One paragraph: when / why this topic matters; tie to Foundations.>

## Level 0 — end-to-end

<Data/control flow and boundaries of the primary components.>

| Component | Inputs | Outputs | Core transformation / logic |
|---|---|---|---|
| <name> | <…> | <…> | <…> |

Diagram: <mermaid or typst figure — structure/flow>

## Level 1 — <sub-component>

Same contract shape; defer implementation detail until the macro map is clear.

| Inputs | Outputs | Core transformation / logic |
|---|---|---|
| <…> | <…> | <…> |

## Mental model

- When: <situations>
- Why: <problem it solves / what to expect>
- How: <minimal usage sketch / CLI / API>
- Not: <limits>
- Relates to: <nearby models / Foundations>

Projection: <story / diagram / analogy / catchphrase>

## Quick learning tips

- <tip that prevents a common stuck point>
- <tip that reinforces the mental model>

Watch out: <pitfall>.

## End-to-end check

<Restate the Level 0 map: what stayed black-box, what this chapter opened, how
the model hangs on the skeleton.>

See also: <related chapter or knowledge note>
```

### Language / theory / drill shape

```markdown
# <Topic title>

<One paragraph: when / why; tie to Foundations. Open the Foundations map.>

## Mental model

- When: <…>
- Why: <…>
- How: <minimal practice pattern>
- Not: <…>
- Relates to: <…>

Projection: <story / diagram / analogy / catchphrase>

## Table / map

| Item | Meaning | Watch out |
|---|---|---|
| <…> | <…> | <…> |

## Quick learning tips

- <tip>

## End-to-end check

<Restate where this sits on the Foundations map and what remains for later.>
```

## docs/scripts/build.sh — report + HTML stitch (patch after scaffold)

After `dev-doc` scaffold, patch `run_report` to (1) build the PDF from
`report.md` + `topics.list`, then (2) regenerate stitched
`preview/report-browser.md` from the same inputs. Bash-3-safe loop (macOS
`/bin/bash` has no `mapfile`):

```bash
topic_inputs() {
  inputs=(report.md)
  if [[ -f topics.list ]]; then
    while IFS= read -r line || [[ -n "$line" ]]; do
      [[ -z "${line// }" ]] && continue
      inputs+=("$line")
    done < topics.list
  fi
  printf '%s\n' "${inputs[@]}"
}

stitch_preview_md() {
  mkdir -p preview
  : > preview/report-browser.md
  while IFS= read -r f; do
    [[ -f "$f" ]] || continue
    cat "$f" >> preview/report-browser.md
    printf '\n\n' >> preview/report-browser.md
  done < <(topic_inputs)
}

run_report() {
  inputs=()
  while IFS= read -r f; do inputs+=("$f"); done < <(topic_inputs)
  pandoc "${inputs[@]}" --standalone --pdf-engine=typst \
    --pdf-engine-opt=--font-path --pdf-engine-opt="$FIRA" \
    --include-in-header=pandoc-page.typ \
    --include-before-body=pandoc-before.typ \
    --from markdown+raw_attribute \
    -o report.pdf
  stitch_preview_md
}
```

PDF is the page-faithful book; `preview/report-browser.md` is the matching
stitched MD for the HTML preview source selector.

## list-topic output (agent → user)

```markdown
| slug | title | status | ties-to | path | last updated |
|---|---|---|---|---|---|
| tools-tour | Day-to-day tools | ready | Foundations: IR-centric map; curriculum: 1 | docs/topics/tools-tour.md | YYYY-MM-DD |
```
