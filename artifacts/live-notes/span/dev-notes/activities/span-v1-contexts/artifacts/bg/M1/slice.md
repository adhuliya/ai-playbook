# Slice M1

## Current Design

An interprocedural run uses the Spec runner. A direct call with a body follows the intended call exit: split shared and private state, bind formals with in-memory assignments, keep each return-site fact, Meet the per-return `result := operand` transfers, overlay the callee shared exit, then drop callee locals. There is no return cell in this scheme. An indirect call, and a callee with no body, use the sound stub.

A call string is the recent call-site sequence, cut at k. A forward value context is the callee entry fact after the prologue. A backward value context is the callee exit fact that seeds the backward run. A bidirectional analysis uses both. Equal value contexts are reused across call sites in a caller until the shared context reaches a fixed point. Value-context keeps a call stack. When the callee is already on that stack, the run uses the recursion summary and weak updates.

`span analyze --mode=inter --context=callstring|value` selects the method. Default `callstring`. `--k` is 1..4, default 2. Evidence: unit and lit tests, the dev-suite check, and `make go-cov` at the RD5 gates.


- [ ] M1: Audit the existing context code
  Review `callstrings.go`, `run_ipa.go`, the inter path of `span analyze`, and the Spec call protocol. Write `artifacts/context-review.md` with each finding and its decision. Record whether the current inter lit test still runs. Touches `span/pkg/analysis`, `span/pkg/cmdline`, and `artifacts/` (read only, plus the review file).
  - reads: RD1, DD1, DD4
  - tests:
    - integration: `context-audit-baseline`: the review file exists, and the current inter smoke still runs or the failure is recorded
  - evidence:
    - `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/..."`

## RD1: Existing context code is audited
- kind: internal-behavior
- Review `span/pkg/analysis/callstrings.go`, `run_ipa.go`, the inter path of `span analyze`, and the Spec call protocol. Record findings and decisions before new context code is written.
- Existing call-string behavior counts toward the scope. Fill only the gaps.


## Cases
- RD1: integration: `context-audit-baseline` (planned for M1)

### DD1: Scope and boundary
- cites: DC01
- Owns the interprocedural runner, call strings, value contexts, the `--context` flag, and tests for both methods on the four analyses.
- Does not own SPAN, Lerner, cascading, `span link`, `slang`, or SPIR except a small tested accessor.
- Audit the existing call-string IPA before changing it.


### DD4: Call strings
- cites: DC02
- The key is the recent call-site sequence. Extend drops the oldest site past k. `--k` is 1..4, default 2.
- The existing `CallString` type is the reuse target. Keep its k-limit behavior unless a test shows it is wrong.


## DC01: Spec runner and the intended call exit
- level: design-choice
- chosen: Both context methods run on the Spec runner. A call binds formals, Meets each in-memory `result := return operand`, then drops callee locals. The shipped `ret(F)` cell is not the context handoff.
- why: The user chose this path. The engine sibling left that exit as the handoff, and the legacy IPA path does not run the new Spec clients.
- alternatives:
  - Keep the legacy IPA runner and add value-context beside it: leaves reaching definitions and interval without an inter path, and keeps the old call handling.
  - Spec runner with the shipped `ret(F)` epilogue: contradicts the intended call exit.


## DC02: Context flag on the existing inter command
- level: design-choice
- chosen: `span analyze --mode=inter --context=callstring|value`. Default `callstring`. Keep `--k` and `--entry`. `--k` applies to call strings.
- why: The user chose this. The current inter command keeps its meaning, and value-context is an explicit selection.
- alternatives:
  - New `--mode` values: changes the existing inter command shape.
  - A separate flag that replaces call strings: less explicit than a named context choice.


