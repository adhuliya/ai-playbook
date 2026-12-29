# Design

## Current Design

An interprocedural run uses the Spec runner. A direct call with a body follows the intended call exit: split shared and private state, bind formals with in-memory assignments, keep each return-site fact, Meet the per-return `result := operand` transfers, overlay the callee shared exit, then drop callee locals. There is no return cell in this scheme. An indirect call, and a callee with no body, use the sound stub.

A call string is the recent call-site sequence, cut at k. A forward value context is the callee entry fact after the prologue. A backward value context is the callee exit fact that seeds the backward run. A bidirectional analysis uses both. Equal value contexts are reused across call sites in a caller until the shared context reaches a fixed point. Value-context keeps a call stack. When the callee is already on that stack, the run uses the recursion summary and weak updates.

`span analyze --mode=inter --context=callstring|value` selects the method. Default `callstring`. `--k` is 1..4, default 2. Evidence: unit and lit tests, the dev-suite check, and `make go-cov` at the RD5 gates.

## Decisions

### DD1: Scope and boundary
- cites: DC01
- Owns the interprocedural runner, call strings, value contexts, the `--context` flag, and tests for both methods on the four analyses.
- Does not own SPAN, Lerner, cascading, `span link`, `slang`, or SPIR except a small tested accessor.
- Audit the existing call-string IPA before changing it.

### DD2: Spec inter runner
- cites: DC01
- Both methods run on the Spec runner. The intra runner stays context-free. The inter runner owns context keys, the worklist of contexts, and summaries.
- Legacy IPA files may stay until the user approves a retirement. New inter work does not add behavior to the legacy `Analysis` path.

### DD3: Intended call exit
- cites: DC01, DC03
- Forward: bind formals, Meet per-return assignments, overlay, then drop callee locals. Backward: a live call result makes each return operand live, then bind actuals from live formals.
- Direct calls with a body enter the callee. Indirect calls and callees with no body use the sound stub.

### DD4: Call strings
- cites: DC02
- The key is the recent call-site sequence. Extend drops the oldest site past k. `--k` is 1..4, default 2.
- The existing `CallString` type is the reuse target. Keep its k-limit behavior unless a test shows it is wrong.

### DD5: Value contexts
- cites: DC01, DC05
- Forward key: callee entry fact after the prologue. Backward key: callee exit seed. Bidirectional key: both.
- Equal keys share one context. Reuse that context for later call sites in the caller, and reanalyze it until the fixed point.
- A call stack detects an SCC when the callee is already on the stack. Then use the toolkit recursion summary.

### DD6: Driver, tests, and gates
- cites: DC02, DC04
- `--mode=inter --context=callstring|value`. Default `callstring`. `--entry` stays.
- Unit tests sit next to the code. Lit tests stay thin. The e2e name is `contexts-dev-suite`: both methods, four analyses, three dev benchmarks, k=2 for call strings, fixed point, two equal dumps.
- New files 90%. Other existing files 80%.

## Test Plan

- TC1 (RD1, audit): integration: `context-audit-baseline`
- TC2 (RD2, call strings): unit: `kcs-extend-merge`, `kcs-four-analyses`, `intended-call-exit-forward`, `intended-call-exit-backward`; integration: `kcs-programs`
- TC3 (RD3, value context): unit: `valuectx-key`, `valuectx-reuse`, `valuectx-scc`, `valuectx-four-analyses`; integration: `valuectx-programs`
- TC4 (RD4, driver and suite): unit: `analyze-context-flag`; e2e: `contexts-dev-suite`
- TC5 (RD5, coverage): integration: `coverage-target-met`

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | integration: `context-audit-baseline` (done by M1) | `artifacts/context-review.md`, `artifacts/context-baseline.md`, `span/pkg/analysis`, `span/pkg/cmdline`, `span/test/analyze/waveA_inter.analyze.c` |
| RD2 | TC2 | unit: `intended-call-exit-forward`, `intended-call-exit-backward` (done by M2); unit: `kcs-extend-merge`, `kcs-four-analyses` (done by M3); integration: `spec-inter-direct-call` (done by M2); integration: `kcs-programs` (done by M3) | `span/pkg/analysis/call_protocol.go`, `span/pkg/analysis/spec_inter.go`, `span/pkg/analysis/spec_inter_dump.go`, `span/pkg/clients`, `span/pkg/cmdline/analyze.go`, `span/test/analyze/kcs_programs.analyze.c` |
| RD3 | TC3 | unit: `valuectx-key`, `valuectx-reuse`, `valuectx-scc`, `valuectx-four-analyses` (done by M4); integration: `valuectx-programs` (done by M4) | `span/pkg/analysis/spec_value.go`, `span/pkg/analysis/spec_value_dump.go`, `span/pkg/clients`, `span/pkg/cmdline/analyze.go`, `span/test/analyze/valuectx_programs.analyze.c` |
| RD4 | TC4 | unit: `analyze-context-flag` (planned for M5); e2e: `contexts-dev-suite` (planned for M5) | TBD |
| RD5 | TC5 | integration: `coverage-target-met` (planned for M5) | TBD |
