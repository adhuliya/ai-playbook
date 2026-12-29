# Design Decisions

## DC01: Whole project goes into the one TU
- level: design-choice
- chosen: `slang -xtu` emits every function and global defined in the named files.
- why: Deterministic, no reachability needed, and later layers can pick any entry. It matches the per-file outputs' union, so parity is checkable.
- alternatives:
  - Only functions reachable from `main` (imported on demand): smaller, but it misses address-taken and unreferenced functions and depends on an entry point.
  - Both modes behind a flag: extra surface for no v1 need.

## DC02: Flag on `slang`, per-file mode stays
- level: design-choice
- chosen: `-xtu` selects the cross-TU mode; the per-file mode stays the default. `span slang` passes it through.
- why: The existing lit tests and the per-file path keep working and serve as a parity oracle.
- alternatives:
  - Make cross-TU the only mode: loses the oracle and breaks existing tests.
  - A separate two-step command or script (map file, then second pass): a manual workflow; CONV6 wants one driver.

## DC03: Keep `span link` untouched; use it as an oracle
- level: design-choice
- chosen: No change to `span link`. Compare xtu output with it where it is correct; the xtu path must pass the case where it fails.
- why: The user will fix the linker later; the comparison proves the xtu path is at least as good.
- alternatives:
  - Fix the linker here: scope creep into layer C (`span/pkg/spir`).
  - No comparison: no independent check of the merge.

## DC04: Benchmark acceptance is parity plus timing
- level: design-choice
- chosen: For each of the three dev benchmarks the xtu result loads (`span load --check`) and holds the same function names as the union of per-file outputs. The dev suite also reports both wall times.
- why: A function-name check catches dropped bodies, the defect that motivated the work; timing shows the benefit.
- alternatives:
  - Load check only: misses silent drops.
  - Also run an analysis on each result: that is layer D's scope; a single inter case in e2e covers the link to the engine.

## DC05: Coverage is measured on the new code with `llvm-cov`
- level: implementation-detail
- chosen: A coverage build of `slang` runs the lit suite; the gate is at least 85% line coverage of the new cross-TU code. The rest of `slang` is reported only.
- why: The container has `llvm-cov` and `llvm-profdata`. Gating all of the 10,000-line `slang` would need many tests for old code.
- alternatives:
  - A written case matrix, no line number: not measurable.
  - Whole-`slang` target: out of proportion to this layer.

## DC06: In-process ASTs and the AST importer, not the extdef tool
- level: major-implementation-detail
- chosen: `slang` builds the ASTs of the named files in-process (`ClangTool::buildASTs`), builds the definition map itself, and imports definitions into one host AST with `ASTImporter` (Clang 19, the CrossTU library). Host is the first TU. This is the agent's default (the user did not state it).
- why: One command, no temp files, no dependency on the `clang-extdef-mapping` binary. It keeps the existing SPIR generator unchanged: it still sees one AST context. Memory is fine for the dev benchmarks (at most 57 TUs).
- alternatives:
  - Run `clang-extdef-mapping` and load `.ast` files lazily (the analyzer's CTU design): scales to huge projects, but needs a two-step build and temp files.
  - Merge in the SPIR generator across several ASTs: changes the 9,700-line generator and its single-context assumptions.
- risk: the host AST may need generator fixes when imported nodes carry source locations from another TU; M3 starts with a spike on `test/programs/multi`.

## DC07: Static entities are qualified like `span link`
- level: major-implementation-detail
- chosen: A `static` function or variable gets the name `static::<tu name>::<name>` when it comes from a TU, as `span link` does (`staticQualifiedName`). This is the agent's default.
- why: Names stay unique in one SPIR TU, and the parity check against `span link` compares equal names.
- alternatives:
  - Suffix with a counter: unstable across runs and not comparable with the linker.
  - Reject clashes: valid C programs often reuse static names.
