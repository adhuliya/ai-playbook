# Explore: ThinLTO vs Full LTO IR pipelines

## PassBuilder builders / phases

- Phase enum `ThinOrFullLTOPhase` — `llvm/include/llvm/Pass.h`: `None`, `ThinLTOPreLink`, `ThinLTOPostLink`, `FullLTOPreLink`, `FullLTOPostLink`.
- Declared `llvm/include/llvm/Passes/PassBuilder.h`; built in `llvm/lib/Passes/PassBuilderPipelines.cpp`:
  - Thin pre-link: `buildThinLTOPreLinkDefaultPipeline` → simplify w/ `ThinLTOPreLink` (defer unroll/vectorize), then `addRequiredLTOPreLinkPasses` (`CanonicalizeAliasesPass`, `NameAnonGlobalPass`).
  - Thin post-link: `buildThinLTODefaultPipeline(Level, ImportSummary)` → WPD/LTT w/ import summary, then simplify+optimize at `ThinLTOPostLink`.
  - Full pre-link: `buildLTOPreLinkDefaultPipeline` → `buildPerModuleDefaultPipeline(..., FullLTOPreLink)` (FIXME: not customized).
  - Full post-link: `buildLTODefaultPipeline(Level, ExportSummary)` → cross-module IPO (OpenMPOpt, GlobalDCE InLTO, ICP InLTO, WPD/LTT, …) at `FullLTOPostLink`.
  - Fat: `buildFatLTODefaultPipeline` runs Thin or Full pre-link, embeds bitcode, then module opt / Thin post-link for sample PGO.
- Shared cores take Phase: `buildModuleSimplificationPipeline`, `buildModuleOptimizationPipeline`, `buildFunctionSimplificationPipeline`, `buildO0DefaultPipeline`. Full post-link does **not** call `buildModuleSimplificationPipeline` (assert).

## Extension points (where custom passes hook)

- Pre-link + non-LTO: `registerPipelineStartEPCallback` — **not** link-time backends (header comment).
- Phase-aware (pre+post): `registerPipelineEarlySimplificationEPCallback`, `registerOptimizerEarlyEPCallback`, `registerOptimizerLastEPCallback` (pass `ThinOrFullLTOPhase`).
- Full post-link only: `registerFullLinkTimeOptimizationEarly/LastEPCallback`.
- Thin post-link only: `registerThinLinkTimeOptimizationEarly/LastEPCallback`.
- Plugins: `PassBuilderCallback` / `PassPlugin::registerPassBuilderCallbacks` via `lto::Config`.

## clang / lld call path (sparse)

- clang pre-link: `CompilerInvocation.cpp` `-flto=thin|full` → `CodeGenOpts.PrepareForThinLTO` / `PrepareForLTO`; `BackendUtil.cpp` `EmitAssemblyHelper::runNewPassManager` → `buildThinLTOPreLinkDefaultPipeline` / `buildLTOPreLinkDefaultPipeline` / `buildFatLTODefaultPipeline`.
- clang distributed Thin post-link: `BackendUtil.cpp` `runThinLTOBackend` → `lto::thinBackend` (index via `-fthinlto-index=`).
- Shared LTO opt: `llvm/lib/LTO/LTOBackend.cpp` `lto::opt` → Thin? `buildThinLTODefaultPipeline` : `buildLTODefaultPipeline`; or `Conf.OptPipeline` parse. Callers: `lto::backend` (Full), `lto::thinBackend` (Thin). Legacy: `ThinLTOCodeGenerator.cpp` also calls Thin default pipeline.
- lld ELF: `lld/ELF/LTO.cpp` `createConfig` fills `lto::Config` → `lto::LTO` run → backends above. Same pattern `lld/MachO/LTO.cpp`, `lld/COFF/LTO.cpp`, `lld/wasm/LTO.cpp`.

## Where a custom pass belongs

- Needs whole-program / cross-TU IR (WPD-like, global DCE across modules): Full post-link EP, or Thin post-link if summary/import-safe.
- Must stay reversible / summary-friendly (no irreversible size bloat): Thin pre-link or phase-gated Early/Last EP checking `isLTOPreLink` / `ThinLTOPreLink` (see helpers in `PassBuilderPipelines.cpp`).
- Same work as normal `-O` per TU: non-LTO / Full pre-link (`PipelineStart` or per-module); skip Thin-only if Full pre-link already runs full module pipeline.
- Neither: codegen-only / MIR / machine passes; or pass that breaks bitcode/summary contract.
- Ensure it runs: register matching EP; for LTO link use pass plugin (`--load-pass-plugin` / lld `--lto-…` pass plugins) or `PassBuilderCallback`; confirm Phase with `-fdebug-pass-manager` / `--lto-debug-pass-manager`; optional force pipeline `--lto-newpm-passes=`.

## Debug / print levers (LTO-specific)

- `lto::Config.DebugPassManager` ← clang `-fdebug-pass-manager`; lld `--lto-debug-pass-manager` / `-plugin-opt=debug-pass-manager`.
- Custom mid-end: lld `--lto-newpm-passes=` → `Conf.OptPipeline`; `--lto-aa-pipeline=` → `AAPipeline`.
- `-mllvm -print-pipeline-passes` → `LTOBackend` prints `pipeline-passes: …` after build.
- Remarks: `lto-pass-remarks-output` / `-filter` (legacy codegen); Config `RemarksFilename`/`RemarksPasses` (lld `--opt-remarks-*`).
- Temps: `Conf.addSaveTemps` (lld `--save-temps`); clang `SaveTempsFilePrefix` in Thin backend.
