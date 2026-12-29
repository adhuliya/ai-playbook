# Slice M5

## Current Design

An interprocedural run uses the Spec runner. A direct call with a body follows the intended call exit: split shared and private state, bind formals with in-memory assignments, keep each return-site fact, Meet the per-return `result := operand` transfers, overlay the callee shared exit, then drop callee locals. There is no return cell in this scheme. An indirect call, and a callee with no body, use the sound stub.

A call string is the recent call-site sequence, cut at k. A forward value context is the callee entry fact after the prologue. A backward value context is the callee exit fact that seeds the backward run. A bidirectional analysis uses both. Equal value contexts are reused across call sites in a caller until the shared context reaches a fixed point. Value-context keeps a call stack. When the callee is already on that stack, the run uses the recursion summary and weak updates.

`span analyze --mode=inter --context=callstring|value` selects the method. Default `callstring`. `--k` is 1..4, default 2. Evidence: unit and lit tests, the dev-suite check, and `make go-cov` at the RD5 gates.


- [ ] M5: Driver, docs, gates, and the dev-suite check
  Add `--context=callstring|value`, default `callstring`. Update the human doc and the quirks catalog. Meet the coverage gates. Run both methods on the three dev benchmarks. Touches `span/pkg/cmdline`, `scripts/`, `Makefile`, `docs/`, and `README.md` (index row only).
  - reads: RD4, RD5, DD6
  - tests:
    - unit: `analyze-context-flag`: the flag parses, the default is callstring, and a bad value errors
    - integration: `coverage-target-met`: suite green at new files 90% and other existing files 80%
    - e2e: `contexts-dev-suite`: both methods and all four analyses on the three dev benchmarks, k=2 for call strings, fixed point, two equal dumps
  - evidence:
    - `scripts/run_in_docker.sh make test go-cov GO_COV_GATE=1`
    - `scripts/run_in_docker.sh make contexts-dev-suite`
    - `scripts/check_repo_hygiene.sh`


## RD4: Both methods are selectable and tested
- kind: end-user-interface
- `span analyze --mode=inter` selects the method with `--context=callstring` or `--context=value`. The default is `callstring`. `--k` and `--entry` stay. `--k` applies to call strings.
- Unit tests check each method on each analysis. A final check runs both methods on the dev suite: all four analyses, call strings at k=2, each run reaches a fixed point, and two runs give equal fact dumps.
- Equal value contexts are reused for call sites in a caller until that shared context reaches a fixed point. The implementation must scale enough for that dev-suite check.


## RD5: Coverage meets the sibling gates
- kind: internal-behavior
- New files meet 90%. Other existing files meet 80%. The gate is `make go-cov GO_COV_GATE=1`.
- The final suite is green at those gates.

## Cases
- RD4: unit: `analyze-context-flag` (planned for M5)
- RD4: e2e: `contexts-dev-suite` (planned for M5)
- RD5: integration: `coverage-target-met` (planned for M5)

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


