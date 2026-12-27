# Knowledge curation

Read `navigation.md` for the shared tree contract. For kinds 2–3, also read `ingestion.md`.

## Reserved commands

| Keyword | Action |
|---------|--------|
| `add-knowledge` | Kind-1 small ingest end-to-end, or start/detect larger ingest |
| `chunk-knowledge` | Stage 1: plan + fill `artifacts/ingest/<id>/` (pause/resume) |
| `integrate-knowledge` | Stage 2: batch of `ready` chunks → placement grill → drafts → write tree |
| `refine-structure` | Tree-only reshape (grill → plan → apply); no new ingest required |

Infer when intent is clear; prefer the keyword when resuming across chats.

## Target tree

Infer from context (active **skillup** / named path). If ambiguous: list matches and ask — never guess.

Bootstrap: `knowledge/knowledge.md` (per `references/navigation.md`) + `knowledge/artifacts/`.

## Engagement gates (MUST stop for the user)

| Gate | When |
|------|------|
| Kind + target tree | If ambiguous |
| Stage-1 **chunk plan** | Always before fill |
| Mark chunk(s) **ready** | Always (user confirms or edits first) |
| Stage-2 **batch + placement** | Always (`refine-structure`-style grill) |
| Specialist note drafts before write | First batch on a tree/ingest: yes; later: plan + write unless user objects |
| `refine-structure` | Full grill (existing) |

Chunk **bodies**: review in waves after a fill pass (or on request) — not every paragraph.

## Resource kinds

| Kind | What | Path |
|------|------|------|
| **1 — small** | Fits one comfortable context (soft judgment; ask if unsure) | `add-knowledge` end-to-end; **no** ingest dir |
| **2 — TOC** | PDF/HTML/md with TOC or linked sub-pages | `chunk-knowledge` → `integrate-knowledge` |
| **3 — no-TOC large** | e.g. papers without a usable TOC | Invent provisional TOC **with the user**, then same as kind 2 |

Store originals under `knowledge/artifacts/resources/`. Pure verbal facts: notes only (no empty artifact).

## `add-knowledge` (kind 1)

1. Light grill (what to capture, boundaries, where it fits).
2. Navigate via Indexes — do not read every note.
3. Store file under `artifacts/resources/` if any; distill.
4. Atomic notes (kebab-case); Mermaid when a diagram clarifies; subfolder at ~3–5+ related notes; every folder gets `knowledge.md`.
5. Update Indexes up the tree; link notes ↔ artifact.
6. Report paths written.

If the source is not kind 1, switch to `chunk-knowledge` (ask when unsure).

Do not dump sources verbatim into notes.

## `refine-structure`

1. **Grill** ([`dev-grill`](../../dev-grill/SKILL.md)): concepts, boundaries, better shape.
2. Propose short plan (moves, splits, merges, folders, link rewires).
3. Wait for approval; apply.
4. Refresh touched `knowledge.md` files; keep links valid; single `artifacts/` at tree root.

Standalone reshape — also the **style** of the integrate placement gate (without requiring a separate keyword during integrate).
