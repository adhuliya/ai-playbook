# Design Decisions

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

## DC05: Keep skeleton; grow surgically ~+2 pages
- level: design-choice
- revised-by: RU1.1–RU1.8
- chosen: Keep the existing tool-first plus map spine. Add RU1 topics as short surgical sections (~two pages total growth). Do not rewrite the skeleton flow.
- why: User review RU1; first version helpful; minor additions only.
- alternatives:
  - Rewrite spine around MLIR/LTO/pass managers: rejected; user wants to keep the skeleton.
  - Defer all RU1 topics to a sibling activity: rejected; user asked to apply on this draft.

## DC06: Linker knobs via Wl and Xlinker only
- level: design-choice
- revised-by: RU2.1
- chosen: Document linker arg forwarding as `-Wl,` / `-Xlinker` (reaching lld when `-fuse-ld=lld`). Do not mention `-Xlld` in the report.
- why: User applied RU2 with that constraint; clang has no `-Xlld` twin of `-Xclang`.
- alternatives:
  - Mention `-Xlld` as a common mistake: rejected; user said do not mention it.

## DC07: Diagrams plus a complementary excerpt walk
- level: design-choice
- revised-by: RU3.3, RU3.6
- chosen: Keep five quick-reference diagrams on the seed spine, including the IR ladder. Add a short excerpt walk beside that ladder: one tiny C function, a few lines each of Clang AST, LLVM IR at emit, LLVM IR just before codegen, MIR, MC, and assembly. Later stages use RISCV. The two IR excerpts use an opt level that changes the IR. Layout may be connected blocks that fill the page. Do not put the figures or excerpts in the pass-manager chapter.
- why: User kept every diagram and asked for snippets that complement the ladder.
- alternatives:
  - Snippets instead of the IR ladder diagram: rejected; the snippets complement the diagram.
  - Ladder diagram without snippets: rejected; the user wants each form visible.
  - Drop the other four diagrams: rejected; the user said to keep all diagrams.

## DC08: Clang driver target selection and precompile
- level: design-choice
- revised-by: RU5.1, RU5.2
- chosen: Document Clang driver target selection as `--target`, `-march`, `-mcpu`, `-mabi`, and `--print-supported-cpus`. On RISC-V, `-march` selects the subtarget. Keep `-mattr` as the `llc` spelling. Add a short `--precompile` example that produces a precompiled header and one line that uses it. Do not write a modules guide.
- why: User review RU5. The report had the `llc` knobs and only one Clang fragment.
- alternatives:
  - Leave target selection on `llc` only: rejected; the user asked for the Clang driver.
  - Full precompiled-header and modules chapter: rejected; basic usage only.
