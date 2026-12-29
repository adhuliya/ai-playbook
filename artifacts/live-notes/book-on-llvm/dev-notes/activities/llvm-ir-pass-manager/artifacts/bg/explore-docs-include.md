# Explore: docs markdown chapter include

## Current mechanisms

- Build: `docs/scripts/build.sh` → `pandoc report.md` only (`run_report`).
- Pandoc `--include-in-header` / `--include-before-body`: Typst chrome (`pandoc-page.typ`, `pandoc-before.typ`), not Markdown chapters.
- `--from markdown+raw_attribute`; no include filter, no multi-file inputs.
- `docs/filters/`: empty dir (scaffold slot). Skill lua filters (`docx-rich.lua`, `docx-scholar.lua`) are DOCX-only; not wired into report PDF.
- Preview: `docs/preview/preview.js` fetches one path (`../templates/report.md` → symlink to `docs/report.md`). No concat.
- Source: monolithic `docs/report.md` (YAML head + H1 chapters). No sibling chapter `.md` today.
- Skill/docs: no documented Markdown-include path for report.

## Feasible options (least friction first)

1. Pandoc multi-file CLI — `pandoc report.md ir-pass-manager.md …`; metadata from first file; body appends; native; no new deps.
2. Concat in `build.sh` — assemble temp `.md` then one pandoc; order/separators explicit; same touch as (1) plus temp path.
3. Manual stub link in `report.md` — `[…](ir-pass-manager.md)`; zero build change; PDF does not embed chapter.
4. Lua include filter in `docs/filters/` + `-L` in `build.sh` — flexible markers; more code; unused for report today.

## Recommended

Option 1 for sibling `docs/ir-pass-manager.md` into main PDF.

Touch points:

- Add `docs/ir-pass-manager.md` (body only; no YAML front matter).
- Change `docs/scripts/build.sh` `run_report` input list: `pandoc report.md ir-pass-manager.md --standalone …` (keep existing Typst includes / flags).
- Optional: short stub or TOC line in `docs/report.md` pointing at sibling (discoverability; not required for PDF include).
- Preview gap: HTML still shows `report.md` alone unless preview concat or second source is added later; PDF path is authoritative.

Avoid lua filter until multiple includes or in-file markers are needed.
