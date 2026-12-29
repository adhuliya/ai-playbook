# Slice M2

## Current Design

Ship body-only `learning/llvm/docs/ir-pass-manager.md` as a working-notes chapter (same voice as the seed). Include it in the PDF via pandoc multi-file (`report.md` then `ir-pass-manager.md` in `learning/llvm/docs/scripts/build.sh`). Add only a thin stub under seed Pass structure; do not rewrite the skeleton. Cover clang/opt IR PM and llc through pre-ISel; machine PM is a pointer. Cite pinned `llvm-project` with sparse path+symbol anchors (same pin as seed). Research packs from slice explores under `artifacts/bg/` feed the draft; they are not the product. Evidence: required sections present; `learning/llvm/docs/` report PDF builds with the sibling included.


- [ ] M2: IR PM run, alter, and debug (through llc pre-ISel)
  Write chapter sections for how the IR PM is wired in clang/opt and llc through pre-ISel, how to alter pipelines in source and on the CLI, and how to debug. Point beyond pre-ISel to the seed. Use `artifacts/bg/explore-pm-entry.md`. Touches `learning/llvm/docs/ir-pass-manager.md` (and `learning/llvm/docs/refs.bib` only if a new citation needs it).
  - reads: RD2, RD3, RD4, DD1, DD3, DD4, REF2
  - tests:
    - unit chapter: clang-opt-llc-preisel: wiring section present with path+symbol anchors
    - unit chapter: source-and-cli-alter: source + CLI alter section present
    - unit chapter: debug-levers: debug levers section present
  - evidence:
    - section presence check in `learning/llvm/docs/ir-pass-manager.md`


## RD2: How the IR pass manager runs in clang, opt, and partly llc
- kind: end-user-interface
- Explain how the (new) IR pass manager is wired for `clang`, `opt`, and `llc` through pre-ISel passes llc invokes (DC04). Machine/codegen and legacy PM beyond pre-ISel stay at pointer depth to the seed and official docs. Tie claims to the pinned `llvm-project` and official docs.


## RD3: Alter the pass manager in source and on the CLI
- kind: end-user-interface
- Show how to change pipelines in source (PassBuilder / registration hooks) and via command-line levers (`-passes=`, `-mllvm`, related flags). Enough to try and to find the right source entry.


## RD4: Debug the pass manager and passes
- kind: end-user-interface
- Document practical debug levers: print/list pipelines, debug-pass-manager, print-before/after, crash bisect patterns, and clang/`-mllvm` equivalents where they differ.


## Cases
- RD2: unit: clang-opt-llc-preisel (planned for M2)
- RD3: unit: source-and-cli-alter (planned for M2)
- RD4: unit: debug-levers (planned for M2)

### DD1: Working-notes complete picture
- cites: DC01, DC02
- Write one chapter that is complete enough to navigate, register, alter, debug, and place IR passes—including IR mutate utilities, intrinsics, and curated in-tree example passes. Same personal-notes voice as the seed. Not a cookbook of every pass or recipe. No out-of-tree sample pass tree.


### DD3: llc through pre-ISel only
- cites: DC04
- Document how llc invokes IR / pre-ISel-facing passes and when NewPM appears. Beyond that, point to seed Pass structure and official codegen docs. Do not write a machine-pass or backend chapter here.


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


## DC04: llc through pre-ISel; machine PM pointer only
- level: design-choice
- chosen: Cover llc's IR-facing / pre-ISel pass invocation (how those passes are selected and entered). Machine/codegen and legacy PM beyond that get a short pointer to the seed + official docs—not a backend chapter
- why: User chose grill option a and allowed passes up to pre-ISel that llc invokes; keeps chapter IR-pass focused
- alternatives:
  - Full codegen/legacy PM subsection: duplicates backend work; bloated for this chapter
  - Skip llc entirely: loses registration/placement facts the user asked for

- REF2: seed report (include target)
  - source: `learning/llvm/docs/report.md`
  - kept: excerpt (`artifacts/report-pass-ir-excerpt.md`)
  - learned: User wants a separate chapter file included into this report. Existing Pass structure + IR overview are seed-level; excerpt keeps that spine for drafting without rewriting the skeleton.

