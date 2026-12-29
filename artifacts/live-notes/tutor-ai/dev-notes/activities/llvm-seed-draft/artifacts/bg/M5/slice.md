# Slice M5

## Current Design

Ship one personal high-level LLVM report under `learning/llvm/docs/`, formats `report` and `html` only. Pin is `7a3b1d5c172a53b8d4167407290f1634b520c060`. Keep the tool-first plus map spine; grow surgically ~+2 pages for RU1 topics (DC05). Research uses the pinned tree plus official LLVM docs (DC04); ELF tool option lists may use trusted man-page references. Citations stay sparse path+symbol anchors. Evidence: draft sections for RU1 topics present; PDF and HTML preview still succeed (re-run e2e on M5).


- [ ] M5: Apply RU1 (review milestone)
  Surgically extend `learning/llvm/docs/report.md` for RU1.1–RU1.8 while keeping the skeleton (~+2 pages). Research from pin + official docs (ELF man-pages allowed for tool options). Re-run report PDF and HTML preview e2e. Touches `learning/llvm/docs/report.md`, optional `learning/llvm/docs/refs.bib`, build outputs under `learning/llvm/docs/`.
  - reads: RD2, RD3, RD7, DD1, DD4, REF2
  - [ ] Adjacent map: MLIR, Profiling, BOLT (RU1.1)
  - [ ] Pass structure clang/opt/llc + dump tips (RU1.2)
  - [ ] Clang driver stage options (RU1.3)
  - [ ] `llvm-mc` vs `clang -c` (RU1.4)
  - [ ] Full/Thin LTO with lld (RU1.5)
  - [ ] Phase entry/exit under end-to-end clang driver (RU1.6)
  - [ ] CPU/subtarget attribute listing (RU1.7)
  - [ ] ELF exploration tools section (RU1.8)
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
    - `cd learning/llvm/docs && ./scripts/build.sh report`
    - preview path per BUILD.md


## RD2: First high-level draft readable end-to-end
- kind: end-user-interface
- revised-by: RU1.1–RU1.8
- Ship a high-level draft you can read as a working map and then extend. Keep the tool-first plus map skeleton (DC01, DC05). Grow surgically by about two pages for RU1 topics; do not rewrite the spine. Voice is personal working notes to you alone. Map theory to source at several levels; keep lower levels as black boxes with clear inputs and outputs.


## RD3: Tools tour, core mental model, and phase map
- kind: end-user-interface
- revised-by: RU1.3, RU1.4, RU1.6
- Open with a day-to-day tools tour (`clang`, `opt`, `llc`, `lld`, and close companions including `llvm-mc` where relevant). Then state one IR-centric core mental model and an end-to-end phase map. Clarify that phase entry/exit stay the same when the clang driver runs end-to-end (driver orchestrates the same stages). For each stage shown via separate tools, also show clang driver options that invoke the same work. Separate necessary core from optional parts. Name entry and exit of each phase in source where the draft covers that phase (DC01).


## RD7: Skeleton extension topics (RU1)
- kind: end-user-interface
- revised-by: RU1.1–RU1.8
- Surgically add short sections that keep the skeleton: MLIR / Profiling / BOLT related to the map (I/O and when-to-use for MLIR; where instrumentation and post-link optimize sit); pass structure across Clang AST, LLVM IR, SelectionDAG, and MC (new vs legacy pass manager by use; dump-pass tips); clang-driven stage options; `llvm-mc` vs `clang -c` caveats; Full/Thin LTO with lld vs clang/opt/llc; processor/subtarget attribute listing via llc/clang; ELF exploration tools (`objdump`, `readelf`, `nm`, `strings`, `ldd`, …) with key options. Official docs and pin first; ELF tool references may use trusted web man-pages (DC04, DC05).

## Cases
- RD2: re-run M5)
- RD3: unit: clang-driver-stages (planned for M5)
- RD3: unit: phase-entry-exit-under-driver (planned for M5)
- RD3: unit: llvm-mc-mentioned (planned for M5)
- RD7: unit: mlir-profile-bolt (planned for M5)
- RD7: unit: pass-structure (planned for M5)
- RD7: unit: lto-lld (planned for M5)
- RD7: unit: cpu-attrs (planned for M5)
- RD7: unit: elf-tools (planned for M5)
- RD7: e2e: report-pdf-and-html (planned for M5)

