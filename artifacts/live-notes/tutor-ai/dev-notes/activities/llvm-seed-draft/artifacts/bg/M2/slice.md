# Slice M2

## Current Design

Ship one personal high-level LLVM report under `learning/llvm/docs/`, formats `report` and `html` only. Pin is `7a3b1d5c172a53b8d4167407290f1634b520c060`. Spine is tool-first, then IR-centric map (DC01). Research uses the pinned tree plus official LLVM docs only (DC04). Citations are sparse path+symbol anchors with short quotes; no line numbers (DC03). Support packs in repo-root `artifacts/` stay out of this activity unless a cite needs a tiny local copy. Evidence: `learning/llvm/docs/` scaffold builds; draft has the spine sections and Revision stub; PDF and HTML preview succeed.


- [ ] M2: Research packs for the spine
  Launch sub-agents to gather tools, phases/model, IR, and lowering/RISCV packs from the pinned tree and official LLVM docs. Write packs under `.dev-notes/activities/seed-draft/artifacts/`. Each pack lists candidate path+symbol anchors. Touches activity `artifacts/` and `references.md` only.
  - reads: RD6, DD2, DD3, REF1, REF2
  - tests:
    - unit research: packs-cover-spine: tools, phases/model, IR, lowering/RISCV packs exist with anchors
  - evidence:
    - `ls .dev-notes/activities/seed-draft/artifacts/` and pack headings check


## RD6: Research then stitch
- kind: internal-behavior
- Collect the high-level picture with sub-agents from the pinned tree and official LLVM docs (DC04). Stitch one coherent first draft in `learning/llvm/docs/`. Do not leave research-only notes as the shipped product. Do not treat random blogs as authority.

## Cases
- RD6: unit: packs-cover-spine (planned for M2)

### DD2: Pin, citations, and research authority
- cites: DC02, DC03, DC04
- Describe submodule commit `7a3b1d5c172a53b8d4167407290f1634b520c060` in the Revision stub. Cite with path + symbol; quote only when it locks a claim; few anchors per major section. Gather from the pinned tree and official LLVM docs; reject random blogs as authority.


### DD3: Scaffold then research packs then stitch
- cites: DC01, DC04
- First create `learning/llvm/docs/` via `dev-doc` (`report`,`html`). Then write research packs under this activity's `artifacts/` (tools, phases/model, IR, lowering/RISCV). Then stitch one coherent `learning/llvm/docs/` draft from those packs. Research-only notes are not the shipped product.


## DC02: Pin current submodule tip
- level: design-choice
- chosen: The first draft describes `llvm-project` commit `7a3b1d5c172a53b8d4167407290f1634b520c060`. The Revision stub names that pin.
- why: User chose (a). Matches the already checked-out submodule; no retarget before the seed draft.
- alternatives:
  - Pin a release tag: rejected; not chosen.
  - Defer pin text: rejected; pin is fixed for this draft.


## DC03: Sparse citation anchors
- level: design-choice
- chosen: A few path+symbol citations per major section (tools, phases, IR, lowering/RISCV). Quote short snippets only where they lock a claim. Prefer a clear map over dense source coverage.
- why: User chose (a). Fits a ~7-page seed you can extend.
- alternatives:
  - Dense anchors throughout: rejected; too atlas-like for the seed length.
  - Prose-first with TODO cite markers: rejected; seed must carry real citations.


## DC04: Research from pin plus official LLVM docs
- level: major-implementation-detail
- chosen: Sub-agents research the pinned `llvm-project` tree and official LLVM docs (llvm.org / in-project docs matching that era). Ship only claims that tie back to the tree or those docs. Do not treat random blogs as authority.
- why: User chose (a). Balances web gather with a trustworthy stitch.
- alternatives:
  - Pinned tree only: rejected; official docs help the high-level map.
  - Tree + official docs + tertiary allowlist: rejected; not chosen.

## DC01: Tool-first plus map spine
- level: design-choice
- chosen: First draft opens with a day-to-day tools tour (`clang`, `opt`, `llc`, `lld`, and close companions), then folds in the IR-centric core mental model and end-to-end phase map. Continue with IR overview, lowering + RISCV at high level, try-from-CLI pointers, and a Revision stub. Defer deep TableGen, ADT, and Clang-internals chapters.
- why: User asked for option b with option a. Tools give an immediate working entry; the map keeps the charter's high-level↔source navigation.
- alternatives:
  - Map-only spine (option a alone): rejected; user wants tools first as well.
  - Tool-only without phase/IR map: rejected; charter needs a core mental model and phase crossings.
  - RISCV-weighted spine (option c): rejected; not chosen.


- REF1: Project charter
  - source: `.dev-notes/definition.md`
  - kept: context-only
  - learned: Personal LLVM reference in `learning/llvm/docs/`; report+html via `dev-doc`; pin + catch-up; IR/lowering/RISCV emphasis.


- REF2: llvm-project pin for this draft
  - source: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`
  - kept: context-only
  - learned: Submodule tip at create time; Revision stub names this commit.


