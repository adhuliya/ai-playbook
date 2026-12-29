# Altering IR pass pipelines (source and CLI)

I change mid-end pipelines in two places: in source against `PassBuilder`,
and on the command line via pipeline text / opt-level sugar / plugins.
Same pin as the seed. Official depth lives in `llvm/docs/NewPassManager.md`
and `llvm/docs/WritingAnLLVMNewPMPass.md`; this note is the map to try
things and find the right entry.

Default pipeline *bodies* live in
`llvm/lib/Passes/PassBuilderPipelines.cpp`
(`buildPerModuleDefaultPipeline`, `buildO0DefaultPipeline`, Thin/Full LTO
builders). Declarations and extension-point APIs:
`llvm/include/llvm/Passes/PassBuilder.h`. Textual pass aliases:
`llvm/lib/Passes/PassRegistry.def` (included from
`llvm/lib/Passes/PassBuilder.cpp`).

## Source: register a pass name

In-tree: add a `MODULE_PASS` / `FUNCTION_PASS` / `LOOP_PASS` / `CGSCC_PASS`
(or `*_WITH_PARAMS`) line in `PassRegistry.def`, include the pass header from
`PassBuilder.cpp`, rebuild. That name then works in `-passes=` and in
pipeline-parsing callbacks. Teaching walkthrough:
`WritingAnLLVMNewPMPass.md` (HelloWorld → `FUNCTION_PASS("helloworld", …)`).

Out-of-tree / plugin: implement
`PassPlugin::registerPassBuilderCallbacks(PassBuilder &)` (entry
`llvmGetPassPluginInfo` / `get*PluginInfo`). Inside the callback, typically:

- `PB.registerPipelineParsingCallback(...)` — map a textual name to
  `MPM.addPass(...)` (or function/loop/CGSCC manager).
- One or more `PB.register*EPCallback(...)` — inject into default
  pipelines (see below).
- Optionally `PB.registerAnalysisRegistrationCallback(...)` if the pass
  needs a custom analysis.

Load at runtime: `opt -load-pass-plugin=path.so`, or clang
`-fpass-plugin=path.so` (clang wires plugins in
`clang/lib/CodeGen/BackendUtil.cpp` via
`Plugin->registerPassBuilderCallbacks(PB)`). In-tree plugin example:
`llvm/examples/Bye/`.

Targets inject the same way:
`TargetMachine::registerPassBuilderCallbacks(PassBuilder &)` (e.g.
`AMDGPUTargetMachine::registerPassBuilderCallbacks`). Frontends do it
directly on their `PassBuilder` — clang’s sanitizer / instrumentation
hooks in `BackendUtil.cpp` are the working example of
`registerPipelineStartEPCallback` and friends.

## Source: extension points (EP hooks)

Prefer EP callbacks over forking `PassBuilderPipelines.cpp` when I only
need to *insert* into the default `-O*` / LTO shape. API surface on
`PassBuilder` (`PassBuilder.h`):

| Callback | Manager | Rough place |
|----------|---------|-------------|
| `registerPipelineStartEPCallback` | Module | Very start of per-module / pre-link; **not** LTO/ThinLTO *link-time* backends |
| `registerPipelineEarlySimplificationEPCallback` | Module | After basic simplify; phase-aware (`ThinOrFullLTOPhase`) |
| `registerOptimizerEarlyEPCallback` | Module | Before function opt pipeline; phase-aware |
| `registerOptimizerLastEPCallback` | Module | End of function opt pipeline; phase-aware |
| `registerPeepholeEPCallback` | Function | After each InstCombine-like site |
| `registerLateLoopOptimizationsEPCallback` | Loop | Late loop canonicalization (before loop deletion) |
| `registerLoopOptimizerEndEPCallback` | Loop | End of loop optimizer |
| `registerScalarOptimizerLateEPCallback` | Function | After main scalar opts, before last cleanup |
| `registerCGSCCOptimizerLateEPCallback` | CGSCC | End of CGSCC opts, before function simplify under CG |
| `registerVectorizerStartEPCallback` / `End` | Function | Around vectorizer / target-specific opts |
| `registerFullLinkTimeOptimizationEarly/LastEPCallback` | Module | Full LTO post-link only |
| `registerThinLinkTimeOptimizationEarly/LastEPCallback` | Module | ThinLTO post-link only |

Custom pipelines that still want plugin/target hooks should call the
matching `PassBuilder::invoke*EPCallbacks` helpers (same header) after
building their managers.

Parsing custom top-level text without a module wrapper:
`registerParseTopLevelPipelineCallback`. Alias-analysis name parsing:
`registerParseAACallback`.

## CLI: opt pipeline text

Primary lever: `opt -passes='...'` (`-p` alias). Entry:
`llvm/tools/opt/optdriver.cpp` → `runPassPipeline` in
`llvm/tools/opt/NewPMDriver.cpp` → `PassBuilder::parsePassPipeline` →
`ModulePassManager::run`.

Nesting is module → (optional cgscc) → function → loop. Wrong nesting
errors look like `unknown function pass 'no-op-module'`. Shortcuts: a
leading non-module pass implies a function (or appropriate) wrapper;
adaptors fill some gaps (`NewPassManager.md`, Invoking opt).

