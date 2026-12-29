# Goal

Ship a separate working-notes chapter on the LLVM IR pass manager and pass authoring (`learning/llvm/docs/ir-pass-manager.md`), included into the seed report PDF without rewriting the core skeleton. See `spec-req-def.md` (RD1–RD11).

# Scope

Build on `seed-draft`. Leave that activity's core skeleton as the high-level map. Working-notes chapter covers: how the IR PM runs and is altered (source + CLI); debug; analysis-use conventions; navigate and modify IR (utilities); function vs module preference; pass entry/exit and registration across clang/opt/llc (llc through pre-ISel); LTO thin/full placement; IR intrinsics; curated in-tree example passes to study and experiment. Deliver as `learning/llvm/docs/ir-pass-manager.md`, included via pandoc multi-file build, with a thin stub under seed Pass structure (DC03).

# Background and Special Notes

- Sibling / predecessor: `seed-draft` (Paused; draft in `learning/llvm/docs/report.md`).
- Charter: `.dev-notes/definition.md` — personal working notes; `learning/llvm/docs/` report + html; pin-based citations.
- Slice explores: `artifacts/bg/explore-*.md` (CONV1). Do not rewrite the seed skeleton.

# Current Plan

1. M1: wire include plumbing (sibling file, `build.sh`, thin stub) and smoke the PDF.
2. M2: draft PM wiring / alter / debug sections from `explore-pm-entry` (and related).
3. M3: draft authoring sections from `explore-ir-utils`, `explore-aa-dt`, and registration material.
4. M4: draft LTO / intrinsics / example-pass sections; polish; run e2e PDF with sibling included.
Use slice-sized workers when building (CONV1). Authority: pin + official LLVM docs.

# Milestones

- [x] M1: Include plumbing and seed stub
  Create body-only `learning/llvm/docs/ir-pass-manager.md` (H1 + short placeholder). Update `learning/llvm/docs/scripts/build.sh` so pandoc takes `report.md` then `ir-pass-manager.md`. Add a thin stub under `## Pass structure` in `learning/llvm/docs/report.md`. Smoke-build the PDF so the sibling is in the pipeline. Touches `learning/llvm/docs/ir-pass-manager.md`, `learning/llvm/docs/scripts/build.sh`, `learning/llvm/docs/report.md`.
  - reads: RD1, DD2
  - tests:
    - unit include: sibling-file-present: `learning/llvm/docs/ir-pass-manager.md` exists, body-only
    - unit include: build-multifile: `build.sh` lists both markdown inputs
    - unit include: seed-stub-present: Pass structure has thin pointer to chapter
    - integration include: pdf-embeds-sibling: `./scripts/build.sh report` succeeds after multi-file change
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`

- [x] M2: IR PM run, alter, and debug (through llc pre-ISel)
  Write chapter sections for how the IR PM is wired in clang/opt and llc through pre-ISel, how to alter pipelines in source and on the CLI, and how to debug. Point beyond pre-ISel to the seed. Use `artifacts/bg/explore-pm-entry.md`. Touches `learning/llvm/docs/ir-pass-manager.md` (and `learning/llvm/docs/refs.bib` only if a new citation needs it).
  - reads: RD2, RD3, RD4, DD1, DD3, DD4, REF2
  - tests:
    - unit chapter: clang-opt-llc-preisel: wiring section present with path+symbol anchors
    - unit chapter: source-and-cli-alter: source + CLI alter section present
    - unit chapter: debug-levers: debug levers section present
  - evidence:
    - section presence check in `learning/llvm/docs/ir-pass-manager.md`

- [x] M3: IR authoring — navigate, analyses, kinds, registration
  Write sections for IR navigate/modify + utility homes, analysis-use conventions (AA, DT, LVI/ranges), function vs module preference, and pass entry/exit plus registration/tool placement. Prefer pointers into the seed IR overview. Use `explore-ir-utils.md` and `explore-aa-dt.md`. Touches `learning/llvm/docs/ir-pass-manager.md`.
  - reads: RD5, RD6, RD7, RD8, DD1, DD4, REF3
  - tests:
    - unit chapter: analysis-conventions: AA/DT/range conventions present
    - unit chapter: navigate-modify-utils: navigate + utility lookup present
    - unit chapter: function-vs-module: preference guidance present
    - unit chapter: entry-exit-register-placement: entry/exit + register + tool placement present
  - evidence:
    - section presence check in `learning/llvm/docs/ir-pass-manager.md`

- [x] M4: LTO, intrinsics, examples, and e2e PDF
  Write LTO thin/full placement and assurance, intrinsics use/add, and curated in-tree example passes (from `explore-lto-pipes`, `explore-intrinsics`, `explore-ex-passes`). Polish sparse citations. Confirm Goal via report PDF with sibling included. Touches `learning/llvm/docs/ir-pass-manager.md`, `learning/llvm/docs/report.pdf` (build output), optionally `learning/llvm/docs/refs.bib`.
  - reads: RD9, RD10, RD11, DD1, DD2, DD4
  - tests:
    - unit chapter: lto-thin-full-placement: LTO section present
    - unit chapter: intrinsics-use-add: intrinsics section present
    - unit chapter: example-passes-curated: curated examples with run hints present
    - e2e docs: report-pdf-with-sibling: PDF build succeeds; chapter content in product path
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`

