# Slice M1

## Current Design

Ship one personal high-level LLVM report under `learning/llvm/docs/`, formats `report` and `html` only. Pin is `7a3b1d5c172a53b8d4167407290f1634b520c060`. Spine is tool-first, then IR-centric map (DC01). Research uses the pinned tree plus official LLVM docs only (DC04). Citations are sparse path+symbol anchors with short quotes; no line numbers (DC03). Support packs in repo-root `artifacts/` stay out of this activity unless a cite needs a tiny local copy. Evidence: `learning/llvm/docs/` scaffold builds; draft has the spine sections and Revision stub; PDF and HTML preview succeed.


- [ ] M1: Scaffold `learning/llvm/docs/` for report and html
  Create `learning/llvm/docs/` with `.agents/skills/dev-doc/scripts/scaffold.sh` using `--formats=report,html` only. Confirm build and preview scripts exist and a smoke report build works. Touches `learning/llvm/docs/` only (scaffold tree).
  - reads: RD1, DD3
  - tests:
    - unit scaffold: formats-report-html-only: only report and html starters present
    - unit scaffold: build-scripts-present: `scripts/build.sh` and preview entry exist
    - integration docs-scaffold: report-build-smoke: `learning/llvm/docs/scripts/build.sh` report (or equivalent) succeeds
  - evidence:
    - `ls docs && learning/llvm/docs/scripts/build.sh` (or BUILD.md-named command)


## RD1: Scaffold docs with dev-doc report and html
- kind: software-interface
- Create `learning/llvm/docs/` with the `dev-doc` skill using formats `report` and `html` only. Build and preview scripts must work for that directory. Do not add deck, poster, cheatsheet, docx, or latex starters.


## Cases
- RD1: unit: formats-report-html-only (planned for M1)
- RD1: unit: build-scripts-present (planned for M1)
- RD1: integration: report-build-smoke (planned for M1)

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