Useful forms:

- Explicit list: `-passes='sroa,instcombine'`
- Nesting: `-passes='function(sroa),globalopt'`
- Default recipes: `-passes='default<O2>'` (aliases also
  `thinlto-pre-link`, `thinlto`, `lto-pre-link`, `lto`, … in
  `PassRegistry.def`). Params are `O0`–`O3` only; `Os`/`Oz` as
  `default<>` params are rejected — use O2 plus size attrs.
- Force an analysis first: `function(require<domtree>),…`
- List names: `opt --print-passes` → `PassBuilder::printPassNames`

`-O0`…`-O3` on opt rewrite to `default<O#>` in `optdriver.cpp`. Cannot
combine bare `-O#` with a separate `-passes=` unless I fold them, e.g.
`-passes='default<O2>,my-pass'`. Help may still mention `-Os`/`-Oz`;
prefer size attrs + O2 if `default<Os>` fatals on this pin.

## CLI: inject into default pipelines without editing source

`NewPMDriver.cpp` exposes hidden `-passes-ep-*` flags that register the
same EP callbacks with a parsed pipeline string — useful to prototype
placement before writing a plugin:

- `-passes-ep-pipeline-start=`
- `-passes-ep-pipeline-early-simplification=`
- `-passes-ep-optimizer-early=` / `-passes-ep-optimizer-last=`
- `-passes-ep-peephole=`, `-passes-ep-late-loop-optimizations=`,
  `-passes-ep-loop-optimizer-end=`, `-passes-ep-scalar-optimizer-late=`,
  `-passes-ep-cgscc-optimizer-late=`
- `-passes-ep-vectorizer-start=` / `-passes-ep-vectorizer-end=`
- `-passes-ep-full-link-time-optimization-early=` / `-last=`
- `-passes-ep-thin-link-time-optimization-early=` / `-last=`

Combine with `-passes='default<O2>'` (or `-O2`) so the default body runs
and the EP text is spliced in.

Plugins: `-load-pass-plugin=…` (NewPM only). Plugin args:
`-plugin-arg=Name,arg`.

## CLI: clang and `-mllvm`

clang does **not** take `-passes=` for the mid-end the way opt does. It
picks a builder from opt level / LTO mode inside
`EmitAssemblyHelper::RunOptimizationPipeline` (`BackendUtil.cpp`):

- ordinary `-O*`: `buildPerModuleDefaultPipeline(Level)`
- `-flto=thin` pre-link: `buildThinLTOPreLinkDefaultPipeline`
- `-flto` / full pre-link: `buildLTOPreLinkDefaultPipeline`
- FatLTO: `buildFatLTODefaultPipeline`

Level comes from `mapToLevel(CodeGenOpts)` (O0–O3). `-Os`/`-Oz` map to
opt level 2 plus `OptimizeForSize` / `MinSize` function attrs — same
idea as the PassBuilder size story.

To alter clang’s IR pipeline:

- **Opt level / LTO flags** — choose which default builder runs.
- **`-fpass-plugin=path.so`** — same `registerPassBuilderCallbacks` path
  as opt plugins.
- **`-mllvm <llvm-cl>`** — forward LLVM `cl::opt`s into the backend
  (e.g. `-mllvm -print-pipeline-passes`, pass-specific knobs). Not a
  general substitute for `-passes=`; use it for LLVM-side options that
  clang does not wrap.
- **`-fdebug-pass-manager`** — clang’s own debug flag
  (`CodeGenOpts.DebugPassManager`); related dump via
  `-mllvm -print-pipeline-passes`.

Stop after IR to experiment with opt instead: `clang -emit-llvm -O2 …`
then `opt -passes=…` on the `.bc`/`.ll`.

## LTO / linker (short)

Link-time mid-end still goes through `PassBuilder` LTO builders
(`LTOBackend.cpp` `lto::opt`). lld can force a custom mid-end string with
`--lto-newpm-passes=` (`lto::Config.OptPipeline`) and load pass plugins
via the LTO config. Placement for cross-TU work: Full/Thin *post-link*
EP callbacks, not `PipelineStart`. Debug: `--lto-debug-pass-manager` /
`-plugin-opt=debug-pass-manager`.

## llc note

llc’s `-passes=` is for NewPM **codegen / MIR** pipelines (or
`-enable-new-pm`), not a substitute for opt’s IR mid-end recipe. IR-facing
pre-ISel selection is a different path; alter IR opts with opt/clang
first, then hand off to llc.

## What I reach for first

1. Try a pass alone: `opt -passes='my-pass' -S t.ll`
2. See names: `opt --print-passes` / skim `PassRegistry.def`
3. Drop into a default O-level: `-passes='default<O2>'` plus
   `-passes-ep-optimizer-last='my-pass'` (or a plugin EP callback)
4. Wire permanently: `PassRegistry.def` (in-tree) or
   `registerPassBuilderCallbacks` + `-load-pass-plugin` /
   `-fpass-plugin`
5. Confirm placement: `-debug-pass-manager` / clang
   `-fdebug-pass-manager` / `-mllvm -print-pipeline-passes`