- [x] M5: Apply RU1
  Put the IR pass-manager chapter on its own PDF page (RU1.1). Fix table cell overflow in the Typst PDF so dense path/code cells wrap instead of clipping (RU1.2). Touches `learning/llvm/docs/ir-pass-manager.md`, `learning/llvm/docs/style-overrides.typ`, and rebuilds `learning/llvm/docs/report.pdf`.
  - reads: RD1, DD2
  - [x] Chapter starts on a new page (RU1.1)
  - [x] Table cells wrap / no overflow (RU1.2)
  - tests:
    - unit layout: chapter-pagebreak: typst pagebreak before chapter H1
    - unit layout: table-cells-wrap: table/raw wrap rules in style-overrides
    - e2e docs: report-pdf-with-sibling: `./scripts/build.sh report` succeeds
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`

# Next Steps

1. In progress: review RU2 (agent-review + user hierarchy point)
2. After report: `apply-review` (do not mark-completed while RU2 open)
# Notes by User

- Chose working-notes depth (grill option a). Want a complete picture: pass entry/exit, registration, navigate IR, modify IR and where utility functions live, adding LLVM IR intrinsics, plus other necessary pieces. Refer to example passes in source to explore, study, and experiment.
- Experiment surface: in-tree pointers only (grill a); no out-of-tree sample pass tree.
- Include: `learning/llvm/docs/ir-pass-manager.md` + build multi-file + thin stub in seed Pass structure (grill a).
- llc: option a; passes up to pre-ISel that llc invokes are in scope.
- Side note: use optimal/slice-sized sub-agents for pass-manager exploration so they are not overwhelmed with context (CONV1).
- Last check: draft from RD1–RD11 + DC01–DC04 (grill a); no extra page cap.


# Requirement Definition

## Problem: Seed map names pass structure; day-to-day IR pass work needs a deeper chapter

`seed-draft` shipped a high-level LLVM working map in `learning/llvm/docs/report.md`, including a seed-level Pass structure note. That map stays the spine. When you change or add IR passes across clang, opt, and llc (and LTO), you need a working chapter that stays in its own file, cites the pin, and includes into the report—without rewriting the skeleton. This activity writes that chapter under the charter in `.dev-notes/definition.md`.

## RD1: Separate includable chapter file
- kind: software-interface
- Deliver the chapter as body-only `learning/llvm/docs/ir-pass-manager.md`. Include it into the report PDF via pandoc multi-file input in `learning/llvm/docs/scripts/build.sh` (`report.md` then `ir-pass-manager.md`) (DC03). Add a thin stub/link under the seed `## Pass structure` section in `learning/llvm/docs/report.md` only; do not rewrite the rest of the seed-draft skeleton. Preview may still be single-file unless extended later.

## RD2: How the IR pass manager runs in clang, opt, and partly llc
- kind: end-user-interface
- Explain how the (new) IR pass manager is wired for `clang`, `opt`, and `llc` through pre-ISel passes llc invokes (DC04). Machine/codegen and legacy PM beyond pre-ISel stay at pointer depth to the seed and official docs. Tie claims to the pinned `llvm-project` and official docs.

## RD3: Alter the pass manager in source and on the CLI
- kind: end-user-interface
- Show how to change pipelines in source (PassBuilder / registration hooks) and via command-line levers (`-passes=`, `-mllvm`, related flags). Enough to try and to find the right source entry.

