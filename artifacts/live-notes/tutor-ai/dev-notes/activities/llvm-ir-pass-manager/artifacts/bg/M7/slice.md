# Slice M7

## Current Design

Ship body-only `learning/llvm/docs/ir-pass-manager.md` as a working-notes chapter (same voice as the seed). Include it in the PDF via pandoc multi-file (`report.md` then `ir-pass-manager.md` in `learning/llvm/docs/scripts/build.sh`). Add only a thin stub under seed Pass structure; do not rewrite the skeleton. Cover clang/opt IR PM and llc through pre-ISel; machine PM is a pointer. Cite pinned `llvm-project` with sparse path+symbol anchors (same pin as seed). Research packs from slice explores under `artifacts/bg/` feed the draft; they are not the product. Evidence: required sections present; `learning/llvm/docs/` report PDF builds with the sibling included.


- [ ] M7: Apply RU3
  Deepen PDF §9.1 and §9.2 for a first-time reader. Keep the top-down boxed view, with clear entry and exit points. Explain how the New and Legacy pass managers are wired under optimization levels, and how clang and opt relate, including whether both use `buildPerModuleDefaultPipeline(Level)` and whether that makes the pass sequence the same. Cover RISC-V passes: registry, where they sit, and how they are registered, without turning this into a machine-pass chapter. Add diagrams and real code snippets that the report PDF can render. Turn the §9.2.2 extension-point hook table into a list. Add one file-list subsection for the files §9.1 and §9.2 use, without renumbering §9.1.1–§9.1.4. Drop the shared report body font from 10pt to 8pt. Spot-check PassBuilder, BackendUtil, TargetPassConfig, and the curated example-pass anchors against the pin. Honor CONV3, CONV4, and CONV5. Touches `learning/llvm/docs/ir-pass-manager.md`, the shared report style under `learning/llvm/docs/`, and rebuilds `learning/llvm/docs/report.pdf`.
  - reads: RD1, RD2, RD3, RD8, RD11, DD1, DD3, DD4
  - tests:
    - unit chapter: wiring-opt-levels: §9.1 states New vs Legacy under optimization levels, and states whether clang and opt both use `buildPerModuleDefaultPipeline(Level)` and whether the pass sequence is the same
    - unit chapter: riscv-registry-placement: §9.1 or §9.2 names the RISC-V pass registry, where those passes sit, and how they are registered, with path and symbol anchors
    - unit chapter: ep-hooks-as-list: §9.2.2 EP hooks are a list; `registerPipelineEarlySimplificationEPCallback` is not inside a table cell
    - unit layout: body-font-minus-two: shared report body size is 8pt
    - unit chapter: important-files-list: one subsection lists the important files for §9.1 and §9.2, and §9.1.1–§9.1.4 keep their numbers
    - unit chapter: diagrams-and-snippets: §9.1 and §9.2 each contain one diagram and one real code snippet that the PDF renders
    - unit chapter: pin-anchors-spot-check: PassBuilder, BackendUtil, TargetPassConfig, and the curated example-pass anchors still match the pin
    - unit outline: pdf-outline-lowering: PDF bookmarks still match CONV4
    - e2e docs: report-pdf-with-sibling: `./scripts/build.sh report` succeeds
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`


## RD1: Separate includable chapter file
- kind: software-interface
- Deliver the chapter as body-only `learning/llvm/docs/ir-pass-manager.md`. Include it into the report PDF via pandoc multi-file input in `learning/llvm/docs/scripts/build.sh` (`report.md` then `ir-pass-manager.md`) (DC03). Add a thin stub/link under the seed `## Pass structure` section in `learning/llvm/docs/report.md` only; do not rewrite the rest of the seed-draft skeleton. Preview may still be single-file unless extended later.


## RD2: How the IR pass manager runs in clang, opt, and partly llc
- kind: end-user-interface
- Explain how the (new) IR pass manager is wired for `clang`, `opt`, and `llc` through pre-ISel passes llc invokes (DC04). Machine/codegen and legacy PM beyond pre-ISel stay at pointer depth to the seed and official docs. Tie claims to the pinned `llvm-project` and official docs.


