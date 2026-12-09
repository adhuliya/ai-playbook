# Topic Docs policy

Primary deliverable in **topic-doc** mode: multi-chapter personal reference under
`docs/` via [`dev-doc`](../../dev-doc/SKILL.md) formats **report + html only**.
Track status and registry metadata live in `doc.md` (see mode pack
`modes/topic-doc.md`). Chapters follow **Learning principles** as modified by
`conventions.md` when present. Do not duplicate full chapter bodies into
`knowledge/`; link from the knowledge index when useful.

## Soft sync with tutoring

Tracks are independent. Carry items doc↔tutor only when the learner asks. Do
not auto-offer `update-topic` from sessions, auto-rewrite the other track, or
require ties-to. Optional ties-to / transfer notes may live in `doc.md` when
useful.

## Registry (single writer path) (MUST)

Three views, one write path — never edit one alone:

| Artifact | Role |
|---|---|
| `docs/topics.list` | **Order source of truth** (build order; one path per line) |
| `doc.md` `# Registry` | **Metadata** (slug, title, status, ties-to, last updated); rows in `topics.list` order |
| `docs/report.md` topic map | **Derived spine** — regenerate from `topics.list` + metadata on every mutating topic command |

On conflict: repair from `topics.list` + chapter files, then rewrite `# Registry`
rows and the spine. Do not invent order from the metadata table.

**Chapter files:** body only — no YAML frontmatter on `topics/*.md`. Unique peer
`#` H1 titles across chapters.

## Layout

```text
docs/
  report.md
  topics/<topic-slug>.md
  topics.list
  preview/report-browser.md
  scripts/build.sh
  …
```

Template skeletons: [`templates.md`](../templates.md).

## Scaffold (first `add-topic` only)

When `docs/` is missing:

1. Invoke [`dev-doc`](../../dev-doc/SKILL.md): scaffold at
   `<learning-root>/<slug>/docs` with `--formats=report,html` only.
2. Create `docs/topics/` and empty `docs/topics.list`.
3. Rewrite `docs/scripts/build.sh` so (a) `run_report` pandocs `report.md` then
   every non-empty line of `topics.list` (bash-3-safe loop; see templates), and
   (b) after PDF, regenerate `preview/report-browser.md` from the same inputs.
4. Replace scaffold sample body in `report.md` with how-to-use + empty topic map.
5. Ensure `doc.md` exists; seed `# Registry` (empty table ok) and set track
   status `Active` while authoring.

## Build outputs (MUST)

- **PDF** (`report.pdf`): stitched book — primary readable deliverable.
- **HTML preview**: after every successful topic build, regenerate
  `preview/report-browser.md` from `report.md` + `topics.list`.

## Authoring flow (`add-topic` / `update-topic`) (MUST)

1. Read `conventions.md` when present. Confirm focus and depth (optional
   ties-to note in `doc.md` `# Registry` when useful).
2. If Project Lab is bound and relevant: prefer the lab pin + official docs;
   sparse path+symbol citations (no line numbers).
3. Optional research pack at
   `knowledge/artifacts/topic-research/<topic-slug>.md` when large; stitch into
   the chapter — packs are not the shipped product.
4. Write/revise `topics/<topic-slug>.md` per SKILL.md **Learning principles**
   (Scale the shape + Apply) and `conventions.md` when present. Use chapter
   skeletons in `templates.md`.
5. Registry update: `topics.list`, `doc.md` `# Registry`, derived spine.
6. Build PDF + regenerate stitched preview. Fix failures before claiming done.
7. Dated journal line; link from `knowledge/knowledge.md` when useful.
