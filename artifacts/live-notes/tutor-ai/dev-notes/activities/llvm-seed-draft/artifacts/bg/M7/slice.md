# Slice M7

## Current Design

Ship one personal high-level LLVM report under `learning/llvm/docs/`, formats `report` and `html` only. Pin is `7a3b1d5c172a53b8d4167407290f1634b520c060`. Keep the tool-first plus map spine. RU3 adds a few spine diagrams, a short IR-ladder excerpt walk, BOLT's MC home, and the two profiling insertion sites. Body font stays 8pt. Inline code in a table cell stays inside its line. Research uses the pinned tree plus official LLVM docs (DC04). Citations stay sparse path+symbol anchors. Do not edit the pass-manager chapter prose. Evidence: PDF and HTML preview still succeed.


- [ ] M7: Apply RU3
  Add BOLT's MC home and the two profiling insertion sites in the seed report. Add the five quick-reference diagrams and the complementary C-to-assembly excerpt walk in the seed chapters. Keep body font at 8pt, and make inline code in a table cell stay inside its line. Do not change prose in the included pass-manager chapter. Touches the seed report and the shared report style. Re-run the report PDF and HTML build.
  - reads: RD2, RD7, DD1, DD6, REF2
  - [ ] BOLT MC sentence (RU3.1)
  - [ ] Profiling two homes (RU3.2)
  - [ ] Five quick-reference diagrams (RU3.3)
  - [ ] Table inline-code overlap fix; font stays 8pt (RU3.4)
  - [ ] Leave pass-manager chapter prose unchanged (RU3.5)
  - [ ] Excerpt walk beside the IR ladder (RU3.6)
  - tests:
    - unit draft: bolt-mc-from-elf: BOLT paragraph names disassembly of a linked ELF into MCInst
    - unit draft: profile-two-homes: both Clang CodeGen and LLVM IR insertion homes present
    - unit draft: quick-reference-diagrams: the five spine diagrams present
    - unit draft: ir-ladder-excerpts: AST, two LLVM IR stages, MIR, MC, and assembly excerpts present
    - unit draft: font-stays-8pt: body font remains 8pt
    - unit draft: table-inline-code-fits: table inline code does not use a vertical outset
    - unit draft: pass-manager-prose-untouched: `learning/llvm/docs/ir-pass-manager.md` prose unchanged
    - unit draft: spine-sections-present: original spine headings still present
    - e2e docs: report-pdf-and-html: PDF and HTML preview succeed after edits
  - evidence:
    - `rg` checks on `learning/llvm/docs/report.md` and `learning/llvm/docs/style-overrides.typ`
    - `git diff -- learning/llvm/docs/ir-pass-manager.md` empty
    - `cd learning/llvm/docs && ./scripts/build.sh report`


## RD2: First high-level draft readable end-to-end
- kind: end-user-interface
- revised-by: RU1.1–RU1.8
- revised-by: RU3.3, RU3.6
- Ship a high-level draft you can read as a working map and then extend. Keep the tool-first plus map skeleton (DC01, DC05). Grow surgically by about two pages for RU1 topics; do not rewrite the spine. Voice is personal working notes to you alone. Map theory to source at several levels; keep lower levels as black boxes with clear inputs and outputs. Add a few high-level diagrams on that spine, and a short excerpt walk beside the IR ladder: one tiny C function as a few lines of Clang AST, LLVM IR at emit, LLVM IR just before codegen, MIR, MC, and assembly. The two IR excerpts differ because optimization changed the IR. Later excerpts use RISCV. Do not place those figures in the pass-manager chapter.


## RD7: Skeleton extension topics (RU1)
- kind: end-user-interface
- revised-by: RU1.1–RU1.8
- revised-by: RU3.1, RU3.2
- Surgically add short sections that keep the skeleton: MLIR / Profiling / BOLT related to the map (I/O and when-to-use for MLIR; where instrumentation and post-link optimize sit); pass structure across Clang AST, LLVM IR, SelectionDAG, and MC (new vs legacy pass manager by use; dump-pass tips); clang-driven stage options; `llvm-mc` vs `clang -c` caveats; Full/Thin LTO with lld vs clang/opt/llc; processor/subtarget attribute listing via llc/clang; ELF exploration tools (`objdump`, `readelf`, `nm`, `strings`, `ldd`, …) with key options. Official docs and pin first; ELF tool references may use trusted web man-pages (DC04, DC05). Name BOLT's working IR: it disassembles a linked ELF into `MCInst` lists. Name both profiling insertion homes: Clang CodeGen from AST statements, and LLVM IR edges in the middle end.


## Cases
- RD2: re-check planned for M7)
- RD2: unit: quick-reference-diagrams (planned for M7)
- RD2: unit: ir-ladder-excerpts (planned for M7)
- RD2: unit: font-stays-8pt (planned for M7)
- RD2: unit: table-inline-code-fits (planned for M7)
- RD2: unit: pass-manager-prose-untouched (planned for M7)
- RD2: re-check planned for M7)
- RD7: unit: bolt-mc-from-elf (planned for M7)
- RD7: unit: profile-two-homes (planned for M7)
- RD7: re-check planned for M7)

