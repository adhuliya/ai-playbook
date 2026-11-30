# dev-doc skill

| Key | Value |
|---|---|
| status | Active |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | dev-doc-skill |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | M9 green (RU12). Evidence: verify.sh m9 + all. Next: mark-completed. |

# Goal

A skill revises a report in Pandoc Markdown through Typst and a deck in Typst + Touying, offers four starter kinds used one at a time, supports page-faithful PDF for reports and decks plus structured HTML browser preview for reports only, allows cites and cross-refs to figures/tables/sections/bibliography, loads skill files only as needed per task, and exports LaTeX, DOCX, and Google Docs as structure only (RD1–RD9). Report PDFs keep strict Markdown→bookmark hierarchy, distinct table headers, content-aware wrapping tables, no inline-code y-outset overlap, ASCII bookmark headings, and 8pt body default (RD10); decks keep current slide type sizes.

# Scope

The skill covers revision and four starter kinds. A work starts with one kind and adds others when asked. Browser notes cover Typst PDF (reports and decks) and Markdown→HTML for reports (bind `0.0.0.0`). Decks have no HTML/PNG viewer in the skill. Cross-ref and cite syntax is documented (cite vs label). Skill files are split per task. LaTeX, DOCX, and Google Docs are explicit structure exports. Skill code lives under `.agents/skills/dev-doc/`. Aparajit processor, RTOS, and PX4 work stays out of scope. RU12 stay-on-slug work is theme/templates/`references`/`SKILL.md` polish for outline, tables, inline code, and report 8pt — not a new product line.

# Background and Special Notes

Pandoc + Typst for reports; Typst + Touying for decks (DC01 / DC12). Usage facts in REF1–REF16. Render lessons in `artifacts/rendering-pitfalls.md` (mirrored in skill `references/rendering.md`). Default tokens in `artifacts/styling.md` / skill `templates/theme/`. LaTeX full standalone article (DC22). Google Docs via DOCX upload (REF5). Live-doc lessons: table-header look ≠ section titles; no `→`/`—` in bookmark headings; drop inline-code `outset: (y: …)`.

# Current Design

See `spec-design.md`.

# Current Plan

M9 applied RU12 on `.agents/skills/dev-doc/` (theme, lean notes, samples, verify). All milestones checked. Close with `mark-completed`.

# Milestones

- [x] M1: Core router, starters, browser, RD9 polish, install — evidence: `cd .agents/skills/dev-doc && ./scripts/verify.sh m1`
- [x] M2: LaTeX / DOCX / GDocs conversion files — `./scripts/verify.sh m2`
- [x] M3: Sample PDF + structured DOCX e2e — `./scripts/verify.sh m3`
- [x] M4: Rename `dev-doc`, serve UX, rich DOCX — `./scripts/verify.sh m4`
- [x] M5: Precise DOCX, serve assets, feature-intake scaffold — `./scripts/verify.sh m5`
- [x] M6: Scholarly DOCX (bib, captions, sections, lists, xrefs) — `./scripts/verify.sh m6`
- [x] M7: Trim skill tree + harness/scaffold/docs gaps — `./scripts/verify.sh all`
- [x] M8: Purge Marp mentions from skill — `rg -i marp .agents/skills/dev-doc` (empty); `./scripts/verify.sh all`
- [x] M9: Apply RU12 — outline hierarchy, table headers/columns, inline-code outset, report 8pt, lean skill notes — evidence: `cd .agents/skills/dev-doc && ./scripts/verify.sh m9` / `all` → VERIFY OK; table-layout proof under `artifacts/bg/M9/verify/`
  - reads: RD10, DD3, DD7, REF4
  - Fixes PDF bookmark nesting and ASCII heading rule (RU12.2–3, RU12.8); distinct table-header styling (RU12.1); content-aware column width + wrap/break for long tokens (RU12.9); remove inline `raw` y-outset (RU12.6); set report body default 8pt, decks unchanged (RU12.4); rewrite lean skill guidance and drop stale notes (RU12.5). Touches `.agents/skills/dev-doc/templates/` (incl. `style-overrides.typ`, report YAML), `references/rendering.md` / `SKILL.md` as needed, and sample fixtures under `sample/`.
  - tests: TC10 cases — outline-hierarchy; ascii-headings; table-header-style; inline-code-no-y-outset; report-fontsize-8pt; table-column-wrap; skill-lean-notes; e2e sample-regenerate; sub-agent table-layout-proof. Completion: regenerate examples; `./scripts/verify.sh all` (runs prior e2e).

# Next Steps

1. `mark-completed`
2. Optional: `remove-review-comments` (still `on`).
