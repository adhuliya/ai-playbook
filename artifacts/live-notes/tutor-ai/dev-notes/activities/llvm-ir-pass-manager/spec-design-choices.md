# Design Decisions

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

## DC04: llc through pre-ISel; machine PM pointer only
- level: design-choice
- chosen: Cover llc's IR-facing / pre-ISel pass invocation (how those passes are selected and entered). Machine/codegen and legacy PM beyond that get a short pointer to the seed + official docs—not a backend chapter
- why: User chose grill option a and allowed passes up to pre-ISel that llc invokes; keeps chapter IR-pass focused
- alternatives:
  - Full codegen/legacy PM subsection: duplicates backend work; bloated for this chapter
  - Skip llc entirely: loses registration/placement facts the user asked for
