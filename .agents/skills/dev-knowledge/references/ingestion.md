# Staged ingestion

Read `curation.md` for gates, resource kinds and target selection.

## Staging layout

```text
knowledge/artifacts/ingest/<ingest-id>/
  manifest.md
  chunks/
    01-<slug>.md
    02-<slug>.md
```

Keep finished ingests for provenance unless the user asks to prune. Resume via `manifest.md` (and the curation commands) — **not** via ordinary navigation, which MUST ignore `artifacts/ingest/`. While open, this skill MAY track the ingest in `manifest.md` only; do not rely on root Index links for discovery under `knowledge` browse.

### `manifest.md`

```markdown
# Ingest: <ingest-id>

- **status:** planning | filling | integrating | done | abandoned
- **source:** `artifacts/resources/<…>` (and/or URL)
- **kind:** toc | no-toc
- **target tree:** <path to knowledge/>

## Plan
| id | slug | source locus | status | notes |
|----|------|--------------|--------|-------|
| 01 | intro | §1 / pp.1–12 | pending \| ready \| integrated | |

## Batches
- <batch-id>: chunks 01–04 → integrated (paths written…)

## Open questions
- …
```

No dates by default. Plan: **one row per chunk**. Batches: append-only.

### Chunk file

Header (ingest id, locus, status) + extract body. Not final atomic notes. If a planned slice is still too large, **split the chunk in Stage 1**.

## Sub-agents + context (MUST for kinds 2–3)

Launch general-purpose sub-agents (unless a better type fits). Parallel fillers/drafters: background, together in **one** message where the harness allows. Prompts MUST be self-contained — follow [`subagent-contract.md`](subagent-contract.md). Harness mapping and fallbacks: `.agents/rules/dev-main.md` (harness-neutral terms).

| Role | Writes files? | Job |
|------|---------------|-----|
| **Scout / plan** | No (main updates manifest after user approves) | TOC or sampled headings → proposed Plan rows |
| **Chunk filler** | **Yes** — only assigned `chunks/0N-*.md` | Fill one chunk (or small fixed group) from source locus |
| **Note drafter** | **No** | One ready chunk → one or few atomic note drafts |
| **Main** | Notes, all `knowledge.md`, `manifest.md`, orchestration | Placement spine, conflict resolution, Index updates |

Never dump the whole resource into one agent. Prefer path/locus-bounded reads and `rg`.

## `chunk-knowledge` (Stage 1)

1. Resolve/create `ingest-id`; store/find source under `artifacts/resources/`.
2. Kind 3: invent provisional TOC **with the user**.
3. Scout proposes Plan table → **user approves/edits** (hard gate).
4. Fan out chunk fillers for pending rows; fillers write `chunks/*.md`.
5. Wave-review chunk bodies with the user as needed.
6. User marks selected chunks **ready** (hard gate).
7. Leave ingest `status: filling` until nothing pending (or user pauses); resume later from `manifest.md`.

Resume: read `manifest.md` only first; continue from pending/ready rows.

## `integrate-knowledge` (Stage 2)

1. User selects a **batch** of `ready` chunks (hard gate).
2. **Placement grill** (`refine-structure`-style): folders, note titles, merges with existing notes — learning pass for the user.
3. Main (or Scout) produces assignment list: chunk → target paths / merge targets.
4. Fan out note drafters; collect drafts.
5. On first batch (or when asked): show drafts; then main writes notes + Indexes.
6. Mark those chunks `integrated`; append Batches log; refresh note Indexes; set ingest `done` when nothing remains.
