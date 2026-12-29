# Reviews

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

## RU2: Linker passthrough and per-stage operations

status: closed
scope: milestones M5

state: Status Active; M1–M5 checked (RU1 applied; ~9-page draft). Small follow-ons: linker flag forwarding next to `-mllvm`/`-Xclang`, and a short per-stage ops sketch on each IR form. User: do not mention a non-existent `-Xlld` spelling. Applied as review milestone M6.

- RU2.1 (user): Near the `-mllvm` / `-Xclang` note, add a few words on forwarding args to the linker with `-Wl,` / `-Xlinker`; with `-fuse-ld=lld` those reach lld. Do not mention `-Xlld` — planned → M6
- RU2.2 (user): Add major operations performed at each stage on the given IR form, and what is out of scope — call out necessary or important passes that must transform the data for correctness and best results — planned → M6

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

## RU4: Chapters stay top-level

status: closed
scope: milestones M7, joins M1–M6

state: Status stays Active. M1–M7 stay checked. No product edit. `learning/llvm/docs/report.pdf` already numbers ELF exploration tools, Try from the CLI, and Revision as chapters 6, 7, and 8, siblings of chapter 5. Chapter 9 stays a top-level chapter. Its own sections stay subsections.

- RU4.1 (user): In the updated document, chapters 6, 7, and 8 show as subsections of chapter 5 in the PDF preview. Keep every chapter at the top level. Sections that belong inside a chapter stay subsections. — noted: `learning/llvm/docs/report.pdf` bookmarks already keep 6, 7, and 8 at the top level

## RU5: Clang target selection and precompile

status: closed
scope: milestones M1–M7

state: Status stays Active. M1–M7 stay checked. Applied as review milestone M8. The seed report gains Clang driver target selection and a basic `--precompile` example. The pass-manager chapter prose stays unchanged.

- RU5.1 (user): Specify target selection through the Clang driver, plus related useful options. `--target` sets the triple. `-march` selects the ISA and, on RISC-V, the subtarget (`rv64gc` and extension suffixes). `-mcpu` selects a named CPU from `--print-supported-cpus`. `-mabi` is part of a usable RISC-V line (`lp64d` with `rv64gc`). `-mattr` stays the `llc` spelling. — planned → M8
- RU5.2 (user): Show a basic use of `--precompile` for precompiled headers. The pin spells it `--precompile` (`Options.td`, "Only precompile the input"). — planned → M8