### DD1: Document spine and voice
- cites: DC01, DC05
- Keep day-to-day tools, IR-centric mental model and phase map, IR overview, lowering + RISCV, CLI try-it, Revision. Personal working notes. Grow surgically for RU1; do not rewrite the spine. Defer deep TableGen, ADT, and Clang-internals encyclopedias.


### DD6: Diagrams and the excerpt walk (RU3)
- cites: DC07, DC01
- Five quick-reference diagrams on the seed spine, plus a short C-to-assembly excerpt walk beside the IR ladder. Later excerpts use RISCV. The two LLVM IR excerpts differ because optimization changed the IR. Seed chapters only. Leave the pass-manager chapter prose unchanged. Re-run report PDF and HTML e2e.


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


## DC07: Diagrams plus a complementary excerpt walk
- level: design-choice
- revised-by: RU3.3, RU3.6
- chosen: Keep five quick-reference diagrams on the seed spine, including the IR ladder. Add a short excerpt walk beside that ladder: one tiny C function, a few lines each of Clang AST, LLVM IR at emit, LLVM IR just before codegen, MIR, MC, and assembly. Later stages use RISCV. The two IR excerpts use an opt level that changes the IR. Layout may be connected blocks that fill the page. Do not put the figures or excerpts in the pass-manager chapter.
- why: User kept every diagram and asked for snippets that complement the ladder.
- alternatives:
  - Snippets instead of the IR ladder diagram: rejected; the snippets complement the diagram.
  - Ladder diagram without snippets: rejected; the user wants each form visible.
  - Drop the other four diagrams: rejected; the user said to keep all diagrams.

- REF2: llvm-project pin for this draft
  - source: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`
  - kept: context-only
  - learned: Submodule tip at create time; Revision stub names this commit.


## RU3: BOLT IR, profiling homes, diagrams, and font

status: closed
scope: milestones M6, joins M1–M5

state: Status stays Active. M1–M6 were already checked. Applied as review milestone M7. Chapter 9 prose in `learning/llvm/docs/ir-pass-manager.md` stays unchanged. Body font 8pt and the table inline-code rule are recorded. Diagrams and the excerpt walk are planned on the seed report.

- RU3.1 (user): Name the IR BOLT works on. Confirmed against the pin: BOLT takes a linked ELF, disassembles it to `MCInst` lists inside `BinaryFunction` (`bolt/include/bolt/Core/BinaryFunction.h`, `bolt/README.md`), and rebuilds a CFG. It does not use LLVM IR, and the input is a linked binary rather than a `clang -c` object. Add that in one or two sentences in the BOLT paragraph. — planned → M7
- RU3.2 (user): Say where profiling instrumentation is inserted, in one or two sentences. Confirmed against the pin: `-fprofile-instr-generate` maps counters to AST statements in Clang CodeGen (`CodeGenPGO`) and emits `llvm.instrprof.*` intrinsics, which `InstrProfiling` lowers. `-fprofile-generate` instruments LLVM IR edges in the middle end (`PGOInstrumentationGen`, `BackendUtil.cpp` comment on `hasProfileIRInstr`). — planned → M7
- RU3.3 (user): Add a few high-level diagrams in the seed chapters through Revision. Candidates, strike any: (1) C to clang to LLVM IR to opt to llc to object to lld to ELF, with the clang driver as a bracket; (2) IR ladder AST, LLVM IR, SelectionDAG/MIR, MC, plus BOLT returning to MC from the linked ELF; (3) Module, Function, BasicBlock, Instruction; (4) lowering fork, SelectionDAG or GlobalISel, then MIR, then MC, with RISCV on the backend; (5) profile loop, frontend or IR instrument, run, `llvm-profdata`, rebuild, and a side arrow from `perf` into BOLT. Do not draw these inside chapter 9. — planned → M7
- RU3.4 (user): Record body font 8pt in conventions (`learning/llvm/docs/report.md` already sets `fontsize: 8pt`). Fix inline code in table cells that overlaps the line above, and record that fix in conventions. The style is global, so the fix covers chapter 9 tables too. Likely site: the inline-code box `outset` in `learning/llvm/docs/style-overrides.typ`. — planned → M7
- RU3.5 (user): Do not edit chapter 9 prose in `learning/llvm/docs/ir-pass-manager.md`. Global formatting from this cycle still applies to it. — noted: M7 does not edit that file's prose
- RU3.6 (user): Keep every RU3.3 diagram, including the IR ladder. Add a short snippet walk that complements that ladder. One tiny C function, a few lines each: Clang AST, LLVM IR at emit, LLVM IR just before codegen, MIR, MC, and assembly. Use an opt level that changes the IR so the two LLVM IR excerpts differ, and use RISCV so the later excerpts match the lowering chapter. Layout may be connected blocks that fill the page. Seed chapters only, not chapter 9. — planned → M7

