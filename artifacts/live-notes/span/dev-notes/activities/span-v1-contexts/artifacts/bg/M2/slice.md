# Slice M2

## Current Design

An interprocedural run uses the Spec runner. A direct call with a body follows the intended call exit: split shared and private state, bind formals with in-memory assignments, keep each return-site fact, Meet the per-return `result := operand` transfers, overlay the callee shared exit, then drop callee locals. There is no return cell in this scheme. An indirect call, and a callee with no body, use the sound stub.

A call string is the recent call-site sequence, cut at k. A forward value context is the callee entry fact after the prologue. A backward value context is the callee exit fact that seeds the backward run. A bidirectional analysis uses both. Equal value contexts are reused across call sites in a caller until the shared context reaches a fixed point. Value-context keeps a call stack. When the callee is already on that stack, the run uses the recursion summary and weak updates.

`span analyze --mode=inter --context=callstring|value` selects the method. Default `callstring`. `--k` is 1..4, default 2. Evidence: unit and lit tests, the dev-suite check, and `make go-cov` at the RD5 gates.


- [ ] M2: Spec inter runner and the intended call exit
  Build the inter runner on Spec. Implement the intended call exit for forward and backward direct calls. Keep the sound stub for indirect calls and callees with no body. Touches `span/pkg/analysis` and its tests.
  - reads: RD2, RD3, DD2, DD3
  - tests:
    - unit: `intended-call-exit-forward`: per-return Meet happens before callee locals are dropped
    - unit: `intended-call-exit-backward`: a live call result makes each return operand live
    - integration: `spec-inter-direct-call`: a direct call enters the callee on the Spec runner
  - evidence:
    - `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/..."`

## RD2: k-limiting call strings run on all four analyses
- kind: internal-behavior
- A call string is the recent call-site sequence, limited by k. Contexts that exceed k merge.
- Both context methods run on the Spec runner. A call uses the intended call exit: bind formals, Meet each in-memory return assignment onto the call result, then drop callee locals. The shipped `ret(F)` return cell is not the handoff.
- A direct call with a body enters the callee under the chosen context. An indirect call, and a callee with no body, use the sound stub: havoc shared entities and leave the call result unknown. The engine does not resolve call targets.
- Liveness, Reaching Definitions, Interval, and Points-to each reach a fixed point under this method on small programs.
- The current CLI range and default are `--k` in 1..4 and default 2, unless a later choice changes them.


## RD3: The value-context method runs on all four analyses
- kind: internal-behavior
- For a forward analysis, the value-context key is the callee entry fact after the call prologue: shared caller state plus the bound formals. Equal entry facts share one callee analysis. A different entry fact starts a new context.
- For a backward analysis, the value-context key is the callee exit fact that seeds the backward run.
- An analysis that is both forward and backward uses both boundary facts as the key.
- Value-context also keeps a call sequence. An SCC is detected when the callee is already on that call stack. The run then uses the existing recursion summary: it does not open a new precise context for that cycle, and escaped locals of those functions are summary locations with weak updates.
- The same method runs on Liveness, Reaching Definitions, Interval, and Points-to, on the Spec runner and the intended call exit.


## Cases
- RD2: unit: `kcs-extend-merge`, `kcs-four-analyses`, `intended-call-exit-forward`, `intended-call-exit-backward` (planned for M2, M3)

### DD2: Spec inter runner
- cites: DC01
- Both methods run on the Spec runner. The intra runner stays context-free. The inter runner owns context keys, the worklist of contexts, and summaries.
- Legacy IPA files may stay until the user approves a retirement. New inter work does not add behavior to the legacy `Analysis` path.


### DD3: Intended call exit
- cites: DC01, DC03
- Forward: bind formals, Meet per-return assignments, overlay, then drop callee locals. Backward: a live call result makes each return operand live, then bind actuals from live formals.
- Direct calls with a body enter the callee. Indirect calls and callees with no body use the sound stub.


## DC01: Spec runner and the intended call exit
- level: design-choice
- chosen: Both context methods run on the Spec runner. A call binds formals, Meets each in-memory `result := return operand`, then drops callee locals. The shipped `ret(F)` cell is not the context handoff.
- why: The user chose this path. The engine sibling left that exit as the handoff, and the legacy IPA path does not run the new Spec clients.
- alternatives:
  - Keep the legacy IPA runner and add value-context beside it: leaves reaching definitions and interval without an inter path, and keeps the old call handling.
  - Spec runner with the shipped `ret(F)` epilogue: contradicts the intended call exit.


## DC03: Indirect calls use the sound stub
- level: design-choice
- chosen: An indirect call, and a callee with no body, use the sound stub. Direct calls with a body enter the callee under the chosen context. The engine still does not resolve call targets.
- why: The user chose this. It matches the engine rule that the engine does not resolve function-pointer targets.
- alternatives:
  - Enter every type-matched function: more precise, and it changes the engine rule.
  - Use points-to to enter pointees: makes the other analyses depend on points-to.


