# Mode pack — topic-doc

Load only after the learner confirms `topic-doc` (ask-mode). Owns the **doc
track** (`doc.md` + `docs/`). Shared Goal / Foundations / References stay in
`learning.md`. Soft sync with tutor is user-driven only — do not auto-offer or
auto-rewrite the other track.

## Track file (`doc.md`)

Create on first confirm of this mode if missing. Status: `Idle` | `Active` |
`Paused`. Chapter draft/ready lives in the registry rows, not as track status.
Seed from `templates.md` — `doc.md`. Set track `Active` when authoring; `pause-work`
sets `Paused` on this file only.

## Keywords (this mode)

`add-topic`, `list-topic`, `update-topic`, `remove-topic`, `reorder-topic`,
`rename-topic`. Wrong-mode: refuse and prompt `topic-doc` or `help`.

## Procedure

Registry, scaffold, authoring, build: [`policy/topic-docs.md`](../policy/topic-docs.md).
Shapes: [`templates.md`](../templates.md). Chapter bodies follow SKILL.md
**Learning principles** (+ `conventions.md` when present).

## Boundaries

- No `docs/` until first `add-topic`. Formats: `report` + `html` only via
  [`dev-doc`](../../dev-doc/SKILL.md).
- Registry metadata lives in `doc.md` (not `learning.md`).
- Lab path/symbol citations OK when Project Lab is bound; heavy locate/trace/
  patch practice → switch to `tutor-me`.
- Tutor Planning/Paused does **not** block topic keywords.
