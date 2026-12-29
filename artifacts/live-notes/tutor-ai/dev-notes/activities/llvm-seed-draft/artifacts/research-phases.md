# Phases / mental-model research pack

Pin: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`.
Authority: pinned tree + official LLVM/Clang/LLD docs only.
Stitch target: ~1–2 pages IR-centric map + end-to-end phase crossings (spine after tools).

## Core mental model (IR-centric)

Everything else hangs off LLVM IR. LangRef Abstract: SSA-based representation; "the common code representation used throughout all phases of the LLVM compilation strategy" (`llvm/docs/LangRef.md`, Abstract).

Three equivalent forms (`LangRef.md`, Introduction):

- In-memory compiler IR (`llvm::Module` top container — `llvm/include/llvm/IR/Module.h`, class `Module`).
- On-disk bitcode (`.bc`) — bitstream encoding of IR (`llvm/docs/BitCodeFormat.md`, Abstract/Overview).
- Human-readable assembly (`.ll`).

Front ends lower language ASTs into `Module`; mid-end transforms `Module`→`Module`; backends lower `Module` into machine code / object. Optimizer and codegen assume well-formed IR; `verifyModule` / verifier pass catch broken modules (`llvm/include/llvm/IR/Verifier.h`, `verifyModule`).

When I change LLVM, I ask: am I before IR (frontend), on IR (opt/analysis), or after IR (codegen/MC/link)? That is the navigation spine.

## End-to-end phase map

Driver-level pipeline for C-family (clang fuses stages; flags stop early) — `clang/docs/Toolchain.md`, Tools:

| Phase | In | Out | Stop flag / tool |
|-------|----|-----|------------------|
| Preprocessor | source | preprocessed text | `clang -E` |
| Parsing / Sema | source / preprocessed | AST (PCH/PCM optional) | `-precompile` / header default |
| IR generation | AST | LLVM IR `.ll` / `.bc` | `-emit-llvm` (+`-S` for text) |
| Mid-end opt | IR | IR | fused in clang; or `opt` |
| Compiler backend | IR | target asm `.s` | `clang -S` / `llc` |
| Assembler | asm | object `.o` | `clang -c` |
| Linker | objects (± bitcode for LTO) | exe / shared | driver link / `lld` |
| Run (optional) | bitcode | executed host | `lli` (JIT/interpreter) |

CLI split I use when stages must be isolated: `clang` → IR; `opt` → IR; `llc` → asm/obj; `lld` → image; `lli` → run bitcode without a native link (`llvm/docs/CommandGuide/{opt,llc,lli}.md`).

```
source ──► [frontend] ──► LLVM IR ──► [opt] ──► LLVM IR ──► [codegen] ──► .s/.o ──► [link] ──► image
                              │                     │
                              └──── bitcode I/O ────┘
                                                    └──► [lli] run
