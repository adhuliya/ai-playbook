# Slice M4

## Current Design

An interprocedural run uses the Spec runner. A direct call with a body follows the intended call exit: split shared and private state, bind formals with in-memory assignments, keep each return-site fact, Meet the per-return `result := operand` transfers, overlay the callee shared exit, then drop callee locals. There is no return cell in this scheme. An indirect call, and a callee with no body, use the sound stub.

A call string is the recent call-site sequence, cut at k. A forward value context is the callee entry fact after the prologue. A backward value context is the callee exit fact that seeds the backward run. A bidirectional analysis uses both. Equal value contexts are reused across call sites in a caller until the shared context reaches a fixed point. Value-context keeps a call stack. When the callee is already on that stack, the run uses the recursion summary and weak updates.

`span analyze --mode=inter --context=callstring|value` selects the method. Default `callstring`. `--k` is 1..4, default 2. Evidence: unit and lit tests, the dev-suite check, and `make go-cov` at the RD5 gates.


- [ ] M4: Value contexts on the four analyses
  Key a forward context by the callee entry fact and a backward context by the exit seed. Reuse equal contexts across call sites in a caller until the fixed point. Detect an SCC from the call stack and use the recursion summary. Touches `span/pkg/analysis`, `span/pkg/clients`, and `span/test/analyze`.
  - reads: RD3, DD5, DD6
  - tests:
    - unit: `valuectx-key`: equal entry facts share a context; a different fact starts a new one
    - unit: `valuectx-reuse`: two call sites with the same key reuse one callee context
    - unit: `valuectx-scc`: a callee already on the stack uses the recursion summary
    - unit: `valuectx-four-analyses`: each analysis gives the expected facts under value-context
    - integration: `valuectx-programs`: expected facts through the inter driver
  - evidence:
    - `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."`

## RD3: The value-context method runs on all four analyses
- kind: internal-behavior
- For a forward analysis, the value-context key is the callee entry fact after the call prologue: shared caller state plus the bound formals. Equal entry facts share one callee analysis. A different entry fact starts a new context.
- For a backward analysis, the value-context key is the callee exit fact that seeds the backward run.
- An analysis that is both forward and backward uses both boundary facts as the key.
- Value-context also keeps a call sequence. An SCC is detected when the callee is already on that call stack. The run then uses the existing recursion summary: it does not open a new precise context for that cycle, and escaped locals of those functions are summary locations with weak updates.
- The same method runs on Liveness, Reaching Definitions, Interval, and Points-to, on the Spec runner and the intended call exit.


## Cases
- RD3: unit: `valuectx-key`, `valuectx-reuse`, `valuectx-scc`, `valuectx-four-analyses` (planned for M4)
- RD3: integration: `valuectx-programs` (planned for M4)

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


## DC01: Spec runner and the intended call exit
- level: design-choice
- chosen: Both context methods run on the Spec runner. A call binds formals, Meets each in-memory `result := return operand`, then drops callee locals. The shipped `ret(F)` cell is not the context handoff.
- why: The user chose this path. The engine sibling left that exit as the handoff, and the legacy IPA path does not run the new Spec clients.
- alternatives:
  - Keep the legacy IPA runner and add value-context beside it: leaves reaching definitions and interval without an inter path, and keeps the old call handling.
  - Spec runner with the shipped `ret(F)` epilogue: contradicts the intended call exit.


## DC05: Reuse equal value contexts
- level: major-implementation-detail
- chosen: Call sites in a caller that produce the same value-context key reuse one callee context. That shared context is reanalyzed until the run reaches a fixed point. The final check uses call strings at k=2 and both methods on all four analyses.
- why: The user accepted that check and asked to reuse the value context for call sites in the caller, to avoid duplicate contexts and help the run scale.
- alternatives:
  - One fresh callee analysis per call site: simpler, and it duplicates equal contexts.
  - Require every k from 1 to 4 on the dev suite: slower than the chosen k=2 check. `--k` still accepts 1..4.



## DC02: Context flag on the existing inter command
- level: design-choice
- chosen: `span analyze --mode=inter --context=callstring|value`. Default `callstring`. Keep `--k` and `--entry`. `--k` applies to call strings.
- why: The user chose this. The current inter command keeps its meaning, and value-context is an explicit selection.
- alternatives:
  - New `--mode` values: changes the existing inter command shape.
  - A separate flag that replaces call strings: less explicit than a named context choice.


## DC04: Coverage gates match the engine sibling
- level: implementation-detail
- chosen: New files 90%. Other existing files 80%. `make go-cov GO_COV_GATE=1` enforces the gates. New basenames go in `scripts/go-cov-new.txt`.
- why: The user chose the same gates as the engine sibling.
- alternatives:
  - 90% on every touched file: stricter than the engine sibling, with no new reason.
  - Report only: the parent requires a recorded coverage target and a green suite.


