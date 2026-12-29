## Analysis use from a NewPM transform

When a function transform needs facts about the IR, I ask the
`FunctionAnalysisManager` (`AM`) — not a global singleton and not the legacy
`getAnalysis<>` path. The request API lives on `AnalysisManager` in
`llvm/include/llvm/IR/PassManager.h`:

- `AM.getResult<PassT>(IR)` — return a cached result, or **run** the analysis
  if none is cached. Use when the pass needs the result to be correct.
- `AM.getCachedResult<PassT>(IR)` — return a pointer or `nullptr`; **never**
  runs the analysis. Use when the result is optional, or when updating an
  already-live tree (e.g. via `DomTreeUpdater`).

Typical signature: `PreservedAnalyses run(Function &F, FunctionAnalysisManager &AM)`.
Headers for the three I reach for most: `Analysis/AliasAnalysis.h`,
`IR/Dominators.h`, `Analysis/LazyValueInfo.h`.

### Three analyses I request by name

| Analysis key | Result type | Usual request |
|--------------|-------------|---------------|
| `AAManager` | `AAResults` (usable as `AliasAnalysis &`) | `AM.getResult<AAManager>(F)` |
| `DominatorTreeAnalysis` | `DominatorTree` | `AM.getResult<DominatorTreeAnalysis>(F)` |
| `LazyValueAnalysis` | `LazyValueInfo` | `AM.getResult<LazyValueAnalysis>(F)` |

**Alias analysis (`AAManager`).** Aggregates the registered AA providers into
one `AAResults` object. Header note on `AAManager`: the aggregation is
invalidated when any underlying AA result is, so transforms do **not** need to
`preserve<AAManager>()` explicitly. Query through the `AliasAnalysis` surface
(`alias`, `getModRefInfo`, …).

**Dominator tree (`DominatorTreeAnalysis`).** CFG dominance: block/instruction
dominance, DFS numbers, immediate dominators. Required for many CFG-sensitive
rewrites (mem2reg, sinking, jump threading peers). If I change the CFG and keep
the tree correct in-place (or via `DomTreeUpdater`), I mark
`preserve<DominatorTreeAnalysis>()`; if the CFG shape is untouched,
`preserveSet<CFGAnalyses>()` already covers DT (`llvm/include/llvm/IR/Analysis.h`,
`CFGAnalyses`).

**Ranges / value facts (`LazyValueAnalysis`).** `LazyValueInfo` answers
program-point integer ranges:

- `getConstantRange(V, CtxI, …)`
- `getConstantRangeAtUse(Use, …)`
- `getConstantRangeOnEdge(V, FromBB, ToBB, …)`

That is the range-like analysis I mean for day-to-day mid-end work. For loop
trip counts / addrecs, prefer `ScalarEvolutionAnalysis` → `ScalarEvolution`;
often take it with `getCachedResult` when the pass can proceed without SE.

Legacy PM still has `getAnalysis<DominatorTreeWrapperPass>()` etc. in older
passes; new code on the NewPM path should stay on `AM.getResult` /
`getCachedResult`.

### Preservation and abandon

`run` returns a `PreservedAnalyses` (`PA`) that tells the manager what is still
valid after the transform:

- No IR change → `return PreservedAnalyses::all()`.
- CFG unchanged (instructions rewritten, edges same) → often
  `PA.preserveSet<CFGAnalyses>()`; DT stays in that set when the CFG is intact.
- DT updated correctly in place → `PA.preserve<DominatorTreeAnalysis>()` (and
  PDT if you kept that too).
- Analyses you never list after an IR change → invalidated by default. That is
  the common pitfall: forgetting to preserve what you carefully updated.
- Expensive results you *could* keep but do not want later passes to inherit →
  `preserve` then `PA.abandon<…>()`. Abandon wins over preserve/set membership
  (`Analysis.h` documents abandoned analyses).

`AAManager` again: no explicit preserve needed; dep invalidation handles it
(`AliasAnalysis.h` on `AAManager`).

### In-tree call-site anchors

One real transform per pattern (study these; do not invent a toy):

- **AA + CFG preserve** — `SinkingPass::run` ·
  `llvm/lib/Transforms/Scalar/Sink.cpp` ·
  `AM.getResult<AAManager>(F)` (also DT / Loop); on change
  `PA.preserveSet<CFGAnalyses>()`.
- **DT + CFG preserve** — `PromotePass::run` ·
  `llvm/lib/Transforms/Utils/Mem2Reg.cpp` ·
  `AM.getResult<DominatorTreeAnalysis>(F)`; on change
  `PA.preserveSet<CFGAnalyses>()`.
- **LVI ranges + preserve then abandon** —
  `CorrelatedValuePropagationPass::run` ·
  `llvm/lib/Transforms/Scalar/CorrelatedValuePropagation.cpp` ·
  `AM.getResult<LazyValueAnalysis>(F)` and DT; body uses
  `LVI->getConstantRangeAtUse`; on change preserves DT/LVI, then
  `PA.abandon<LazyValueAnalysis>()` because keeping LVI is expensive
  (comment in that `run`).

### `getResult` vs `getCachedResult` contrast

- `TailCallElimPass::run` ·
  `llvm/lib/Transforms/Scalar/TailRecursionElimination.cpp` —
  AA via `getResult<AAManager>`; DT/PDT via `getCachedResult` and
  `DomTreeUpdater` when present; preserve DT/PDT if the pass changed them.
- `LoopSimplifyPass::run` · `llvm/lib/Transforms/Utils/LoopSimplify.cpp` —
  DT via `getResult<DominatorTreeAnalysis>`; SCEV via
  `getCachedResult<ScalarEvolutionAnalysis>`; preserve DT / Loop / SE when
  changed.

Rule of thumb I use: need it → `getResult`; nice-to-have or already-live →
`getCachedResult` and null-check.
