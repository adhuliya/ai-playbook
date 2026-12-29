# Explore: NewPM AA / DT / range analysis from a transform

## Request pattern (`FunctionAnalysisManager`)

- API: `llvm/include/llvm/IR/PassManager.h` — `AM.getResult<PassT>(IR)` runs if uncached; `AM.getCachedResult<PassT>(IR)` returns pointer or null, never runs.
- Transform `run(Function &F, FunctionAnalysisManager &AM)` asks FAM; result types below.
- Need result → `getResult`. Optional / update-only → `getCachedResult` (null-safe).

| Analysis key | Result | Typical request |
|---|---|---|
| `AAManager` | `AAResults` (`AliasAnalysis &`) | `AM.getResult<AAManager>(F)` |
| `DominatorTreeAnalysis` | `DominatorTree` | `AM.getResult<DominatorTreeAnalysis>(F)` |
| `LazyValueAnalysis` | `LazyValueInfo` | `AM.getResult<LazyValueAnalysis>(F)` |

- Headers: `Analysis/AliasAnalysis.h`, `IR/Dominators.h`, `Analysis/LazyValueInfo.h`.
- Range pick: **LazyValueInfo** — `getConstantRange` / `getConstantRangeAtUse` / `getConstantRangeOnEdge` give program-point integer ranges. SCEV (`ScalarEvolutionAnalysis` → `ScalarEvolution`) better for loop trip / addrec; optional via `getCachedResult` when not required.

## Preservation

- No change → `return PreservedAnalyses::all()`.
- CFG unchanged → often `PA.preserveSet<CFGAnalyses>()` (`llvm/include/llvm/IR/Analysis.h`); DT covered by that set when CFG intact.
- DT updated in-place → `PA.preserve<DominatorTreeAnalysis>()` (and/or DomTreeUpdater + preserve PDT).
- `AAManager`: do not need explicit preserve; invalidates with aggregated AA deps (`AliasAnalysis.h` note on `AAManager`).
- LVI expensive: may `preserve` then `abandon<LazyValueAnalysis>()` so later passes do not keep it (CVP).
- Unlisted analyses after IR change → invalidated by default.

## In-tree call sites (one each)

- **AA** — `SinkingPass::run` · `llvm/lib/Transforms/Scalar/Sink.cpp` · `AM.getResult<AAManager>(F)`; preserve `CFGAnalyses`.
- **DT** — `PromotePass::run` · `llvm/lib/Transforms/Utils/Mem2Reg.cpp` · `AM.getResult<DominatorTreeAnalysis>(F)`; on change `preserveSet<CFGAnalyses>()`.
- **LVI (ranges)** — `CorrelatedValuePropagationPass::run` · `llvm/lib/Transforms/Scalar/CorrelatedValuePropagation.cpp` · `AM.getResult<LazyValueAnalysis>(F)` (+ DT); uses `LVI->getConstantRangeAtUse`; preserve DT/LVI then `abandon<LazyValueAnalysis>()`.

## Cached-result contrast

- `TailCallElimPass::run` · `TailRecursionElimination.cpp` — AA via `getResult<AAManager>`; DT/PDT via `getCachedResult` + `DomTreeUpdater`; preserve DT/PDT if changed.
- `LoopSimplifyPass::run` · `LoopSimplify.cpp` — DT `getResult`; SCEV `getCachedResult<ScalarEvolutionAnalysis>`; preserve DT/Loop/SE when changed.