```

## Necessary core vs optional

**Core (always on the path to a native binary):**

1. Frontend → well-formed LLVM IR module (data layout + target triple matter for later quality — `llvm/docs/Frontend/PerformanceTips.md`, The Basics).
2. Codegen → machine code / object (`TargetMachine` + codegen pipeline).
3. Link → image (clang does not provide the linker; LLD is one choice — `Toolchain.md`, Linker).

**Optional / skippable depending on goal:**

- Mid-end pass pipelines (`-O0` still runs a minimal set via `PassBuilder::buildO0DefaultPipeline`; higher `-O*` use `buildPerModuleDefaultPipeline` — `llvm/include/llvm/Passes/PassBuilder.h`).
- Separate `opt` invocation (clang already runs opt when not stopping at `-emit-llvm`).
- Textual `.ll` round-trips (`llvm-as` / `llvm-dis`); bitcode is the fast on-disk form.
- LTO / ThinLTO at link (`llvm/docs/LinkTimeOptimization.md`; `PassBuilder::buildLTODefaultPipeline`).
- Machine-level SSA opts, late machine opts inside codegen (CodeGenerator marks some stages optional — see below).
- JIT / interpreter path (`lli`) instead of static link+run.
- External assembler (`-fno-integrated-as`) vs integrated MC assembler (`Toolchain.md`, Assembler).

## Phase entry / exit anchors

Sparse path+symbol anchors for stitch cites. No line numbers.

### Front end → IR

- **Docs:** `clang/docs/Toolchain.md` (IR generation); `llvm/docs/Frontend/PerformanceTips.md` (what good IR looks like).
- **Entry:** clang driver / `-cc1` frontend action selection — `clang/lib/FrontendTool/ExecuteCompilerInvocation.cpp` (maps `EmitLLVMOnly` → `EmitLLVMOnlyAction`, etc.).
- **Exit (IR in hand):** `clang::EmitLLVMOnlyAction` / `EmitLLVMAction` / `EmitBCAction` — `clang/include/clang/CodeGen/CodeGenAction.h` (`CodeGenAction::takeModule`).
- **IR container:** `llvm::Module` — `llvm/include/llvm/IR/Module.h`.

### IR → mid-end / opt

- **Docs:** `llvm/docs/CommandGuide/opt.md` (DESCRIPTION); `llvm/docs/NewPassManager.md` (default pipeline sketch); `llvm/docs/Passes.md` (analysis vs transform catalog; stale — prefer `opt -print-passes`).
- **Entry:** bitcode/assembly → `opt` — `llvm/tools/opt/opt.cpp` (`main`); pipeline build — `llvm/tools/opt/NewPMDriver.cpp` + `llvm::PassBuilder`.
- **Core API:** `PassBuilder::buildPerModuleDefaultPipeline` / `buildO0DefaultPipeline` — `llvm/include/llvm/Passes/PassBuilder.h`; run with `ModulePassManager::run`.
- **Exit:** still a `Module` (same IR forms). Verifier often after/before dump (`Verifier.h`).

### IR → codegen

- **Docs:** `llvm/docs/CodeGenerator.md` (Introduction; high-level design stages); `llvm/docs/CommandGuide/llc.md`.
- **Entry:** IR → `llc` — `llvm/tools/llc/llc.cpp` (`main`); driver — `llvm/tools/llc/lib/llcdriver.cpp` (`TargetMachine` creation / compile path).
- **Core API:** `llvm::TargetMachine` — `llvm/include/llvm/Target/TargetMachine.h` (`addPassesToEmitFile`); required interfaces also `DataLayout` (CodeGenerator, Required components).
- **Stages inside codegen** (`CodeGenerator.md`, high-level design): Instruction Selection → Scheduling/Formation → (optional) SSA machine opts → Register Allocation → Prolog/Epilog → (optional) late machine opts → Code Emission.
- **Exit:** target asm or object (MC layer — `include/llvm/MC/`, `include/llvm/CodeGen/`). ISel surface: `llvm/include/llvm/CodeGen/SelectionDAGISel.h`.

### Object → link / run

- **Link docs:** `lld/docs/NewLLD.md` (`lld::lldMain`); LTO design — `llvm/docs/LinkTimeOptimization.md` (linker treats bitcode like objects via libLTO).
- **Link entry:** `lld/tools/lld/lld.cpp` → `lldMain`.
- **Exit:** executable / shared library.
- **Run without native link:** `lli` — `llvm/docs/CommandGuide/lli.md` (JIT or interpreter on host arch only).

## Stitch notes (spine section)

1. Open with one sentence: LLVM is IR-centric; tools and phases are ways to enter/exit that representation (`LangRef` Abstract quote).
2. One diagram or table: frontend → IR → opt → codegen → link/run (`Toolchain.md` pipeline + CLI tools).
3. Call out core vs optional in a short bullet list so the ~7-page seed stays a map, not an atlas.
4. Cite ~2–3 anchors per major subsection (CONV2/DC03); prefer path+symbol over dumps.
5. Defer deep TableGen / ADT / Clang-internals (DC01); point lowering/RISCV pack for backend detail.
