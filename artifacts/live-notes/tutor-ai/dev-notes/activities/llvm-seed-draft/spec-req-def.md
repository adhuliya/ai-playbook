# Requirement Definition

## Problem: Charter names the report; the report does not exist yet

The project charter in `.dev-notes/definition.md` defines a personal LLVM working reference in `learning/llvm/docs/` (about 7 pages to start, `dev-doc` report + html only). Without that first draft, later activities have nowhere to grow content, and you lack a high-level map beside the `llvm-project` source. This activity scaffolds `learning/llvm/docs/` and stitches the first high-level draft.

## RD1: Scaffold docs with dev-doc report and html
- kind: software-interface
- Create `learning/llvm/docs/` with the `dev-doc` skill using formats `report` and `html` only. Build and preview scripts must work for that directory. Do not add deck, poster, cheatsheet, docx, or latex starters.

## RD2: First high-level draft readable end-to-end
- kind: end-user-interface
- revised-by: RU1.1–RU1.8
- revised-by: RU3.3, RU3.6
- Ship a high-level draft you can read as a working map and then extend. Keep the tool-first plus map skeleton (DC01, DC05). Grow surgically by about two pages for RU1 topics; do not rewrite the spine. Voice is personal working notes to you alone. Map theory to source at several levels; keep lower levels as black boxes with clear inputs and outputs. Add a few high-level diagrams on that spine, and a short excerpt walk beside the IR ladder: one tiny C function as a few lines of Clang AST, LLVM IR at emit, LLVM IR just before codegen, MIR, MC, and assembly. The two IR excerpts differ because optimization changed the IR. Later excerpts use RISCV. Do not place those figures in the pass-manager chapter.

## RD3: Tools tour, core mental model, and phase map
- kind: end-user-interface
- revised-by: RU1.3, RU1.4, RU1.6
- revised-by: RU5.1, RU5.2
- Open with a day-to-day tools tour (`clang`, `opt`, `llc`, `lld`, and close companions including `llvm-mc` where relevant). Then state one IR-centric core mental model and an end-to-end phase map. Clarify that phase entry/exit stay the same when the clang driver runs end-to-end (driver orchestrates the same stages). For each stage shown via separate tools, also show clang driver options that invoke the same work. Separate necessary core from optional parts. Name entry and exit of each phase in source where the draft covers that phase (DC01). On the Clang driver, spell target selection: `--target` for the triple, `-march` for the ISA and RISC-V subtarget, `-mcpu` for a named CPU, `-mabi` on a RISC-V line, and `--print-supported-cpus` to list CPUs. Keep `-mattr` as the `llc` spelling. Show a basic `--precompile` use that writes a precompiled header.

## RD4: IR, lowering, and RISCV emphasis
- kind: end-user-interface
- Emphasize LLVM IR, lowering to machine instructions, and the RISCV backend at a high level. Language focus is C11 with some C++. Small subsystems (command line, common data structures, coding conventions, TableGen) may appear only as short pointers needed for the high-level map.

## RD5: Pin, citations, and Revision stub
- kind: internal-behavior
- The draft describes pinned `llvm-project` commit `7a3b1d5c172a53b8d4167407290f1634b520c060` (DC02). Citations use repo path + symbol and quote source lines; no line numbers. Use sparse anchors: a few citations per major section; short quotes only when they lock a claim (DC03). Include a Revision chapter stub ready for later catch-up entries. This activity does not run a catch-up sync.

## RD6: Research then stitch
- kind: internal-behavior
- Collect the high-level picture with sub-agents from the pinned tree and official LLVM docs (DC04). Stitch one coherent first draft in `learning/llvm/docs/`. Do not leave research-only notes as the shipped product. Do not treat random blogs as authority.

## RD7: Skeleton extension topics (RU1)
- kind: end-user-interface
- revised-by: RU1.1–RU1.8
- revised-by: RU3.1, RU3.2
- Surgically add short sections that keep the skeleton: MLIR / Profiling / BOLT related to the map (I/O and when-to-use for MLIR; where instrumentation and post-link optimize sit); pass structure across Clang AST, LLVM IR, SelectionDAG, and MC (new vs legacy pass manager by use; dump-pass tips); clang-driven stage options; `llvm-mc` vs `clang -c` caveats; Full/Thin LTO with lld vs clang/opt/llc; processor/subtarget attribute listing via llc/clang; ELF exploration tools (`objdump`, `readelf`, `nm`, `strings`, `ldd`, …) with key options. Official docs and pin first; ELF tool references may use trusted web man-pages (DC04, DC05). Name BOLT's working IR: it disassembles a linked ELF into `MCInst` lists. Name both profiling insertion homes: Clang CodeGen from AST statements, and LLVM IR edges in the middle end.

## RD8: Linker passthrough and per-stage operations (RU2)
- kind: end-user-interface
- revised-by: RU2.1, RU2.2
- Near the driver knob note, document forwarding linker args with `-Wl,` / `-Xlinker` (and that `-fuse-ld=lld` sends them to lld). Do not invent or discuss a `-Xlld` spelling. For each pipeline stage, sketch major operations on that stage's IR form, what stays out of scope, and a few necessary or important transforming passes for correctness / good results (DC05, DC06).
