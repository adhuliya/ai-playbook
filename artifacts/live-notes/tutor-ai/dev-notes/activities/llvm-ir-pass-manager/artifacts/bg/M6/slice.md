# Slice M6

## Current Design

Ship body-only `learning/llvm/docs/ir-pass-manager.md` as a working-notes chapter (same voice as the seed). Include it in the PDF via pandoc multi-file (`report.md` then `ir-pass-manager.md` in `learning/llvm/docs/scripts/build.sh`). Add only a thin stub under seed Pass structure; do not rewrite the skeleton. Cover clang/opt IR PM and llc through pre-ISel; machine PM is a pointer. Cite pinned `llvm-project` with sparse path+symbol anchors (same pin as seed). Research packs from slice explores under `artifacts/bg/` feed the draft; they are not the product. Evidence: required sections present; `learning/llvm/docs/` report PDF builds with the sibling included.


- [ ] M6: Apply RU2
  Verify and correct PDF outline nesting for seed Lowering / RISCV so §5 is not under §4 and §5.1+ are not under the prose “Shared after isel…” (RU2.1). Trim Navigate to a single seed IR-overview pointer without Pass-structure dual-cite or restated hierarchy/SSA (RU2.2–RU2.3). Touches `learning/llvm/docs/report.md`, `learning/llvm/docs/ir-pass-manager.md`, and rebuilds `learning/llvm/docs/report.pdf`.
  - reads: RD1, RD6, DD2, DD4
  - [ ] PDF outline hierarchy correct (RU2.1)
  - [ ] Navigate skeletal pointer only (RU2.2, RU2.3)
  - tests:
    - unit outline: pdf-outline-lowering: PDF bookmarks — §5 sibling of §4; §5.1–5.4 under §5; §6–8 siblings; no “Shared after isel” bookmark
    - unit chapter: navigate-seed-pointer: Navigate cites only `# LLVM IR overview`; no Pass-structure dual-cite; no restated Module→…/SSA bullet list
    - e2e docs: report-pdf-with-sibling: `./scripts/build.sh report` succeeds
  - evidence:
    - `cd learning/llvm/docs && ./scripts/build.sh report`
    - PDF outline walk (bookmark First/Next chain)


## RD1: Separate includable chapter file
- kind: software-interface
- Deliver the chapter as body-only `learning/llvm/docs/ir-pass-manager.md`. Include it into the report PDF via pandoc multi-file input in `learning/llvm/docs/scripts/build.sh` (`report.md` then `ir-pass-manager.md`) (DC03). Add a thin stub/link under the seed `## Pass structure` section in `learning/llvm/docs/report.md` only; do not rewrite the rest of the seed-draft skeleton. Preview may still be single-file unless extended later.


## RD6: Navigate and modify IR for passes
- kind: end-user-interface
- Give enough Module → Function → BasicBlock → Instruction / SSA navigation to read and write IR passes. Cover how to modify IR safely and where to look for utilities (`IRBuilder`, instruction/block helpers, common transform utilities). Prefer pointers into the seed IR overview over duplicating it; deepen only where pass work needs more.


### DD2: Sibling file, multi-file build, thin stub
- cites: DC03
- Deliver `learning/llvm/docs/ir-pass-manager.md` (body only, no YAML). Change `run_report` to `pandoc report.md ir-pass-manager.md …`. Under seed `## Pass structure`, add one short stub pointing at the deeper chapter. Leave the rest of `learning/llvm/docs/report.md` alone. HTML preview may stay single-file for now.


### DD4: Slice-sized research then stitch
- cites: DC01
- Honor CONV1: gather from focused explore reports (`artifacts/bg/explore-*.md`), then stitch one coherent chapter. Prefer official docs + pin over blogs. Point at seed IR overview instead of rewriting it.


## DC03: Sibling chapter + pandoc multi-file + thin stub
- level: design-choice
- chosen: Body-only `learning/llvm/docs/ir-pass-manager.md`; extend `learning/llvm/docs/scripts/build.sh` so pandoc takes `report.md` then `ir-pass-manager.md`; add a thin stub/link under seed `## Pass structure` in `learning/llvm/docs/report.md`; leave the rest of the skeleton untouched
- why: User chose grill option a; matches explore recommend; keeps chapter separate while PDF includes it and the seed still points readers there
- alternatives:
  - Multi-file with no stub: harder to discover from the seed map
  - Lua include filter / concat temp file: more machinery than needed for one sibling
  - Link-only stub without build change: PDF would omit the chapter


## DC01: Working-notes depth, complete picture
- level: design-choice
- chosen: Working-notes chapter (same voice as seed): sparse path+symbol anchors; complete enough picture to navigate, register, alter, debug, and place IR passes—including IR mutate utilities, intrinsics, and curated example passes—not a cookbook of every pass or every recipe
- why: Matches charter personal notes and seed voice; user chose option a and asked for complete picture with study/experiment pointers, not exhaustive recipes
- alternatives:
  - Cookbook of many end-to-end recipes: heavier maintenance; drifts from seed voice
  - Hybrid map + large recipe appendix: splits focus; more pages than needed for day-to-day map


## RU2: Outline nesting + skeletal boxed-view review

status: closed
scope: milestones M1–M5; critic focus: factual correctness of chapter details; skeletal guidelines so the reader can form a boxed high-level view with incremental detailing (seed map stays the box; chapter deepens without rewriting the spine)

state: Active; M5 checked. agent-review report ready (env ready; M1 fail on
H1-first vs pagebreak; M2–M5 pass). Critics: no must; skeletal keeps
honored. Applied: hierarchy verify/harden + Navigate skeletal → M6; M1
score noted.

- RU2.1 (user): Fix PDF hierarchy completely: section 5 must not nest under section 4; sections 5.1–8 must not nest under the prose “Shared after isel: MIR passes…” (seed Lowering / RISCV region in `learning/llvm/docs/report.md` and any related PDF outline/TOC cause) — planned → M6
- RU2.2 (agent-review): Drop duplicate IR hierarchy / SSA restatement in Navigate; keep one pointer to seed `# LLVM IR overview` plus mutate-utilities table and verifier habit (`learning/llvm/docs/ir-pass-manager.md` Navigate; CONV2 / RD6) — planned → M6
- RU2.3 (agent-review): Point Navigate only at `# LLVM IR overview` (Module→Function); do not cite Pass structure for the IR walk — planned → M6
- RU2.4 (agent-review): Score M1 body-only as no YAML + H1 after optional typst `#pagebreak()`; do not treat M1.md fail as RD1 unmet; leave pagebreak in place (aligns with M5 / RU1.1) — noted: M5 pagebreak intentional; M1 H1-first check too strict; RD1 not unmet

