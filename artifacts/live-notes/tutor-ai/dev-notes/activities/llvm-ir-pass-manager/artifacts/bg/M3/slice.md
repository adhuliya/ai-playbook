# Slice M3

## Current Design

Ship body-only `learning/llvm/docs/ir-pass-manager.md` as a working-notes chapter (same voice as the seed). Include it in the PDF via pandoc multi-file (`report.md` then `ir-pass-manager.md` in `learning/llvm/docs/scripts/build.sh`). Add only a thin stub under seed Pass structure; do not rewrite the skeleton. Cover clang/opt IR PM and llc through pre-ISel; machine PM is a pointer. Cite pinned `llvm-project` with sparse path+symbol anchors (same pin as seed). Research packs from slice explores under `artifacts/bg/` feed the draft; they are not the product. Evidence: required sections present; `learning/llvm/docs/` report PDF builds with the sibling included.


- [ ] M3: IR authoring — navigate, analyses, kinds, registration
  Write sections for IR navigate/modify + utility homes, analysis-use conventions (AA, DT, LVI/ranges), function vs module preference, and pass entry/exit plus registration/tool placement. Prefer pointers into the seed IR overview. Use `explore-ir-utils.md` and `explore-aa-dt.md`. Touches `learning/llvm/docs/ir-pass-manager.md`.
  - reads: RD5, RD6, RD7, RD8, DD1, DD4, REF3
  - tests:
    - unit chapter: analysis-conventions: AA/DT/range conventions present
    - unit chapter: navigate-modify-utils: navigate + utility lookup present
    - unit chapter: function-vs-module: preference guidance present
    - unit chapter: entry-exit-register-placement: entry/exit + register + tool placement present
  - evidence:
    - section presence check in `learning/llvm/docs/ir-pass-manager.md`


## RD5: Use analysis passes by convention
- kind: end-user-interface
- Explain conventions for requesting and using analyses (alias analysis, range/value tracking, dominator tree, and close peers): getAnalysis / AnalysisManager patterns, preservation, and common pitfalls at working-note depth.


## RD6: Navigate and modify IR for passes
- kind: end-user-interface
- Give enough Module → Function → BasicBlock → Instruction / SSA navigation to read and write IR passes. Cover how to modify IR safely and where to look for utilities (`IRBuilder`, instruction/block helpers, common transform utilities). Prefer pointers into the seed IR overview over duplicating it; deepen only where pass work needs more.


## RD7: Function pass vs module pass preference
- kind: end-user-interface
- Give clear guidance on when a function pass vs a module pass (and related IR pass kinds if needed) is preferred, with feasibility notes for the tools in scope.


## RD8: Pass entry/exit, registration, and tool placement
- kind: end-user-interface
- Explain pass entry and exit (run contract, analyses, preservation), how to register a pass, and how to add it only to clang, only to opt, only to llc, or to combinations that make sense—and what is not feasible.


## Cases
- RD5: unit: analysis-conventions (planned for M3)
- RD6: unit: navigate-modify-utils (planned for M3)
- RD7: unit: function-vs-module (planned for M3)
- RD8: unit: entry-exit-register-placement (planned for M3)

### DD1: Working-notes complete picture
- cites: DC01, DC02
- Write one chapter that is complete enough to navigate, register, alter, debug, and place IR passes—including IR mutate utilities, intrinsics, and curated in-tree example passes. Same personal-notes voice as the seed. Not a cookbook of every pass or recipe. No out-of-tree sample pass tree.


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


- REF3: Pass structure + IR overview excerpt
  - source: `learning/llvm/docs/report.md` (§ Pass structure through Bitcode vs textual IR)
  - kept: excerpt (`artifacts/report-pass-ir-excerpt.md`)
  - learned: Seed anchors for new/legacy PM dump tips and Module→Instruction / SSA / types / instruction families; chapter should point here rather than rewrite.