### DD1: Document spine and voice
- cites: DC01, DC05
- Keep day-to-day tools, IR-centric mental model and phase map, IR overview, lowering + RISCV, CLI try-it, Revision. Personal working notes. Grow surgically for RU1; do not rewrite the spine. Defer deep TableGen, ADT, and Clang-internals encyclopedias.


### DD4: RU1 surgical extensions
- cites: DC05, DC04
- Add short sections for MLIR/Profiling/BOLT; pass managers across AST/IR/DAG/MC with dump tips; clang driver stage options; `llvm-mc` caveats; Full/Thin LTO with lld; phase entry/exit under the driver; CPU/subtarget attribute listing; ELF exploration tools. Touch `learning/llvm/docs/report.md` (and minimal `refs.bib` if needed). Re-run report PDF + HTML e2e after edits.


## DC01: Tool-first plus map spine
- level: design-choice
- chosen: First draft opens with a day-to-day tools tour (`clang`, `opt`, `llc`, `lld`, and close companions), then folds in the IR-centric core mental model and end-to-end phase map. Continue with IR overview, lowering + RISCV at high level, try-from-CLI pointers, and a Revision stub. Defer deep TableGen, ADT, and Clang-internals chapters.
- why: User asked for option b with option a. Tools give an immediate working entry; the map keeps the charter's high-level↔source navigation.
- alternatives:
  - Map-only spine (option a alone): rejected; user wants tools first as well.
  - Tool-only without phase/IR map: rejected; charter needs a core mental model and phase crossings.
  - RISCV-weighted spine (option c): rejected; not chosen.


## DC05: Keep skeleton; grow surgically ~+2 pages
- level: design-choice
- revised-by: RU1.1–RU1.8
- chosen: Keep the existing tool-first plus map spine. Add RU1 topics as short surgical sections (~two pages total growth). Do not rewrite the skeleton flow.
- why: User review RU1; first version helpful; minor additions only.
- alternatives:
  - Rewrite spine around MLIR/LTO/pass managers: rejected; user wants to keep the skeleton.
  - Defer all RU1 topics to a sibling activity: rejected; user asked to apply on this draft.

## DC04: Research from pin plus official LLVM docs
- level: major-implementation-detail
- chosen: Sub-agents research the pinned `llvm-project` tree and official LLVM docs (llvm.org / in-project docs matching that era). Ship only claims that tie back to the tree or those docs. Do not treat random blogs as authority.
- why: User chose (a). Balances web gather with a trustworthy stitch.
- alternatives:
  - Pinned tree only: rejected; official docs help the high-level map.
  - Tree + official docs + tertiary allowlist: rejected; not chosen.


- REF2: llvm-project pin for this draft
  - source: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`
  - kept: context-only
  - learned: Submodule tip at create time; Revision stub names this commit.


## RU1: Surgical skeleton extensions

status: closed
scope: milestones M1–M4

state: Status Active; all milestones M1–M4 checked; first ~7-page draft shipped in `learning/llvm/docs/report.md`. User keeps the skeleton flow and wants minor surgical additions (~+2 pages). No prior RU cycle. Applied as review milestone M5.

- RU1.1 (user): Relate MLIR, Profiling, and BOLT to the skeleton — small dedicated sections: where instrumentation/optimization sits; MLIR pipeline I/O and a rule of thumb for when to use it — planned → M5
- RU1.2 (user): New section on pass structure in clang, opt, and llc — how passes on Clang AST, LLVM IR, SelectionDAG, and MC are managed; core skeleton plus new vs legacy pass manager by use; how to dump passes and their info at stages — planned → M5
- RU1.3 (user): For each stage shown via separate tools, also show whether/how clang (driver options) can invoke the same opt/llc-style operations — planned → M5
- RU1.4 (user): Mention `llvm-mc` — usable in place of `clang -c` with caveats — planned → M5
- RU1.5 (user): Full/Thin LTO with lld — how lld interacts with clang/opt pipeline or pass manager to optimize, then uses llc toward object code and linking — planned → M5
- RU1.6 (user): Clarify whether phase entry/exit stay the same when the clang driver runs end-to-end — planned → M5
- RU1.7 (user): How to list attributes of a particular processor or subtarget — via llc and/or clang — planned → M5
- RU1.8 (user): New section on ELF exploration tools (`objdump`, `readelf`, `nm`, `strings`, `ldd`, etc.) with most important options; may use web resources for reference — planned → M5

