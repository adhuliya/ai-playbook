# Design

## Current Design

Shipped (maintenance handoff). `span/pkg/analysis` holds `Spec[F]`, `Runner`, the toolkit, and the call protocol. `span/pkg/analysis/lattice` holds `EntityMap`, `SmallSet`, `BitSet`, and `Range`. `span/pkg/clients` holds `botbot`, `livevars`, `reachingdefs`, `interval`, and `pointsto`. `registry.go` lists `botbot`, `botbot-bwd`, `livevars`, `reachingdefs`, `interval`, and `pointsto`. Intra `span analyze` uses `NewRunner`. The engine reads a loaded TU and does not edit it. Spec `Meet` is the confluence operator.

Touched paths: `span/pkg/analysis`, `span/pkg/analysis/lattice`, `span/pkg/clients`, `span/pkg/spir/copy_assign.go`, `span/test/analyze`, `scripts/dev-suite.sh`, `scripts/engine-dev-suite.sh`, `scripts/go-cov.sh`, `scripts/go-cov-new.txt`, `Makefile`, `docs/analysis-engine.md`, `docs/analysis-quirks.md`, `docs/dev-usage.md`, `span/pkg/analysis/dev-guide.md`, and the README index row. Commits run from `9eea2ec` through `405d923`.

Must not break: `make test`, `make engine-dev-suite`, and `make go-cov GO_COV_GATE=1` (new files 90%, other existing files 80%). Intra calls stay on the sound stub. IPA files stay compile-only. The intended call exit for the next sibling binds formals, Meets each in-memory `result := return operand`, then drops callee locals (DD5). Shipped lowering of `return o` to `ret(F) := o` may remain until that sibling changes it. Benchmarks stay in `not-for-git/`. Do not edit `linker.go`, `spir.proto`, or `slang` output.

## Decisions

### DD1: Scope and boundary
- cites: DC11, DC13
- Owns `span/pkg/analysis` (the interprocedural files only as DC11 says), `analysis/lattice`, `span/pkg/clients`, the `analyze` command's analysis names, and the dev-suite analyze stage.
- Does not own `span/pkg/spir` (a small accessor is allowed, with a test), `linker.go`, `spir.proto`, or `slang`. The next siblings own context methods and the three approaches, but this interface must carry them (DD2, DD5).
- Reuse what the audit rates sound; a new type needs a gap in `engine-review.md`.

### DD2: The spec interface
- cites: DC03, DC12
- A spec is stateless: `Name`, `Direction`, `Boundary`, `Top`, `Meet(dst, src)` in place, `Equal`, `Transfer(in, insn, env)`. The runner owns graph, worklist, and facts.
- Optional capabilities, found once at start: `EdgeTransfer`, `Widener`, `BlockTransfer`, `FrameOps`, `StmtView`, `StmtGraph`, `Rewrite`. The last three are the SPAN, Lerner, and cascading interfaces; they embed the base spec and are only specified here.
- A compound analysis is a spec over a product of component facts. A test-only compound (two small specs in lock step) proves the interface carries it.
- A non-generic `Runner` is the face for the driver and the registry. The value path (generics, concrete fixed shapes, or boxed) is chosen by the M2 spike with a bias to concrete types (DC12). The spec, the runner, the value containers, and the toolkit stay separate parts behind small interfaces, so a change of path touches the runner and the value types only.

### DD3: The runner
- cites: DC07
- Input: function, spec, boundary fact, call handler. Output: far-end fact, block facts, error. Deterministic order (spec order, ties by block id). A malformed fact is an error naming the function; no panic on a valid TU.
- A two-successor block holds an edge pair built by the runner. A spec without `EdgeTransfer` gives one fact for both edges. Loop heads (targets of back edges) apply `Widen` when present.
- A graph-only body is skipped. Per-instruction facts come from replaying a block (`FactAt`); the runner stores block-boundary facts only.
- `botbot` forward and backward are the engine smoke specs.

### DD4: Fact representation
- cites: DC05
- Entity-keyed facts use `EntityMap[V]`: sparse with a default, small-array path up to about 8 entries, copy on write, strong and weak update, `Restrict`, `Overlay`.
- Values: interval = two 64-bit words plus flags; points-to = three inline pointees, spill to a shared set, flag for "any"; liveness = bit per entity; definitions = the small-set form. Sizes and thresholds are measured in M2 and M3.
- Go benchmarks exist per value type; the dev-suite time and allocations per analysis are compared with the M1 baselines.

