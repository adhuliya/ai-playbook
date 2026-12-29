# Design

## Current Design

Ship one personal high-level LLVM report under `learning/llvm/docs/`, formats `report` and `html` only. Pin is `7a3b1d5c172a53b8d4167407290f1634b520c060`. Keep the tool-first plus map spine. RU3 adds a few spine diagrams, a short IR-ladder excerpt walk, BOLT's MC home, and the two profiling insertion sites. Body font stays 8pt. Inline code in a table cell stays inside its line. Research uses the pinned tree plus official LLVM docs (DC04). Citations stay sparse path+symbol anchors. Do not edit the pass-manager chapter prose. RU5 adds Clang driver target selection and a basic `--precompile` example. Evidence: PDF and HTML preview still succeed.

## Decisions

### DD1: Document spine and voice
- cites: DC01, DC05
- Keep day-to-day tools, IR-centric mental model and phase map, IR overview, lowering + RISCV, CLI try-it, Revision. Personal working notes. Grow surgically for RU1; do not rewrite the spine. Defer deep TableGen, ADT, and Clang-internals encyclopedias.

### DD2: Pin, citations, and research authority
- cites: DC02, DC03, DC04
- Describe submodule commit `7a3b1d5c172a53b8d4167407290f1634b520c060` in the Revision stub. Cite with path + symbol; quote only when it locks a claim; few anchors per major section. Gather from the pinned tree and official LLVM docs; reject random blogs as authority.

### DD3: Scaffold then research packs then stitch
- cites: DC01, DC04
- First create `learning/llvm/docs/` via `dev-doc` (`report`,`html`). Then write research packs under this activity's `artifacts/` (tools, phases/model, IR, lowering/RISCV). Then stitch one coherent `learning/llvm/docs/` draft from those packs. Research-only notes are not the shipped product.

### DD4: RU1 surgical extensions
- cites: DC05, DC04
- Add short sections for MLIR/Profiling/BOLT; pass managers across AST/IR/DAG/MC with dump tips; clang driver stage options; `llvm-mc` caveats; Full/Thin LTO with lld; phase entry/exit under the driver; CPU/subtarget attribute listing; ELF exploration tools. Touch `learning/llvm/docs/report.md` (and minimal `refs.bib` if needed). Re-run report PDF + HTML e2e after edits.

### DD5: Linker passthrough and per-stage ops (RU2)
- cites: DC05, DC06
- Add a short linker-forwarding sentence beside `-mllvm`/`-Xclang` using only `-Wl,` / `-Xlinker`. Add a compact per-stage “major ops / out of scope / must-transform passes” sketch on each IR form. Keep skeleton; small page growth only. Re-run e2e.

### DD6: Diagrams and the excerpt walk (RU3)
- cites: DC07, DC01
- Five quick-reference diagrams on the seed spine, plus a short C-to-assembly excerpt walk beside the IR ladder. Later excerpts use RISCV. The two LLVM IR excerpts differ because optimization changed the IR. Seed chapters only. Leave the pass-manager chapter prose unchanged. Re-run report PDF and HTML e2e.

### DD7: Clang target selection and precompile (RU5)
- cites: DC08, DC01
- Spell Clang driver target selection and a basic `--precompile` precompiled-header example in the seed report. RISC-V subtarget selection is `-march`. `-mattr` stays on `llc`. Leave the pass-manager chapter prose unchanged. Re-run report PDF and HTML e2e.

## Test Plan


