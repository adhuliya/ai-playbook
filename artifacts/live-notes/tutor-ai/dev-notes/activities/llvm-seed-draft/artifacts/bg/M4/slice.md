# Slice M4

## Current Design

Ship one personal high-level LLVM report under `learning/llvm/docs/`, formats `report` and `html` only. Pin is `7a3b1d5c172a53b8d4167407290f1634b520c060`. Spine is tool-first, then IR-centric map (DC01). Research uses the pinned tree plus official LLVM docs only (DC04). Citations are sparse path+symbol anchors with short quotes; no line numbers (DC03). Support packs in repo-root `artifacts/` stay out of this activity unless a cite needs a tiny local copy. Evidence: `learning/llvm/docs/` scaffold builds; draft has the spine sections and Revision stub; PDF and HTML preview succeed.


- [ ] M4: e2e build of the seed report
  Confirm the Goal: PDF report and HTML preview build from `learning/llvm/docs/`; spine and Revision remain present after build. Touches `learning/llvm/docs/` build outputs.
  - reads: RD1, RD2, DD3
  - tests:
    - e2e docs: report-pdf-and-html: report PDF and HTML preview build succeed; required spine headings still present
  - evidence:
    - `learning/llvm/docs/scripts/build.sh` (report + html per BUILD.md)


## RD1: Scaffold docs with dev-doc report and html
- kind: software-interface
- Create `learning/llvm/docs/` with the `dev-doc` skill using formats `report` and `html` only. Build and preview scripts must work for that directory. Do not add deck, poster, cheatsheet, docx, or latex starters.


## RD2: First high-level draft readable end-to-end
- kind: end-user-interface
- Ship a first draft of about 7 pages that you can read as a working high-level map and then extend. Voice is personal working notes to you alone. Map theory to source at several levels; keep lower levels as black boxes with clear inputs and outputs. Follow the tool-first plus map spine (DC01).


## Cases
- RD2: e2e: report-pdf-and-html (planned for M4)

### DD3: Scaffold then research packs then stitch
- cites: DC01, DC04
- First create `learning/llvm/docs/` via `dev-doc` (`report`,`html`). Then write research packs under this activity's `artifacts/` (tools, phases/model, IR, lowering/RISCV). Then stitch one coherent `learning/llvm/docs/` draft from those packs. Research-only notes are not the shipped product.


## DC01: Tool-first plus map spine
- level: design-choice
- chosen: First draft opens with a day-to-day tools tour (`clang`, `opt`, `llc`, `lld`, and close companions), then folds in the IR-centric core mental model and end-to-end phase map. Continue with IR overview, lowering + RISCV at high level, try-from-CLI pointers, and a Revision stub. Defer deep TableGen, ADT, and Clang-internals chapters.
- why: User asked for option b with option a. Tools give an immediate working entry; the map keeps the charter's high-level↔source navigation.
- alternatives:
  - Map-only spine (option a alone): rejected; user wants tools first as well.
  - Tool-only without phase/IR map: rejected; charter needs a core mental model and phase crossings.
  - RISCV-weighted spine (option c): rejected; not chosen.


## DC04: Research from pin plus official LLVM docs
- level: major-implementation-detail
- chosen: Sub-agents research the pinned `llvm-project` tree and official LLVM docs (llvm.org / in-project docs matching that era). Ship only claims that tie back to the tree or those docs. Do not treat random blogs as authority.
- why: User chose (a). Balances web gather with a trustworthy stitch.
- alternatives:
  - Pinned tree only: rejected; official docs help the high-level map.
  - Tree + official docs + tertiary allowlist: rejected; not chosen.

