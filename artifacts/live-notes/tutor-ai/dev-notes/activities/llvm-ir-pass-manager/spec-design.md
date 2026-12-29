# Design

## Current Design

Ship body-only `learning/llvm/docs/ir-pass-manager.md` as a working-notes chapter (same voice as the seed). Include it in the PDF via pandoc multi-file (`report.md` then `ir-pass-manager.md` in `learning/llvm/docs/scripts/build.sh`). Add only a thin stub under seed Pass structure; do not rewrite the skeleton. Cover clang/opt IR PM and llc through pre-ISel; machine PM is a pointer. Cite pinned `llvm-project` with sparse path+symbol anchors (same pin as seed). Research packs from slice explores under `artifacts/bg/` feed the draft; they are not the product. Evidence: required sections present; `learning/llvm/docs/` report PDF builds with the sibling included.

## Decisions

### DD1: Working-notes complete picture
- cites: DC01, DC02
- Write one chapter that is complete enough to navigate, register, alter, debug, and place IR passes—including IR mutate utilities, intrinsics, and curated in-tree example passes. Same personal-notes voice as the seed. Not a cookbook of every pass or recipe. No out-of-tree sample pass tree.

### DD2: Sibling file, multi-file build, thin stub
- cites: DC03
- Deliver `learning/llvm/docs/ir-pass-manager.md` (body only, no YAML). Change `run_report` to `pandoc report.md ir-pass-manager.md …`. Under seed `## Pass structure`, add one short stub pointing at the deeper chapter. Leave the rest of `learning/llvm/docs/report.md` alone. HTML preview may stay single-file for now.

### DD3: llc through pre-ISel only
- cites: DC04
- Document how llc invokes IR / pre-ISel-facing passes and when NewPM appears. Beyond that, point to seed Pass structure and official codegen docs. Do not write a machine-pass or backend chapter here.

### DD4: Slice-sized research then stitch
- cites: DC01
- Honor CONV1: gather from focused explore reports (`artifacts/bg/explore-*.md`), then stitch one coherent chapter. Prefer official docs + pin over blogs. Point at seed IR overview instead of rewriting it.

## Test Plan

- TC1 (RD1, includable file): unit include: sibling-file-present; unit include: build-multifile; unit include: seed-stub-present; integration include: pdf-embeds-sibling; unit layout: body-font-minus-two; unit chapter: important-files-list
- TC2 (RD2, PM wiring): unit chapter: clang-opt-llc-preisel; unit chapter: wiring-opt-levels; unit chapter: pin-anchors-spot-check
- TC3 (RD3, alter): unit chapter: source-and-cli-alter; unit chapter: ep-hooks-as-list; unit chapter: diagrams-and-snippets
- TC4 (RD4, debug): unit chapter: debug-levers
- TC5 (RD5, analyses): unit chapter: analysis-conventions
- TC6 (RD6, IR mutate): unit chapter: navigate-modify-utils
- TC7 (RD7, pass kinds): unit chapter: function-vs-module
- TC8 (RD8, register): unit chapter: entry-exit-register-placement; unit chapter: riscv-registry-placement
- TC9 (RD9, LTO): unit chapter: lto-thin-full-placement
- TC10 (RD10, intrinsics): unit chapter: intrinsics-use-add
- TC11 (RD11, examples): unit chapter: example-passes-curated; e2e docs: report-pdf-with-sibling
- TC1 layout (RD1, RU1): unit layout: chapter-pagebreak; unit layout: table-cells-wrap; e2e docs: report-pdf-with-sibling
- TC1 outline (RD1, RU2): unit outline: pdf-outline-lowering; e2e docs: report-pdf-with-sibling
- TC6 skeletal (RD6, RU2): unit chapter: navigate-seed-pointer

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | unit: sibling-file-present (done by M1); unit: build-multifile (done by M1); unit: seed-stub-present (done by M1); integration: pdf-embeds-sibling (done by M1); unit: chapter-pagebreak (done by M5); unit: table-cells-wrap (done by M5); e2e: report-pdf-with-sibling (done by M5); unit: pdf-outline-lowering (done by M6); e2e: report-pdf-with-sibling (done by M6); unit: body-font-minus-two (done by M7); unit: important-files-list (done by M7); e2e: report-pdf-with-sibling (done by M7) | `learning/llvm/docs/ir-pass-manager.md`; `learning/llvm/docs/scripts/build.sh`; `learning/llvm/docs/report.md`; `learning/llvm/docs/theme/tokens.typ`; `learning/llvm/docs/style-overrides.typ`; `learning/llvm/docs/report.pdf` |
| RD2 | TC2 | unit: clang-opt-llc-preisel (done by M2); unit: wiring-opt-levels (done by M7); unit: pin-anchors-spot-check (done by M7) | `learning/llvm/docs/ir-pass-manager.md` |
| RD3 | TC3 | unit: source-and-cli-alter (done by M2); unit: ep-hooks-as-list (done by M7); unit: diagrams-and-snippets (done by M7) | `learning/llvm/docs/ir-pass-manager.md` |
| RD4 | TC4 | unit: debug-levers (done by M2) | `learning/llvm/docs/ir-pass-manager.md` |
| RD5 | TC5 | unit: analysis-conventions (done by M3) | `learning/llvm/docs/ir-pass-manager.md` |
| RD6 | TC6 | unit: navigate-modify-utils (done by M3); unit: navigate-seed-pointer (done by M6) | `learning/llvm/docs/ir-pass-manager.md` |
| RD7 | TC7 | unit: function-vs-module (done by M3) | `learning/llvm/docs/ir-pass-manager.md` |
| RD8 | TC8 | unit: entry-exit-register-placement (done by M3); unit: riscv-registry-placement (done by M7) | `learning/llvm/docs/ir-pass-manager.md` |
| RD9 | TC9 | unit: lto-thin-full-placement (done by M4) | `learning/llvm/docs/ir-pass-manager.md` |
| RD10 | TC10 | unit: intrinsics-use-add (done by M4) | `learning/llvm/docs/ir-pass-manager.md` |
| RD11 | TC11 | unit: example-passes-curated (done by M4); e2e: report-pdf-with-sibling (done by M4) | `learning/llvm/docs/ir-pass-manager.md`; `learning/llvm/docs/report.pdf` |
