# Rendering — authoring and pitfalls

Read this for report/deck PDF outline, tables, body type, and engine traps. Browser: `references/browser.md`. Shared Typst table/`raw` rules live in `templates/style-overrides.typ`.

## PDF bookmarks follow Markdown headings only

- Each Markdown H1 is a top-level bookmark peer. A later H1 must not nest under a previous H1.
- Prose, a bold lead-in, or a paragraph must not become a parent bookmark.
- An H2 nests only under its H1. An H3 nests only under its H2.
- Prefer ASCII-only text in Markdown headings that become bookmarks (no arrows, em dashes, or other non-ASCII). Put symbols in body prose.

## Tables

- Table header cells must not look like section titles. Theme styles headers for scanability without the navy-bold chapter look. Do not fake chapters with bold table-looking lines.
- Allocate column width by content need (not sparse-wide / dense-narrow defaults). Wrap cell text instead of spilling.
- Long tokens (about 40+ characters, e.g. long function names) must stay inside the cell via wrap or break and smart column fractions.
- Plain Markdown pipe tables are fine when columns are short and even. When Markdown alone is weak, use a fenced `{=typst}` `#table` with explicit `columns: (...fr...)` fractions sized to content, and keep long identifiers breakable in-cell. Match shared rules in `templates/style-overrides.typ`.
- When a table stays badly unbalanced after width and wrap fixes, you may suggest a list instead; the user decides.
- Inline code in table cells: shared `apply` must not use vertical outset on inline `raw` (light fill, small radius, horizontal inset only).

## Body type

- Report/document body default is **8pt** (`fontsize: 8pt` in report YAML / `report-text-size` in tokens). Deck/slide sizes stay on current theme defaults.

## Pandoc Markdown → Typst

- Use `--standalone`. Pass before-body that runs `#show: apply` after importing the style function. Pandoc's default Typst template sets `#set table(stroke: none)`.
- Section numbers: YAML `section-numbering: "1.1"` (or `-V`) with `--standalone`.
- Table caption: a line that starts with `: ` immediately after the table. Figure caption: image alt text.
- Do not write `@label` in Markdown for a figure cross-ref — Pandoc treats `@name` as a citation.
- Raw Typst: fenced `{=typst}` with `--from markdown+raw_attribute`. Import helpers in before-body.
- Code boxes and line numbers require `#show: apply`.

## Typst styles

- Tokens: `templates/theme/tokens.typ`. Report chrome: `templates/theme/report.typ`. Deck: `templates/theme/deck.typ` + Touying metropolis.
- Export styles as `#let apply(body) = { …; body }` and `#show: apply`. `#include` of rule-only files does not style following content; bare `#import` does not apply rules.
- **Pandoc chrome:** put page setup in `--include-in-header` (`templates/pandoc-page.typ`); body style + `apply` in `--include-before-body` (`templates/pandoc-before.typ`). A `#set page` / `report-setup` after Pandoc's title float starts a blank first page. Match YAML `mainfont` / `codefont` / `fontsize` / margins. Pass `--font-path` for Fira.
- Number code lines inside `#show raw.where(block: true)` by iterating `it.lines` (do not wrap each `raw.line` in `box(width: 100%)` under justified body). Keep code `justify: false`.
- Cross-refs in Typst: `@label` once the label exists. Do not write `Table @tools`. Bibliography: `#bibliography("refs.bib", style: "ieee")`.

## Diagrams

- Prefer Fletcher / Chronos / CeTZ as vectors. Size with `fit-box` / `fit-image` from `templates/style-overrides.typ` (no hard-coded `scale(72%)`). Optional PNG: `typst compile --format png --ppi 300` only when required.
- Keep flowchart edge labels off edges that enter a node; use free labels or a legend.

## Touying decks

- `@preview/touying` + metropolis; map `secondary` = navy, `primary` = saffron. Flat deck: `config-common(new-section-slide-fn: none)`. Title: `pitch-title-slide`. Run `#show: apply` inside `config-methods(init: …)`.

## Done checklist

1. Report PDF: outline peers match H1s; ASCII headings; ruled table; wrap/break; 8pt body; code box; citations/bibliography when needed.
2. Deck PDF: 16:9; shared table/code styles; vector diagrams fit the slide.
3. Styles via `#show: apply`, not `#include` of rule-only files.
