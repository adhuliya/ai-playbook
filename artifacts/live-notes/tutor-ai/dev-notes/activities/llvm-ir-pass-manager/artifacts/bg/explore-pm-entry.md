# Explore: IR Pass Manager entry (clang / opt / llc)

## Shared core

- `llvm/include/llvm/Passes/PassBuilder.h` — `PassBuilder`, `parsePassPipeline`, `build*DefaultPipeline`.
- `llvm/lib/Passes/PassBuilder.cpp` — parse / register.
- `llvm/lib/Passes/PassBuilderPipelines.cpp` — default pipeline bodies (`buildPerModuleDefaultPipeline` → O0 via `buildO0DefaultPipeline`; else simplify+optimize).
- `llvm/lib/Passes/PassRegistry.def` — textual aliases: `default<O0..O3>`, `thinlto-pre-link`, `thinlto`, `lto-pre-link`, `lto`, `fatlto-pre-link` (params `O0;O1;O2;O3` only; Os/Oz rejected — use O2 + `optsize`/`minsize`).

## opt

- Entry: `llvm/tools/opt/optdriver.cpp` → `runPassPipeline` in `llvm/tools/opt/NewPMDriver.cpp`.
- NPM when `-passes`/`-p` set or legacy `PassList` empty (`UseNPM`).
- Builds `PassBuilder`, registers analyses, `PB.parsePassPipeline(MPM, PassPipeline)`, `MPM.run`.
- `-O0..O3` rewrite to `default<O#>` (same file ~801–812). Help still mentions `-Os`/`-Oz` → `default<Os/Oz>`; PassBuilder now fatals those params.
- `-print-passes` → `printPasses` → `PassBuilder::printPassNames`.

## clang (-O* / EmitAssembly / CodeGenAction)

- Action: `ExecuteCompilerInvocation` → `EmitAssemblyAction` / other `CodeGenAction` (`clang/lib/FrontendTool/ExecuteCompilerInvocation.cpp`).
- AST→IR then backend: `CodeGenAction` / `BackendConsumer::HandleTranslationUnit` → `emitBackendOutput` (`CodeGenAction.cpp`) → `EmitAssemblyHelper::emitAssembly` (`BackendUtil.cpp`).
- IR opts: `EmitAssemblyHelper::RunOptimizationPipeline` — construct `PassBuilder`, then:
  - FatLTO → `buildFatLTODefaultPipeline`
  - `PrepareForThinLTO` → `buildThinLTOPreLinkDefaultPipeline`
  - `PrepareForLTO` → `buildLTOPreLinkDefaultPipeline`
  - else → `buildPerModuleDefaultPipeline(Level)`
- Level: `mapToLevel(CodeGenOpts)` → O0–O3. `-Os`/`-Oz` → opt level 2 + `OptimizeForSize` / `MinSize` attrs (`CompilerInvocation::getOptimizationLevel*`, `CGCall.cpp`).
- ThinLTO post-link (index file): `runThinLTOBackend` → LTO backend (not local `buildPerModule*`).
- Codegen after IR: `RunCodegenPipeline` → `llvm::runCodeGenPipeline` (`llvm/lib/Passes/RunCodeGen.cpp`) — NewPM if `force-new-pm-codegen` or `TM.shouldDefaultToNewPM()`, else legacy.

## llc

- Driver: `llvm/tools/llc/lib/llcdriver.cpp`.
- NewPM if `-passes` non-empty, or `-enable-new-pm`, or target `shouldDefaultToNewPM()` (unless explicitly disabled / `-run-pass`).
- NewPM path: `compileModuleWithNewPM` (`llc/lib/NewPMDriver.cpp`) — `PassBuilder`; custom `-passes` only for `.mir` (post-ISel); else `Target->buildCodeGenPipeline(...)`.
- Default path: `legacy::PassManager` + target codegen (IR-facing opt not llc’s job).

## CLI: dump / select IR pipelines

| Flag | Where |
|------|--------|
| `-passes=` / `-p` | opt (IR pipeline); llc (MIR/codegen NewPM only) |
| `-print-passes` | opt — list pass names, exit |
| `-print-pipeline-passes`[=text\|tree] | `PassesOptions.td` / `PassBuilder::getPrintPipelinePasses` — opt, clang (`-mllvm`), llc |
| `-debug-pass-manager` | opt / llc NewPM; clang also `-fdebug-pass-manager` → `CodeGenOpts.DebugPassManager` |
| clang `-mllvm <llvm-cl>` | forwards LLVM cl opts (e.g. `-mllvm -print-pipeline-passes`) |
| opt `-O0..O3` | sugar for `default<O#>` |

## New PM vs legacy (one line)

IR optimization (opt default, clang `RunOptimizationPipeline`) is NewPM/`PassBuilder`; machine codegen still often legacy (`runCodeGenPipeline` / llc default) unless NewPM codegen opted in or target defaults to it.
