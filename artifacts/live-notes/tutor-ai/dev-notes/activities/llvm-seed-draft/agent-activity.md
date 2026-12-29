# Seed the first LLVM high-level report

| Key | Value |
|---|---|
| status | Active |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | seed-draft |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | |

# Goal

Scaffold `learning/llvm/docs/` with `dev-doc` (`report` + `html`) and ship a high-level LLVM working reference you can grow in place. See `spec-req-def.md`.

# Scope

Create the personal LLVM high-level report under `learning/llvm/docs/`, per `.dev-notes/definition.md`. Keep the tool-first plus map spine (DC01, DC05). Grow surgically for RU1 topics (~+2 pages): MLIR/Profiling/BOLT, pass structure, clang-driven stages, `llvm-mc`, LTO+lld, phase entry/exit under the driver, CPU attrs, ELF tools. RU3 adds a few spine diagrams, a short IR-ladder excerpt walk, BOLT's MC home, and the two profiling insertion sites. RU5 adds Clang driver target selection and a basic `--precompile` example. Leave the pass-manager chapter prose unchanged. Out of scope: deep single-pass or backend dives, catch-up sync, filling `artifacts/` standards packs, unrelated feature encyclopedias.

# Background and Special Notes

Charter sets audience, homes, formats, citation rules, and catch-up policy. Pin for this draft: `7a3b1d5c172a53b8d4167407290f1634b520c060` (DC02). Sparse citations (DC03). Research authority: pin + official LLVM docs (DC04).

# Current Design

See `spec-design.md`.

# Current Plan

M1–M8 are done. RU5 is in the seed report: Clang driver target selection and a basic `--precompile` example. The pass-manager chapter prose is unchanged. The goal check is the report PDF and the HTML preview.

# Milestones


- [x] M1: Scaffold `learning/llvm/docs/` for report and html
  Create `learning/llvm/docs/` with `.agents/skills/dev-doc/scripts/scaffold.sh` using `--formats=report,html` only. Confirm build and preview scripts exist and a smoke report build works. Touches `learning/llvm/docs/` only (scaffold tree).
  - reads: RD1, DD3
  - tests:
    - unit scaffold: formats-report-html-only: only report and html starters present
    - unit scaffold: build-scripts-present: `scripts/build.sh` and preview entry exist
    - integration docs-scaffold: report-build-smoke: `learning/llvm/docs/scripts/build.sh` report (or equivalent) succeeds
  - evidence:
    - `ls docs`
    - `cd learning/llvm/docs && ./scripts/build.sh report`

- [x] M2: Research packs for the spine
  Launch sub-agents to gather tools, phases/model, IR, and lowering/RISCV packs from the pinned tree and official LLVM docs. Write packs under `.dev-notes/activities/seed-draft/artifacts/`. Each pack lists candidate path+symbol anchors. Touches activity `artifacts/` and `references.md` only.
  - reads: RD6, DD2, DD3, REF1, REF2
  - tests:
    - unit research: packs-cover-spine: tools, phases/model, IR, lowering/RISCV packs exist with anchors
  - evidence:
    - `ls .dev-notes/activities/seed-draft/artifacts/research-*.md`
    - `rg '^## .*[Aa]nchor' .dev-notes/activities/seed-draft/artifacts/research-*.md`

- [x] M3: Stitch the first draft into `learning/llvm/docs/`
  Author the ~7-page report from the packs on the DC01 spine. Sparse citations; no line numbers; pin in Revision stub; CLI try-it pointers. Research packs remain notes, not the product. Touches `learning/llvm/docs/` report sources (and tiny cited copies only if required).
  - reads: RD2, RD3, RD4, RD5, RD6, DD1, DD2, DD3
  - tests:
    - unit draft: spine-sections-present: tools, model/phases, IR, lowering/RISCV, CLI, Revision headings exist
    - unit draft: tools-tour-present: clang/opt/llc/lld covered
    - unit draft: mental-model-and-phases-present: IR-centric model and phase map present
    - unit draft: ir-overview-present: IR section present
    - unit draft: lowering-riscv-present: lowering and RISCV high-level present
    - unit draft: pin-in-revision: Revision names the pin commit
    - unit draft: sparse-citations-no-linenos: citations are path+symbol; no line-number cites
    - integration research-to-docs: packs-stitched-not-left-as-product: shipped prose lives in `learning/llvm/docs/`, not only packs
  - evidence:
    - `rg '^# ' learning/llvm/docs/report.md`
    - `rg '7a3b1d5c172a53b8d4167407290f1634b520c060' learning/llvm/docs/report.md`