### DD5: The call-site protocol and the toolkit
- cites: DC06, DC02, DC01, DC15, DC16, DC19
- Shared entities: globals, heap objects, and escaped locals and parameters. Private: all other locals. The toolkit computes the partition once per TU.
- Forward at a call: split; entry fact = shared part plus in-memory `formal := actual` through `Transfer`; keep each return-site fact; at each return run in-memory `result := <return operand>` through `Transfer`; `Meet` those result facts; overlay the callee's shared exit on the caller frame; drop callee privates. Do not apply the return assignments in sequence on one fact. Do not evaluate a return operand after callee locals are dropped.
- Backward: if the call result is live after the call, each return operand is live at its return site (backward transfer of the same assignments). Then bind actuals from live formals. Overlay shared entry; drop callee privates.
- Aggregate args and returns copy field by field (DC16). Synthetic copies are `spir.CopyAssign`, not inserted into the TU (DC15). Escaped locals of a function in a recursion cycle are summary locations (weak updates only).
- Engine `Meet` stays the name of the confluence operator. It is not renamed to a classical Join.
- Without an interprocedural engine: the havoc stub (shared entities become Bot, result unknown). Indirect calls and callees with no body use the stub. The toolkit also gives the functions that match a function type.
- A test-only context-insensitive driver tests the protocol, forward and backward, with and without recursion.
- Shipped code may still lower `return o` to `ret(F) := o`. The handoff scheme for the next sibling does not use that cell (DC19).

### DD6: Order and the vertical slice
- cites: DC04
- `botbot`, then Liveness, Reaching definitions, Interval, Points-to. A slice is: spec and client, unit tests, lit tests on corpus programs, a full intra run on the dev suite (its stage added to `make dev-suite`), benchmarks, its coverage gate, and its doc section. The next slice starts when the gate is green.

### DD7: Analyses
- cites: DC08, DC09, DC01
- Liveness: backward; a use of a field or an element uses the base variable; an escaped variable is live across a call.
- Reaching definitions: forward may; a definition is an instruction id (a call result and a parameter at entry count); strong update of a simple variable kills; any other store is a weak definition of every escaped variable of the function; it does not read points-to.
- Interval: integers only; per-edge refinement on comparisons; widen to the type bounds at loop heads; no narrowing; overflow beyond the type goes to unknown.
- Points-to: locations are variables, fields, heap sites, array summaries, and functions; a function pointer is a regular pointer holding the type-matched functions until narrowed; a store through a pointer is weak, a plain assignment strong.

### DD8: Driver and docs
- cites: DC13
- The registry lists `botbot`, `livevars`, `pointsto`, `reachingdefs`, `interval`, with a unit test of the name list and the error text. `span analyze` flags are unchanged except the names. `docs/analysis-engine.md` (human doc, in the README index) and `span/pkg/analysis/dev-guide.md` (agent doc, out of the index) are kept current, and a catalog of quirks and defects is kept as `docs/spir-quirks.md` is.

### DD9: Tests and gates
- cites: DC10
- Unit tests sit next to the code. Small C programs for lit tests live once in `test/programs/` and are reached with `%corpus`; the analysis lit tests live in `span/test/analyze`. Expected facts are written by hand from the program, not copied from the output.
- Tiers: unit per spec, container, and toolkit function; integration at engine to SPIR, at the call protocol, and per analysis on programs and on the dev suite; e2e is the dev suite for all four analyses.
- `make go-cov` measures the engine packages (DC10 exclusions); `GO_COV_GATE=1` enforces new files 90% and other existing files 80%. `scripts/go-cov-new.txt` lists the new basenames.

### DD10: Inherited facts to honor
- cites: DC13
- The IR facts the engine depends on are in `docs/spir-quirks.md` and `span/pkg/spir/dev-guide.md`. In particular: the global-init function has a body and no source name; `EntityStack` and `MainFuncIdSafe` are used by the analyses and stay; slang output has warnings (OD29) the engine tolerates; `span link` output is not trusted (use the xtu output); a graph-only function body is skipped; a `return` carries an operand directly.

## Test Plan

