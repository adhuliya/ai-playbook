# Function vs module kinds; entry, exit, register, place

Personal map for IR pass kind and wiring. Official:
`llvm/docs/NewPassManager.md`, `llvm/docs/WritingAnLLVMNewPMPass.md`. Seed IR
overview stays the Module→Instruction pointer. Same pin as the seed.

## When function vs module (and related IR kinds)

Hierarchy: **Module → (CGSCC →) Function → Loop** (`NewPassManager.md`). Kind =
IR unit of `run`. Nest via adaptors (`createModuleToFunctionPassAdaptor`,
`createFunctionToLoopPassAdaptor`, `createModuleToPostOrderCGSCCPassAdaptor`).
A nested manager is a pass of its outer kind. Group same-level passes in one
manager; avoid one adaptor per sibling.

| Prefer | When | `PassRegistry.def` examples |
|--------|------|-----------------------------|
| **Function** | One function body; no cross-function rewrite; function-keyed analyses | `instcombine`/`InstCombinePass`; `sroa`/`SROAPass`; `helloworld`/`HelloWorldPass` |
| **Module** | Globals, aliases, whole-module DCE, dead args, module metadata | `globalopt`/`GlobalOptPass`; `deadargelim`/`DeadArgumentEliminationPass`; `globaldce`/`GlobalDCEPass` |
| **CGSCC** | Call-graph SCC work (inline, arg promotion) | `inline`/`InlinerPass`; `argpromotion`/`ArgumentPromotionPass` |
| **Loop** | One loop/nest; loop analyses | `loop-rotate`/`LoopRotatePass` |

Default: **function** unless the transform must see/rewrite module state or the
call graph. Do not walk every function from a module pass for per-function
work — use a function pass + adaptor. CGSCC when edges/SCC order matter; loop
when the algorithm is loop-scoped. Wrong nesting fails at parse
(`function(no-op-module)`-style errors).

## Entry / exit, registration, tool placement

### `run`, analyses, `PreservedAnalyses`

- Mixin: `OptionalPassInfoMixin` (skippable, e.g. `optnone`) or
  `RequiredPassInfoMixin` (must run — e.g. `AlwaysInlinerPass`)
  (`WritingAnLLVMNewPMPass.md`).
- Shape: `PreservedAnalyses run(IRUnit &, *AnalysisManager &)`; loop passes
  also take `LoopStandardAnalysisResults` / updater args.
- Analyses: `AM.getResult<FooAnalysis>(IR)` (or `getCachedResult` under proxy
  rules — `PassManager.h`). Example: `SROAPass::run` uses
  `DominatorTreeAnalysis` / `AssumptionAnalysis`.
- Exit: `PreservedAnalyses::all()` (no change); `::none()` (changed, no
  update); or selective `PA.preserve<DominatorTreeAnalysis>()` /
  `preserveSet<CFGAnalyses>()` (`NewPassManager.md`). Prefer
  `DomTreeUpdater` when cheaper than invalidate+recompute. Module pass that
  deletes a function: `FAM.clear` / invalidate — address keys can dangle.

### Registration

- **In-tree:** `MODULE_PASS` / `FUNCTION_PASS` / `LOOP_PASS` / `CGSCC_PASS`
  (or `*_WITH_PARAMS`) in `llvm/lib/Passes/PassRegistry.def`; include header
  from `PassBuilder.cpp`. HelloWorld:
  `FUNCTION_PASS("helloworld", HelloWorldPass())`.
- **Plugin:** `PassPlugin::registerPassBuilderCallbacks` →
  `registerPipelineParsingCallback` + `register*EPCallback`; optional
  `registerAnalysisRegistrationCallback`. Example: `llvm/examples/Bye/`.
- **Target/frontend:** `TargetMachine::registerPassBuilderCallbacks`; clang
  loads plugins in `EmitAssemblyHelper::RunOptimizationPipeline`
  (`BackendUtil.cpp`).

EP callbacks on `PassBuilder` (`PassBuilder.h`) — match manager to hook:

| Callback | Mgr | Slot |
|----------|-----|------|
| `registerPipelineStartEPCallback` | Module | Start of per-module/pre-link; **not** LTO/ThinLTO link-time |
| `registerPipelineEarlySimplificationEPCallback` | Module | After basic simplify; phase-aware |
| `registerOptimizerEarlyEPCallback` / `Last` | Module | Before / end of function-opt pipeline |
| `registerPeepholeEPCallback` / `registerScalarOptimizerLateEPCallback` | Function | After InstCombine-like / after main scalar |
| `registerVectorizerStartEPCallback` / `End` | Function | Around vectorizer |
| `registerLateLoopOptimizationsEPCallback` / `registerLoopOptimizerEndEPCallback` | Loop | Late loop / end of loop opts |
| `registerCGSCCOptimizerLateEPCallback` | CGSCC | End of CGSCC opts |
| `registerFull/ThinLinkTimeOptimization*EPCallback` | Module | Full/Thin **post-link** only |

### Tool placement vs not feasible

| Want | Path | Not feasible |
|------|------|--------------|
| **opt-only** | `PassRegistry.def` or plugin; `opt -passes=`; prototype EP via `-passes-ep-*` + `default<O#>` | clang mid-end `-passes=` (does not exist) |
| **clang-only** | `-fpass-plugin=` EP callbacks on clang’s `PassBuilder`; or in-tree hooks in `BackendUtil` | opt `-passes-ep-*` alone; `-mllvm` as full `-passes=` |
| **clang + opt** | Shared registry or shared plugin; different load flags | One CLI flag covering both |
| **llc pre-ISel** | Codegen front: `TargetPassConfig::addISelPasses` (`PreISelIntrinsicLowering`, `addIRPasses`, `addCodeGenPrepare`, `addISelPrepare`) / NewPM `CodeGenPassBuilder::addISelPasses`; hooks `addPreISel` | Mid-end `FUNCTION_PASS` via llc `-passes=` (that flag is codegen/MIR / `buildCodeGenPipeline`) |
| **mid-end + llc pre-ISel** | opt/clang mid-end, then llc; separate surfaces (PassBuilder EP vs `TargetPassConfig`) | One registry line auto-inserting into both `-O*` and llc pre-ISel |
| **Machine/post-ISel** | Seed Pass structure + codegen docs | Treating MIR/SelectionDAG as IR `FUNCTION_PASS` |

Reach for: kind table → `run` + honest `PreservedAnalyses` → register → EP
(mid-end) or `addIRPasses`/`addPreISel` (llc) → debug/print flags. CLI EP
lists and driver wiring: M2 alter / wiring packs.