- [x] M4: e2e build of the seed report
  Confirm the Goal: PDF report and HTML preview build from `learning/llvm/docs/`; spine and Revision remain present after build. Touches `learning/llvm/docs/` build outputs.
  - reads: RD1, RD2, DD3
  - tests:
    - e2e docs: report-pdf-and-html: report PDF and HTML preview build succeed; required spine headings still present
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`
    - `learning/llvm/docs/preview/` + `./scripts/serve-preview.sh` (BUILD.md HTML path)

- [x] M5: Apply RU1 (review milestone)
  Surgically extend `learning/llvm/docs/report.md` for RU1.1–RU1.8 while keeping the skeleton (~+2 pages). Research from pin + official docs (ELF man-pages allowed for tool options). Re-run report PDF and HTML preview e2e. Touches `learning/llvm/docs/report.md`, optional `learning/llvm/docs/refs.bib`, build outputs under `learning/llvm/docs/`.
  - reads: RD2, RD3, RD7, DD1, DD4, REF2
  - [x] Adjacent map: MLIR, Profiling, BOLT (RU1.1)
  - [x] Pass structure clang/opt/llc + dump tips (RU1.2)
  - [x] Clang driver stage options (RU1.3)
  - [x] `llvm-mc` vs `clang -c` (RU1.4)
  - [x] Full/Thin LTO with lld (RU1.5)
  - [x] Phase entry/exit under end-to-end clang driver (RU1.6)
  - [x] CPU/subtarget attribute listing (RU1.7)
  - [x] ELF exploration tools section (RU1.8)
  - tests:
    - unit draft: mlir-profile-bolt: short MLIR/Profiling/BOLT sections present
    - unit draft: pass-structure: pass-manager section present with dump tips
    - unit draft: clang-driver-stages: clang options for stages present
    - unit draft: llvm-mc-mentioned: llvm-mc caveats present
    - unit draft: lto-lld: Full/Thin LTO + lld sketch present
    - unit draft: phase-entry-exit-under-driver: driver vs tools clarity present
    - unit draft: cpu-attrs: processor/subtarget listing present
    - unit draft: elf-tools: ELF tools section with key options present
    - unit draft: spine-sections-present: original spine headings still present
    - e2e docs: report-pdf-and-html: PDF + HTML preview succeed after edits
  - evidence:
    - `rg` heading checks on `learning/llvm/docs/report.md`
    - `cd learning/llvm/docs && ./scripts/build.sh report` (9-page PDF)
    - `learning/llvm/docs/preview/` + `./scripts/serve-preview.sh`

- [x] M6: Apply RU2 (review milestone)
  Extend `learning/llvm/docs/report.md` for RU2.1–RU2.2: linker passthrough via `-Wl,`/`-Xlinker` beside the `-mllvm`/`-Xclang` note (do not mention `-Xlld`); per-stage major operations on each IR form, out of scope, and important transforming passes. Keep skeleton. Re-run report PDF + HTML e2e. Touches `learning/llvm/docs/report.md` and `learning/llvm/docs/` build outputs.
  - reads: RD8, DD5, REF2
  - [x] Linker `-Wl,` / `-Xlinker` note (RU2.1)
  - [x] Per-stage major ops / out of scope / key passes (RU2.2)
  - tests:
    - unit draft: linker-passthrough-wl: `-Wl,` or `-Xlinker` mentioned near driver knobs; no `-Xlld` string in report
    - unit draft: per-stage-major-ops: per-stage ops sketch present
    - unit draft: spine-sections-present: original spine headings still present
    - e2e docs: report-pdf-and-html: PDF + HTML preview succeed after edits
  - evidence:
    - `rg` checks on `learning/llvm/docs/report.md` (no `-Xlld`)
    - `cd learning/llvm/docs && ./scripts/build.sh report`
    - preview path per BUILD.md

- [x] M7: Apply RU3
  Add BOLT's MC home and the two profiling insertion sites in the seed report. Add the five quick-reference diagrams and the complementary C-to-assembly excerpt walk in the seed chapters. Keep body font at 8pt, and make inline code in a table cell stay inside its line. Do not change prose in the included pass-manager chapter. Touches the seed report and the shared report style. Re-run the report PDF and HTML build.
  - reads: RD2, RD7, DD1, DD6, REF2
  - [x] BOLT MC sentence (RU3.1)
  - [x] Profiling two homes (RU3.2)
  - [x] Five quick-reference diagrams (RU3.3)
  - [x] Table inline-code overlap fix; font stays 8pt (RU3.4)
  - [x] Leave pass-manager chapter prose unchanged (RU3.5)
  - [x] Excerpt walk beside the IR ladder (RU3.6)
  - tests:
    - unit draft: bolt-mc-from-elf: BOLT paragraph names disassembly of a linked ELF into MCInst
    - unit draft: profile-two-homes: both Clang CodeGen and LLVM IR insertion homes present
    - unit draft: quick-reference-diagrams: the five spine diagrams present
    - unit draft: ir-ladder-excerpts: AST, two LLVM IR stages, MIR, MC, and assembly excerpts present
    - unit draft: font-stays-8pt: body font remains 8pt
    - unit draft: table-inline-code-fits: table inline code does not use a vertical outset
    - unit draft: pass-manager-prose-untouched: `learning/llvm/docs/ir-pass-manager.md` prose unchanged
    - unit draft: spine-sections-present: original spine headings still present
    - e2e docs: report-pdf-and-html: PDF and HTML preview succeed after edits
  - evidence:
    - `rg` checks on `learning/llvm/docs/report.md` and `learning/llvm/docs/style-overrides.typ`
    - `git diff -- learning/llvm/docs/ir-pass-manager.md` empty
    - `cd learning/llvm/docs && ./scripts/build.sh report`
    - preview `http://127.0.0.1:8765/preview/` HTTP 200

