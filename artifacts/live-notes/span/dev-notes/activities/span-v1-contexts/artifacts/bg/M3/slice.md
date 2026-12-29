# Slice M3

## Current Design

An interprocedural run uses the Spec runner. A direct call with a body follows the intended call exit: split shared and private state, bind formals with in-memory assignments, keep each return-site fact, Meet the per-return `result := operand` transfers, overlay the callee shared exit, then drop callee locals. There is no return cell in this scheme. An indirect call, and a callee with no body, use the sound stub.

A call string is the recent call-site sequence, cut at k. A forward value context is the callee entry fact after the prologue. A backward value context is the callee exit fact that seeds the backward run. A bidirectional analysis uses both. Equal value contexts are reused across call sites in a caller until the shared context reaches a fixed point. Value-context keeps a call stack. When the callee is already on that stack, the run uses the recursion summary and weak updates.

`span analyze --mode=inter --context=callstring|value` selects the method. Default `callstring`. `--k` is 1..4, default 2. Evidence: unit and lit tests, the dev-suite check, and `make go-cov` at the RD5 gates.


- [ ] M3: k-limiting call strings on the four analyses
  Run Liveness, Reaching Definitions, Interval, and Points-to under call strings. Reuse `CallString`. Keep `--k` 1..4. Touches `span/pkg/analysis`, `span/pkg/clients`, and `span/test/analyze`.
  - reads: RD2, DD4, DD6
  - tests:
    - unit: `kcs-extend-merge`: extend drops the oldest site past k, and contexts past k merge
    - unit: `kcs-four-analyses`: each analysis gives the expected facts under call strings on a small program
    - integration: `kcs-programs`: expected facts through the inter driver
  - evidence:
    - `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."`

## RD2: k-limiting call strings run on all four analyses
- kind: internal-behavior
- A call string is the recent call-site sequence, limited by k. Contexts that exceed k merge.
- Both context methods run on the Spec runner. A call uses the intended call exit: bind formals, Meet each in-memory return assignment onto the call result, then drop callee locals. The shipped `ret(F)` return cell is not the handoff.
- A direct call with a body enters the callee under the chosen context. An indirect call, and a callee with no body, use the sound stub: havoc shared entities and leave the call result unknown. The engine does not resolve call targets.
- Liveness, Reaching Definitions, Interval, and Points-to each reach a fixed point under this method on small programs.
- The current CLI range and default are `--k` in 1..4 and default 2, unless a later choice changes them.


## Cases
- RD2: unit: `kcs-extend-merge`, `kcs-four-analyses` (planned for M3)
- RD2: integration: `kcs-programs` (planned for M3)

### DD4: Call strings
- cites: DC02
- The key is the recent call-site sequence. Extend drops the oldest site past k. `--k` is 1..4, default 2.
- The existing `CallString` type is the reuse target. Keep its k-limit behavior unless a test shows it is wrong.


### DD6: Driver, tests, and gates
- cites: DC02, DC04
- `--mode=inter --context=callstring|value`. Default `callstring`. `--entry` stays.
- Unit tests sit next to the code. Lit tests stay thin. The e2e name is `contexts-dev-suite`: both methods, four analyses, three dev benchmarks, k=2 for call strings, fixed point, two equal dumps.
- New files 90%. Other existing files 80%.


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


