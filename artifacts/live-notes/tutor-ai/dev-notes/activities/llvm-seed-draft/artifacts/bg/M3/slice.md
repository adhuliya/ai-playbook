# Slice M3

## Current Design

Ship one personal high-level LLVM report under `learning/llvm/docs/`, formats `report` and `html` only. Pin is `7a3b1d5c172a53b8d4167407290f1634b520c060`. Spine is tool-first, then IR-centric map (DC01). Research uses the pinned tree plus official LLVM docs only (DC04). Citations are sparse path+symbol anchors with short quotes; no line numbers (DC03). Support packs in repo-root `artifacts/` stay out of this activity unless a cite needs a tiny local copy. Evidence: `learning/llvm/docs/` scaffold builds; draft has the spine sections and Revision stub; PDF and HTML preview succeed.


- [ ] M3: Stitch the first draft into `learning/llvm/docs/`
  Author the ~7-page report from the packs on the DC01 spine. Sparse citations; no line numbers; pin in Revision stub; CLI try-it pointers. Research packs remain notes, not the product. Touches `learning/llvm/docs/` report sources (and tiny cited copies only if required).
  - reads: RD2, RD3, RD4, RD5, RD6, DD1, DD2, DD3
  - tests:
    - unit draft: spine-sections-present: tools, model/phases, IR, lowering/RISCV, CLI, Revision headings exist
    - unit draft: tools-tour-present: clang/opt/llc/lld covered
    - unit draft: mental-model-and-phases-present: IR-centric model and phase map present
    - unit draft: ir-overview-present: IR section present
    - unit draft: lowering-riscv-present: lowering and RISCV high-level present
    - unit draft: pin-in-revision: Revision names the pin commit
    - unit draft: sparse-citations-no-linenos: citations are path+symbol; no line-number cites
    - integration research-to-docs: packs-stitched-not-left-as-product: shipped prose lives in `learning/llvm/docs/`, not only packs
  - evidence:
    - heading and citation checks on `learning/llvm/docs/` report Markdown


## RD2: First high-level draft readable end-to-end
- kind: end-user-interface
- Ship a first draft of about 7 pages that you can read as a working high-level map and then extend. Voice is personal working notes to you alone. Map theory to source at several levels; keep lower levels as black boxes with clear inputs and outputs. Follow the tool-first plus map spine (DC01).


## RD3: Tools tour, core mental model, and phase map
- kind: end-user-interface
- Open with a day-to-day tools tour (`clang`, `opt`, `llc`, `lld`, and close companions). Then state one IR-centric core mental model and an end-to-end phase map. Separate necessary core from optional parts. Name entry and exit of each phase in source where the draft covers that phase (DC01).


## RD4: IR, lowering, and RISCV emphasis
- kind: end-user-interface
- Emphasize LLVM IR, lowering to machine instructions, and the RISCV backend at a high level. Language focus is C11 with some C++. Small subsystems (command line, common data structures, coding conventions, TableGen) may appear only as short pointers needed for the high-level map.


## RD5: Pin, citations, and Revision stub
- kind: internal-behavior
- The draft describes pinned `llvm-project` commit `7a3b1d5c172a53b8d4167407290f1634b520c060` (DC02). Citations use repo path + symbol and quote source lines; no line numbers. Use sparse anchors: a few citations per major section; short quotes only when they lock a claim (DC03). Include a Revision chapter stub ready for later catch-up entries. This activity does not run a catch-up sync.


## RD6: Research then stitch
- kind: internal-behavior
- Collect the high-level picture with sub-agents from the pinned tree and official LLVM docs (DC04). Stitch one coherent first draft in `learning/llvm/docs/`. Do not leave research-only notes as the shipped product. Do not treat random blogs as authority.

## Cases
- RD2: unit: spine-sections-present (planned for M3)
- RD3: unit: tools-tour-present (planned for M3)
- RD3: unit: mental-model-and-phases-present (planned for M3)
- RD4: unit: ir-overview-present (planned for M3)
- RD4: unit: lowering-riscv-present (planned for M3)
- RD5: unit: pin-in-revision (planned for M3)
- RD5: unit: sparse-citations-no-linenos (planned for M3)
- RD6: integration: packs-stitched-not-left-as-product (planned for M3)

### DD1: Document spine and voice
- cites: DC01
- Open with day-to-day tools (`clang`, `opt`, `llc`, `lld`, companions), then IR-centric mental model and phase map, IR overview, lowering + RISCV high level, CLI try-it pointers, Revision stub. Personal working notes to you alone. About seven pages. Defer deep TableGen, ADT, and Clang-internals chapters.


### DD2: Pin, citations, and research authority
- cites: DC02, DC03, DC04
- Describe submodule commit `7a3b1d5c172a53b8d4167407290f1634b520c060` in the Revision stub. Cite with path + symbol; quote only when it locks a claim; few anchors per major section. Gather from the pinned tree and official LLVM docs; reject random blogs as authority.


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

