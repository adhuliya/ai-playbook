# ThinLTO vs Full LTO: placement and assurance

When a pass must run under LTO, I need three answers: which phase (Thin/Full,
pre/post), which EP to hook, and how to prove it actually ran. Same pin as the
seed. Builders live in `PassBuilderPipelines.cpp`; link-time mid-end is
`LTOBackend.cpp` `lto::opt`. Chapter wiring already names the builders; this
section is the placement map.

Phase enum `ThinOrFullLTOPhase` (`llvm/include/llvm/Pass.h`): `None`,
`ThinLTOPreLink`, `ThinLTOPostLink`, `FullLTOPreLink`, `FullLTOPostLink`.
Shared cores take Phase (`buildModuleSimplificationPipeline`,
`buildModuleOptimizationPipeline`, …). Helper `isLTOPreLink` gates
irreversible / summary-unfriendly work.

## Pre-link vs post-link pipelines

| Mode | Builder (`PassBuilder.h`) | Role |
|------|---------------------------|------|
| Thin pre-link | `buildThinLTOPreLinkDefaultPipeline` | Simplify at `ThinLTOPreLink` (defer unroll/vectorize); `addRequiredLTOPreLinkPasses` (`CanonicalizeAliasesPass`, `NameAnonGlobalPass`) |
| Thin post-link | `buildThinLTODefaultPipeline(Level, ImportSummary)` | WPD/LTT with import summary; opt at `ThinLTOPostLink` |
| Full pre-link | `buildLTOPreLinkDefaultPipeline` | `buildPerModuleDefaultPipeline(..., FullLTOPreLink)` (pin FIXME: not Thin-customized) |
| Full post-link | `buildLTODefaultPipeline(Level, ExportSummary)` | Cross-module IPO at `FullLTOPostLink`; does **not** call `buildModuleSimplificationPipeline` |
| Fat LTO | `buildFatLTODefaultPipeline` | Thin or Full pre-link, embed bitcode, then module opt / Thin post-link for sample PGO |

opt aliases `thinlto-pre-link` / `thinlto` / `lto-pre-link` / `lto` in
`PassRegistry.def` replay one phase without the linker.

## clang / lld hooks

- clang pre-link: `-flto=thin|full` → `PrepareForThinLTO` / `PrepareForLTO`
  (`CompilerInvocation.cpp`). `RunOptimizationPipeline` (`BackendUtil.cpp`)
  picks Thin/Full/Fat pre-link builders above.
- clang distributed Thin post-link: `runThinLTOBackend` → `lto::thinBackend`
  (`-fthinlto-index=`).
- Shared LTO mid-end: `lto::opt` → Thin? `buildThinLTODefaultPipeline` :
  `buildLTODefaultPipeline`; or parse `Conf.OptPipeline`. Callers:
  `lto::backend` (Full), `lto::thinBackend` (Thin).
- lld: `lld/ELF/LTO.cpp` `createConfig` → `lto::Config` → backends. Same
  pattern in MachO/COFF/wasm `LTO.cpp`.

## Extension points

API: `PassBuilder.h`. Wrong EP is a silent no-op at link time.

| Callback | When it fires |
|----------|----------------|
| `registerPipelineStartEPCallback` | Pre-link + non-LTO start; **not** link-time backends |
| `registerPipelineEarlySimplificationEPCallback` | Phase-aware (pre+post); after basic simplify |
| `registerOptimizerEarlyEPCallback` / `Last` | Phase-aware; before / end of function-opt pipeline |
| `registerFullLinkTimeOptimizationEarly/LastEPCallback` | Full **post-link** only |
| `registerThinLinkTimeOptimizationEarly/LastEPCallback` | Thin **post-link** only |

Plugins: `PassPlugin::registerPassBuilderCallbacks` via `lto::Config`.

## Decide placement

| Need | Place |
|------|-------|
| Whole-program / cross-TU IR | Full post-link EP; Thin post-link if summary/import-safe |
| Reversible / summary-friendly | Thin pre-link, or phase-gated Early/Last checking `isLTOPreLink` / `ThinLTOPreLink` |
| Same as normal `-O` per TU | Non-LTO / Full pre-link (`PipelineStart` or per-module) |
| Neither | Codegen/MIR; or anything that breaks bitcode/summary |

Rule: **post-link work uses Full/Thin LTO EPs, not PipelineStart.** Non-LTO EP
map stays in alter / kinds packs.

## Verify it ran

| Lever | How |
|-------|-----|
| Trace under LTO | `lto::Config.DebugPassManager` ← clang `-fdebug-pass-manager`; lld `--lto-debug-pass-manager` (ELF also `-plugin-opt=debug-pass-manager`) |
| Force mid-end | lld `--lto-newpm-passes=` → `Conf.OptPipeline`; `--lto-aa-pipeline=` |
| Print pipeline | `-mllvm -print-pipeline-passes` → `LTOBackend` `pipeline-passes: …` |
| Temps | lld `--save-temps` (`Conf.addSaveTemps`); clang Thin `SaveTempsFilePrefix` |

```text
clang -O2 -flto=thin -fdebug-pass-manager -c a.c -o a.o
clang -fuse-ld=lld -flto=thin -Wl,--lto-debug-pass-manager a.o b.o -o t
opt -passes='thinlto-pre-link<O2>' -debug-pass-manager -S t.ll -o /dev/null
opt -passes='lto<O2>' -print-pipeline-passes t.ll
```

Confirm the EP-registered name appears under the expected Phase. Pre-link-only
in the trace means `PipelineStart` / Early without a post-link registration.