## RD3: Alter the pass manager in source and on the CLI
- kind: end-user-interface
- Show how to change pipelines in source (PassBuilder / registration hooks) and via command-line levers (`-passes=`, `-mllvm`, related flags). Enough to try and to find the right source entry.


## RD8: Pass entry/exit, registration, and tool placement
- kind: end-user-interface
- Explain pass entry and exit (run contract, analyses, preservation), how to register a pass, and how to add it only to clang, only to opt, only to llc, or to combinations that make sense—and what is not feasible.


## RD11: In-tree example passes to study and experiment
- kind: end-user-interface
- Point to concrete in-tree example / teaching / small real passes (paths + symbols) the reader can open, study, and experiment with under `opt` / clang. Prefer a short curated set over an encyclopedia. No out-of-tree sample pass tree in this activity (DC02).

## Cases
- RD1: unit: body-font-minus-two (planned for M7)
- RD1: unit: important-files-list (planned for M7)
- RD2: unit: wiring-opt-levels (planned for M7)
- RD2: unit: pin-anchors-spot-check (planned for M7)
- RD3: unit: ep-hooks-as-list (planned for M7)
- RD3: unit: diagrams-and-snippets (planned for M7)
- RD8: unit: riscv-registry-placement (planned for M7)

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

## RU3: §9.1–§9.2 readability, tables, and conventions

status: closed
scope: milestones M6; joins M1–M5 (shipped chapter). User limit: PDF §9.1 and §9.2.

state: Active; M6 checked. Since RU2: PDF outline nesting hardened (§5 sibling of §4; prose line is not a bookmark parent) and Navigate trimmed to the seed IR-overview pointer (RU2.1–RU2.3). No new RD or DD. Closed onto M7 for §9.1–§9.2 chapter edits. CONV3, CONV4, and CONV5 recorded at close. §9.1 is "How the New IR pass manager is wired". §9.2 is "Altering IR pass pipelines".

- RU3.1 (user): Long hook names overflow table cells (`registerPipelineEarlySimplificationEPCallback`). User named §9.1.1; that heading is "opt" and has no table. The spilling hook table is §9.2.2 "Source: extension points (EP hooks)": columns EP hook / Manager (one word) / Rough place. Same shape repeats in §9.7.2 and §9.8; those copies wait. Prefer a list for this hook table. Other tables still spill, or one column is extra wide while a needed column is squeezed. Narrow a one-word column. Record the table-formatting policy in conventions. Doc edit this cycle: §9.2.2 only — planned → M7
- RU3.2 (user): In §9.1–§9.2, cover RISC-V passes: their registry, where they sit, and how they are registered — planned → M7
- RU3.3 (user): Reduce the body font by two points so more text fits on one page. This is a document style change, not sliced to §9.1–§9.2 — planned → M7
- RU3.4 (user): Add a subsection in section 9 that lists the important files. This round: files that §9.1 and §9.2 depend on — planned → M7
- RU3.5 (user): Record in conventions the heading-hierarchy rules from the outline fixes, so the same nesting mistake is not repeated (RU2.1: a later H1 must not nest under the previous H1; a prose line must not become a parent bookmark) — applied → CONV4
- RU3.6 (user): Make §9.1 more descriptive for a first reading. Explain how the New and Legacy pass managers are wired under optimization levels, and how clang and opt relate. Answer whether `buildPerModuleDefaultPipeline(Level)` is used by both, and whether that makes their pass sequence the same — planned → M7
- RU3.7 (user): Define how section 9 stays current when LLVM upstream is pulled. This round: apply that method to §9.1 and §9.2 — planned → M7
- RU3.8 (user): Raise readability for a first-time reader. Keep the top-down boxed view, with clear entry/exit criteria and entry/exit points. Concentrate this cycle on §9.1 and §9.2; later sections wait. This limit applies to the content points above — planned → M7
- RU3.9 (user): Use diagrams and real code snippets in §9.1 and §9.2 — planned → M7
- RU3.10 (user): Pin-spot-check PassBuilder / BackendUtil / TargetPassConfig / example anchors against the pin (deferred at RU2 apply; copied from agent notes) — planned → M7

