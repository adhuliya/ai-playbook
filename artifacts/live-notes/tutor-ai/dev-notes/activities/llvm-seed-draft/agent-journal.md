# Journal

## Created: Seed the first LLVM high-level report (→ Planning)
- goal: first ~7-page high-level LLVM report in `learning/llvm/docs/` via `dev-doc`
- fit: charter; this activity creates the report the charter only names

## Direction: Tool-first plus map spine
- DC01: tools tour first, then IR model / phase map / IR / lowering+RISCV / CLI / Revision
- next: pin choice

## Direction: Pin submodule tip
- DC02: pin `7a3b1d5c172a53b8d4167407290f1634b520c060`
- next: citation density

## Direction: Sparse citations
- DC03: few path+symbol anchors per major section
- next: research sources

## Direction: Research sources
- DC04: pin tree + official LLVM docs; no blog authority
- next: draft design and plan

## Drafted: Full design-stage plan
- milestones M1 scaffold → M2 research packs → M3 stitch → M4 e2e build
- next: user file review; then `approve-plan`

## Approved: Plan accepted (Planning → Approved)
- milestones: 4 (M1–M4); e2e named on M4
- next: conventions then building

## Building: Start seed draft (Approved → Active)
- conventions: ok (user typed conventions-ok)
- next: milestone pipeline M1 scaffold

## Milestone: M1 scaffold docs
- pass: formats-report-html-only; build-scripts-present; report-build-smoke
- evidence: `cd learning/llvm/docs && ./scripts/build.sh report`
- next: M2 research packs

## Milestone: M2 research packs
- pass: packs-cover-spine (four packs with anchors)
- packs: research-tools, research-phases, research-ir, research-lowering-riscv
- next: M3 stitch draft

## Milestone: M3 stitch draft
- pass: eight draft cases on `learning/llvm/docs/report.md` (~7-page PDF)
- next: M4 e2e report+html build

## Milestone: M4 e2e build
- pass: report-pdf-and-html (`learning/llvm/docs/report.pdf` + preview path)
- next: `mark-completed`

## Review: RU1 surgical extensions
- closed: all eight points planned → M5
- IDs: RD2/RD3 revised; RD7 added; DC05; DD4; M5 Apply RU1
- next: milestone pipeline M5

## Milestone: M5 Apply RU1
- pass: ten cases; PDF 9 pages; preview HTTP 200
- next: `mark-completed`

## Review: RU2 linker and per-stage ops
- closed: RU2.1–RU2.2 planned → M6; no `-Xlld` in prose (DC06)
- IDs: RD8; DC06; DD5; M6
- next: milestone pipeline M6

## Milestone: M6 Apply RU2
- pass: linker-passthrough-wl; per-stage-major-ops; spine; e2e
- next: `mark-completed`

## Pause: close when ready (Active → Paused)
- why: user pause-work
- done: M1–M6 checked; RU1–RU2 in `learning/llvm/docs/report.md` / PDF; e2e holds
- next: `resume-work` then `mark-completed`
- watch: optional chat note on clang vs opt PassBuilder not yet in the report

## Resume: seed report review (Paused → Active)
- done: M1–M6 checked; RU1 and RU2 closed
- next: RU3 open; `apply-review` after point edits

## Review: RU3 diagrams, excerpts, and font
- closed: RU3.1–RU3.4 and RU3.6 planned → M7; RU3.5 noted (pass-manager prose stays)
- IDs: RD2, RD7, DC07, DD6, CONV5, CONV6
- next: M7 Apply RU3

## Milestone: M7 Apply RU3
- pass: BOLT MC, two profiling homes, five diagrams, excerpt walk, font 8pt, table code, spine, chapter prose untouched
- evidence: `cd learning/llvm/docs && ./scripts/build.sh report`; preview HTTP 200
- next: `create-guide`, then `mark-completed`

## Review: RU4 chapter levels
- closed: RU4.1 noted; PDF chapters 6–8 already top-level
- next: `create-guide`, then `mark-completed`

## Review: RU5 Clang target and precompile
- closed: RU5.1 and RU5.2 planned → M8
- IDs: RD3, DC08, DD7
- next: M8 Apply RU5

## Milestone: M8 Apply RU5
- pass: clang-target-selection; clang-precompile-basic; spine; chapter prose untouched; PDF; preview HTTP 200
- evidence: `cd learning/llvm/docs && ./scripts/build.sh report`
- next: `create-guide`, then `mark-completed`