- TC1 (RD1, scaffold): unit scaffold: formats-report-html-only; unit scaffold: build-scripts-present; integration docs-scaffold: report-build-smoke
- TC2 (RD2, readable draft): unit draft: spine-sections-present; unit draft: quick-reference-diagrams; unit draft: ir-ladder-excerpts; unit draft: font-stays-8pt; unit draft: table-inline-code-fits; unit draft: pass-manager-prose-untouched; e2e docs: report-pdf-and-html
- TC3 (RD3, tools+model+phases): unit draft: tools-tour-present; unit draft: mental-model-and-phases-present; unit draft: clang-driver-stages; unit draft: phase-entry-exit-under-driver; unit draft: llvm-mc-mentioned; unit draft: clang-target-selection; unit draft: clang-precompile-basic; e2e docs: report-pdf-and-html
- TC4 (RD4, IR/lowering/RISCV): unit draft: ir-overview-present; unit draft: lowering-riscv-present
- TC5 (RD5, pin/citations/Revision): unit draft: pin-in-revision; unit draft: sparse-citations-no-linenos
- TC6 (RD6, research then stitch): unit research: packs-cover-spine; integration research-to-docs: packs-stitched-not-left-as-product
- TC7 (RD7, RU1 extensions): unit draft: mlir-profile-bolt; unit draft: pass-structure; unit draft: lto-lld; unit draft: cpu-attrs; unit draft: elf-tools; unit draft: bolt-mc-from-elf; unit draft: profile-two-homes; e2e docs: report-pdf-and-html
- TC8 (RD8, RU2): unit draft: linker-passthrough-wl; unit draft: per-stage-major-ops; e2e docs: report-pdf-and-html

## Traceability


| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | unit: formats-report-html-only (done by M1); unit: build-scripts-present (done by M1); integration: report-build-smoke (done by M1) | `learning/llvm/docs/` scaffold tree; `learning/llvm/docs/scripts/build.sh`; `learning/llvm/docs/report.pdf` |
| RD2 | TC2 | unit: spine-sections-present (done by M3; re-checked M5; re-checked M7); unit: quick-reference-diagrams (done by M7); unit: ir-ladder-excerpts (done by M7); unit: font-stays-8pt (done by M7); unit: table-inline-code-fits (done by M7); unit: pass-manager-prose-untouched (done by M7); e2e: report-pdf-and-html (done by M4; done by M5; done by M7) | `learning/llvm/docs/report.md`; `learning/llvm/docs/style-overrides.typ`; `learning/llvm/docs/report.pdf`; `learning/llvm/docs/preview/` |
| RD3 | TC3 | unit: tools-tour-present (done by M3); unit: mental-model-and-phases-present (done by M3); unit: clang-driver-stages (done by M5); unit: phase-entry-exit-under-driver (done by M5); unit: llvm-mc-mentioned (done by M5); unit: clang-target-selection (done by M8); unit: clang-precompile-basic (done by M8); e2e: report-pdf-and-html (done by M8) | `learning/llvm/docs/report.md`; `learning/llvm/docs/report.pdf`; `learning/llvm/docs/preview/` |
| RD4 | TC4 | unit: ir-overview-present (done by M3); unit: lowering-riscv-present (done by M3) | `learning/llvm/docs/report.md` |
| RD5 | TC5 | unit: pin-in-revision (done by M3); unit: sparse-citations-no-linenos (done by M3) | `learning/llvm/docs/report.md` |
| RD6 | TC6 | unit: packs-cover-spine (done by M2); integration: packs-stitched-not-left-as-product (done by M3) | `artifacts/research-*.md`; `learning/llvm/docs/report.md` |
| RD7 | TC7 | unit: mlir-profile-bolt (done by M5); unit: pass-structure (done by M5); unit: lto-lld (done by M5); unit: cpu-attrs (done by M5); unit: elf-tools (done by M5); unit: bolt-mc-from-elf (done by M7); unit: profile-two-homes (done by M7); e2e: report-pdf-and-html (done by M5; done by M7) | `learning/llvm/docs/report.md`; `learning/llvm/docs/report.pdf`; `learning/llvm/docs/preview/` |
| RD8 | TC8 | unit: linker-passthrough-wl (done by M6); unit: per-stage-major-ops (done by M6); e2e: report-pdf-and-html (done by M6) | `learning/llvm/docs/report.md`; `learning/llvm/docs/report.pdf`; `learning/llvm/docs/preview/` |