- [x] M8: Apply RU5
  Add Clang driver target selection and a basic `--precompile` precompiled-header example to the seed report. Keep `-mattr` as the `llc` spelling. Do not change prose in the included pass-manager chapter. Touches the seed report. Re-run the report PDF and HTML build.
  - reads: RD3, DD1, DD7, REF2
  - [x] Clang target selection (RU5.1)
  - [x] Basic `--precompile` example (RU5.2)
  - tests:
    - unit draft: clang-target-selection: `--target`, `-march`, `-mcpu`, and `-mabi` appear as Clang driver options
    - unit draft: clang-precompile-basic: `--precompile` is shown producing and using a precompiled header
    - unit draft: pass-manager-prose-untouched: `learning/llvm/docs/ir-pass-manager.md` prose unchanged
    - unit draft: spine-sections-present: original spine headings still present
    - e2e docs: report-pdf-and-html: PDF and HTML preview succeed after edits
  - evidence:
    - `rg` checks on `learning/llvm/docs/report.md`
    - `git diff -- learning/llvm/docs/ir-pass-manager.md` empty
    - `cd learning/llvm/docs && ./scripts/build.sh report`

# Next Steps

1. `create-guide` — `artifacts/guide-for-users.md` is missing, and close requires it.
2. Then `mark-completed`.
3. Optional at close: `remove-review-comments`. `detailed-design` if you want the diagram-rich design note.