## RD4: Debug the pass manager and passes
- kind: end-user-interface
- Document practical debug levers: print/list pipelines, debug-pass-manager, print-before/after, crash bisect patterns, and clang/`-mllvm` equivalents where they differ.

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

## RD9: LTO thin/full placement and assurance
- kind: end-user-interface
- Explain how to decide whether a pass should run under ThinLTO and/or Full LTO, which pipelines to hook, and how to verify it actually runs there.

## RD10: LLVM IR intrinsics for pass authors
- kind: end-user-interface
- Explain how to use existing LLVM IR intrinsics from a pass and how to add a new intrinsic when needed (declaration sites, TableGen/IR hooks at working-note depth, and where to start in-tree).

## RD11: In-tree example passes to study and experiment
- kind: end-user-interface
- Point to concrete in-tree example / teaching / small real passes (paths + symbols) the reader can open, study, and experiment with under `opt` / clang. Prefer a short curated set over an encyclopedia. No out-of-tree sample pass tree in this activity (DC02).
The DC entries below are choice history. The current statements are the DD blocks in spec-design.md.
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

- TC1 (RD1, includable file): unit include: sibling-file-present; unit include: build-multifile; unit include: seed-stub-present; integration include: pdf-embeds-sibling
- TC2 (RD2, PM wiring): unit chapter: clang-opt-llc-preisel
- TC3 (RD3, alter): unit chapter: source-and-cli-alter
- TC4 (RD4, debug): unit chapter: debug-levers
- TC5 (RD5, analyses): unit chapter: analysis-conventions
- TC6 (RD6, IR mutate): unit chapter: navigate-modify-utils
- TC7 (RD7, pass kinds): unit chapter: function-vs-module
- TC8 (RD8, register): unit chapter: entry-exit-register-placement
- TC9 (RD9, LTO): unit chapter: lto-thin-full-placement
- TC10 (RD10, intrinsics): unit chapter: intrinsics-use-add
- TC11 (RD11, examples): unit chapter: example-passes-curated; e2e docs: report-pdf-with-sibling
- TC1 layout (RD1, RU1): unit layout: chapter-pagebreak; unit layout: table-cells-wrap; e2e docs: report-pdf-with-sibling

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | unit: sibling-file-present (done by M1); unit: build-multifile (done by M1); unit: seed-stub-present (done by M1); integration: pdf-embeds-sibling (done by M1); unit: chapter-pagebreak (done by M5); unit: table-cells-wrap (done by M5); e2e: report-pdf-with-sibling (done by M5) | `learning/llvm/docs/ir-pass-manager.md`; `learning/llvm/docs/scripts/build.sh`; `learning/llvm/docs/report.md`; `learning/llvm/docs/style-overrides.typ`; `learning/llvm/docs/report.pdf` |
| RD2 | TC2 | unit: clang-opt-llc-preisel (done by M2) | `learning/llvm/docs/ir-pass-manager.md` |
| RD3 | TC3 | unit: source-and-cli-alter (done by M2) | `learning/llvm/docs/ir-pass-manager.md` |
| RD4 | TC4 | unit: debug-levers (done by M2) | `learning/llvm/docs/ir-pass-manager.md` |
| RD5 | TC5 | unit: analysis-conventions (done by M3) | `learning/llvm/docs/ir-pass-manager.md` |
| RD6 | TC6 | unit: navigate-modify-utils (done by M3) | `learning/llvm/docs/ir-pass-manager.md` |
| RD7 | TC7 | unit: function-vs-module (done by M3) | `learning/llvm/docs/ir-pass-manager.md` |
| RD8 | TC8 | unit: entry-exit-register-placement (done by M3) | `learning/llvm/docs/ir-pass-manager.md` |
| RD9 | TC9 | unit: lto-thin-full-placement (done by M4) | `learning/llvm/docs/ir-pass-manager.md` |
| RD10 | TC10 | unit: intrinsics-use-add (done by M4) | `learning/llvm/docs/ir-pass-manager.md` |
| RD11 | TC11 | unit: example-passes-curated (done by M4); e2e: report-pdf-with-sibling (done by M4) | `learning/llvm/docs/ir-pass-manager.md`; `learning/llvm/docs/report.pdf` |
