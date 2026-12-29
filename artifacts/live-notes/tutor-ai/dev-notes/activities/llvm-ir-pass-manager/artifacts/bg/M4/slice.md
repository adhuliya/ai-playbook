# Slice M4

## Current Design

Ship body-only `learning/llvm/docs/ir-pass-manager.md` as a working-notes chapter (same voice as the seed). Include it in the PDF via pandoc multi-file (`report.md` then `ir-pass-manager.md` in `learning/llvm/docs/scripts/build.sh`). Add only a thin stub under seed Pass structure; do not rewrite the skeleton. Cover clang/opt IR PM and llc through pre-ISel; machine PM is a pointer. Cite pinned `llvm-project` with sparse path+symbol anchors (same pin as seed). Research packs from slice explores under `artifacts/bg/` feed the draft; they are not the product. Evidence: required sections present; `learning/llvm/docs/` report PDF builds with the sibling included.


- [ ] M4: LTO, intrinsics, examples, and e2e PDF
  Write LTO thin/full placement and assurance, intrinsics use/add, and curated in-tree example passes (from `explore-lto-pipes`, `explore-intrinsics`, `explore-ex-passes`). Polish sparse citations. Confirm Goal via report PDF with sibling included. Touches `learning/llvm/docs/ir-pass-manager.md`, `learning/llvm/docs/report.pdf` (build output), optionally `learning/llvm/docs/refs.bib`.
  - reads: RD9, RD10, RD11, DD1, DD2, DD4
  - tests:
    - unit chapter: lto-thin-full-placement: LTO section present
    - unit chapter: intrinsics-use-add: intrinsics section present
    - unit chapter: example-passes-curated: curated examples with run hints present
    - e2e docs: report-pdf-with-sibling: PDF build succeeds; chapter content in product path
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`


## RD9: LTO thin/full placement and assurance
- kind: end-user-interface
- Explain how to decide whether a pass should run under ThinLTO and/or Full LTO, which pipelines to hook, and how to verify it actually runs there.


## RD10: LLVM IR intrinsics for pass authors
- kind: end-user-interface
- Explain how to use existing LLVM IR intrinsics from a pass and how to add a new intrinsic when needed (declaration sites, TableGen/IR hooks at working-note depth, and where to start in-tree).


## RD11: In-tree example passes to study and experiment
- kind: end-user-interface
- Point to concrete in-tree example / teaching / small real passes (paths + symbols) the reader can open, study, and experiment with under `opt` / clang. Prefer a short curated set over an encyclopedia. No out-of-tree sample pass tree in this activity (DC02).

## Cases
- RD9: unit: lto-thin-full-placement (planned for M4)
- RD10: unit: intrinsics-use-add (planned for M4)
- RD11: unit: example-passes-curated (planned for M4)
- RD11: e2e: report-pdf-with-sibling (planned for M4)

### DD1: Working-notes complete picture
- cites: DC01, DC02
- Write one chapter that is complete enough to navigate, register, alter, debug, and place IR passes—including IR mutate utilities, intrinsics, and curated in-tree example passes. Same personal-notes voice as the seed. Not a cookbook of every pass or recipe. No out-of-tree sample pass tree.


### DD2: Sibling file, multi-file build, thin stub
- cites: DC03
- Deliver `learning/llvm/docs/ir-pass-manager.md` (body only, no YAML). Change `run_report` to `pandoc report.md ir-pass-manager.md …`. Under seed `## Pass structure`, add one short stub pointing at the deeper chapter. Leave the rest of `learning/llvm/docs/report.md` alone. HTML preview may stay single-file for now.


### DD4: Slice-sized research then stitch
- cites: DC01
- Honor CONV1: gather from focused explore reports (`artifacts/bg/explore-*.md`), then stitch one coherent chapter. Prefer official docs + pin over blogs. Point at seed IR overview instead of rewriting it.


## DC01: Working-notes depth, complete picture
- level: design-choice
- chosen: Working-notes chapter (same voice as seed): sparse path+symbol anchors; complete enough picture to navigate, register, alter, debug, and place IR passes—including IR mutate utilities, intrinsics, and curated example passes—not a cookbook of every pass or every recipe
- why: Matches charter personal notes and seed voice; user chose option a and asked for complete picture with study/experiment pointers, not exhaustive recipes
- alternatives:
  - Cookbook of many end-to-end recipes: heavier maintenance; drifts from seed voice
  - Hybrid map + large recipe appendix: splits focus; more pages than needed for day-to-day map


## DC02: In-tree example pointers only
- level: design-choice
- chosen: Curate in-tree example / teaching / small real passes (paths + symbols) for study and experiment; no out-of-tree sample pass tree under `artifacts/`
- why: User chose grill option a; keeps activity docs-only; experiment happens against the pin via `opt` / clang
- alternatives:
  - Out-of-tree toy under `artifacts/`: extra build/maintenance surface outside the chapter
  - Chapter walkthrough only with no concrete in-tree names: weaker for study/experiment (RD11)


## DC03: Sibling chapter + pandoc multi-file + thin stub
- level: design-choice
- chosen: Body-only `learning/llvm/docs/ir-pass-manager.md`; extend `learning/llvm/docs/scripts/build.sh` so pandoc takes `report.md` then `ir-pass-manager.md`; add a thin stub/link under seed `## Pass structure` in `learning/llvm/docs/report.md`; leave the rest of the skeleton untouched
- why: User chose grill option a; matches explore recommend; keeps chapter separate while PDF includes it and the seed still points readers there
- alternatives:
  - Multi-file with no stub: harder to discover from the seed map
  - Lua include filter / concat temp file: more machinery than needed for one sibling
  - Link-only stub without build change: PDF would omit the chapter


