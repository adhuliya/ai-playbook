## How the New IR pass manager is wired (clang, opt, llc through pre-ISel)

Shared spine for IR pipelines: `llvm::PassBuilder` (`llvm/include/llvm/Passes/PassBuilder.h`). Parse/register lives in `llvm/lib/Passes/PassBuilder.cpp`; default pipeline bodies in `PassBuilderPipelines.cpp` (`buildPerModuleDefaultPipeline`, `buildO0DefaultPipeline`, Thin/Full LTO builders). Textual aliases such as `default<O0..O3>`, `thinlto-pre-link`, `lto` sit in `llvm/lib/Passes/PassRegistry.def`. Official map: `llvm/docs/NewPassManager.md`.

### opt

Driver: `llvm/tools/opt/optdriver.cpp`. New PM when `-passes`/`-p` is set or the legacy `PassList` is empty (`UseNPM`). That path calls `runPassPipeline` (`llvm/tools/opt/NewPMDriver.cpp`): build `PassBuilder`, register analyses, `PB.parsePassPipeline(MPM, PassPipeline)`, then `MPM.run`. `-O0..O3` rewrites to `default<O#>`. `-print-passes` → `PassBuilder::printPassNames`.

### clang (`-O*` / EmitAssembly)

`ExecuteCompilerInvocation` picks an emit/`CodeGenAction` (`clang/lib/FrontendTool/ExecuteCompilerInvocation.cpp`). After AST→IR, `BackendConsumer::HandleTranslationUnit` → `emitBackendOutput` → `EmitAssemblyHelper::emitAssembly` (`clang/lib/CodeGen/BackendUtil.cpp`). IR opts run in `EmitAssemblyHelper::RunOptimizationPipeline`: construct `PassBuilder`, then pick a builder —

- FatLTO → `buildFatLTODefaultPipeline`
- `PrepareForThinLTO` → `buildThinLTOPreLinkDefaultPipeline`
- `PrepareForLTO` → `buildLTOPreLinkDefaultPipeline`
- else → `buildPerModuleDefaultPipeline(Level)`

Level comes from `mapToLevel(CodeGenOpts)` (O0–O3). `-Os`/`-Oz` stay at opt level 2 with size attrs, not a separate `default<Os>` string. ThinLTO post-link with an index goes through `runThinLTOBackend` (LTO backend), not the local per-module builder. After IR opts, `RunCodegenPipeline` → `llvm::runCodeGenPipeline` (`llvm/lib/Passes/RunCodeGen.cpp`): NewPM codegen if `force-new-pm-codegen` or `TM.shouldDefaultToNewPM()`, else legacy.

### llc through pre-ISel

Driver: `llvm/tools/llc/lib/llcdriver.cpp`. NewPM when `-passes` is non-empty, `-enable-new-pm`, or the target `shouldDefaultToNewPM()` (unless explicitly disabled / `-run-pass`). NewPM path: `compileModuleWithNewPM` (`llc/lib/NewPMDriver.cpp`) — custom `-passes` is MIR/post-ISel only; otherwise `Target->buildCodeGenPipeline(...)`. Default path: `legacy::PassManager` plus `TargetMachine::addPassesToEmitFile`.

IR-facing / pre-ISel work is not mid-end `opt`; it is the codegen front of the pipeline. Legacy: `TargetPassConfig::addISelPasses` (`llvm/lib/CodeGen/TargetPassConfig.cpp`) — `PreISelIntrinsicLowering`, `addIRPasses`, `addCodeGenPrepare`, `addISelPrepare`, then ISel. NewPM codegen mirror: `CodeGenPassBuilder::addISelPasses` (`llvm/lib/Passes/CodeGenPassBuilder.cpp`) — same stage names (`PreISelIntrinsicLoweringPass`, `addIRPasses`, …). Hooks for last-minute LLVM→LLVM before ISel: `TargetPassConfig::addPreISel` / `CodeGenPassBuilder::addPreISel`.

### Beyond pre-ISel

Past that line you are in SelectionDAG / MIR / MC — seed **Pass structure (clang, opt, llc)** plus `llvm/docs/CodeGenerator.md` and `WritingAnLLVMPass.md`. This chapter stays on the IR NewPM wiring above; machine PM is a pointer only.