- TC1 (RD1, audit): integration: `engine-audit-baseline`
- TC2 (RD2, interface): unit: `spec-capabilities`, `compound-product-spec`
- TC3 (RD3, runner and botbot): unit engine: `botbot-two-successor`, `edge-fact-pair`, `fixed-point-idempotent`, `deterministic-facts`, `widening-terminates`, `graph-only-body-skipped`, `backward-fixed-point`, `insn-fact-on-demand`; integration engine to SPIR: `engine-spir-boundary`
- TC4 (RD4, values): unit values: `entity-map-default`, `entity-map-cow`, `small-set-spill`; benchmark: `value-benchmarks`
- TC5 (RD5, call protocol): unit values: `entity-map-restrict-overlay`; unit toolkit: `escaped-locations`, `shared-private-partition`, `recursion-summary-locals`, `type-matched-functions`, `call-havoc-set`, `call-lowering`; integration toolkit to SPIR: `toolkit-spir-boundary`; integration call protocol: `call-protocol-forward`, `call-protocol-backward`, `call-protocol-recursion`
- TC6 (RD6, liveness): unit: `intra-liveness`; integration: `liveness-programs`, `liveness-dev-suite`
- TC7 (RD7, reaching definitions): unit: `intra-reachdefs`; integration: `reachdefs-programs`, `reachdefs-dev-suite`
- TC8 (RD8, interval): unit: `intra-interval`, `interval-widening`, `interval-branch-refine`; integration: `interval-programs`, `interval-dev-suite`
- TC9 (RD9, points-to): unit: `intra-pointsto`; integration: `pointsto-programs`, `pointsto-dev-suite`
- TC10 (RD10, driver and docs): unit registry: `registry-names`; integration: `analyze-analysis-names`
- TC11 (RD11, coverage): integration: `coverage-target-met`
- TC12 (RD12, real programs): e2e: `engine-dev-suite`

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | integration: `engine-audit-baseline` (done by M1) | `artifacts/engine-review.md`, `artifacts/engine-baseline.md`, `scripts/go-cov.sh` |
| RD2 | TC2 | unit: `spec-capabilities`, `compound-product-spec` (done by M2) | `span/pkg/analysis/spec.go`, `runner.go`, `runner_test.go` |
| RD3 | TC3 | unit engine: `botbot-two-successor`, `edge-fact-pair`, `fixed-point-idempotent`, `deterministic-facts`, `widening-terminates`, `graph-only-body-skipped`, `backward-fixed-point`, `insn-fact-on-demand` (done by M2); integration engine to SPIR: `engine-spir-boundary` (done by M2) | `span/pkg/analysis/runner*.go`, `tb_fact.go`; `span/pkg/clients/botbot.go`; `span/test/analyze/botbot_smoke.analyze.c` |
| RD4 | TC4 | unit values: `entity-map-default`, `entity-map-cow`, `small-set-spill`; benchmark: `value-benchmarks` (done by M3) | `span/pkg/analysis/lattice/entity_map.go`, `small_set.go`, `bitset.go` |
| RD5 | TC5 | unit values: `entity-map-restrict-overlay`; unit toolkit: `escaped-locations`, `shared-private-partition`, `recursion-summary-locals`, `type-matched-functions`, `call-havoc-set`, `call-lowering`; integration toolkit to SPIR: `toolkit-spir-boundary`; integration call protocol: `call-protocol-forward`, `call-protocol-backward`, `call-protocol-recursion` (done by M3) | `span/pkg/analysis/toolkit.go`, `call_protocol.go`; `span/pkg/spir/copy_assign.go` |
| RD6 | TC6 | unit: `intra-liveness`; integration: `liveness-programs`, `liveness-dev-suite` (done by M4) | `span/pkg/clients/livevars.go`; `span/test/analyze/livevars_*`; `docs/analysis-engine.md` |
| RD7 | TC7 | unit: `intra-reachdefs`; integration: `reachdefs-programs`, `reachdefs-dev-suite` (done by M5) | `span/pkg/clients/reachingdefs.go`; `span/test/analyze/reachdefs_*` |
| RD8 | TC8 | unit: `intra-interval`, `interval-widening`, `interval-branch-refine`; integration: `interval-programs`, `interval-dev-suite` (done by M6) | `span/pkg/clients/interval.go`; `lattice/range_value.go`; `span/test/analyze/interval_*` |
| RD9 | TC9 | unit: `intra-pointsto`; integration: `pointsto-programs`, `pointsto-dev-suite` (done by M7) | `span/pkg/clients/pointsto.go`; `span/test/analyze/pointsto_*`; `docs/analysis-engine.md` |
| RD10 | TC10 | unit registry: `registry-names`; integration: `analyze-analysis-names` (done by M8) | `span/pkg/clients/registry.go`; `docs/analysis-engine.md`; `docs/analysis-quirks.md`; `span/pkg/analysis/dev-guide.md` |
| RD11 | TC11 | integration: `coverage-target-met` (done by M8) | `scripts/go-cov.sh`; `scripts/go-cov-new.txt` |
| RD12 | TC12 | e2e: `engine-dev-suite` (done by M8) | `scripts/engine-dev-suite.sh`; `Makefile` `engine-dev-suite` |
