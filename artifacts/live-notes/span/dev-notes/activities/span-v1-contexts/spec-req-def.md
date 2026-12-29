# Requirement Definition

## Problem: Context methods are missing on the new engine

SPAN v1 compares interprocedural approaches on C programs. Those approaches need a context method. The repo already has a k-limiting call-string runner, but it is tied to the old analysis interface and does not run the new Spec clients for reaching definitions and interval. There is no value-context method. Until both methods run on all four analyses, the approaches in the next sibling cannot start.

## RD1: Existing context code is audited
- kind: internal-behavior
- Review `span/pkg/analysis/callstrings.go`, `run_ipa.go`, the inter path of `span analyze`, and the Spec call protocol. Record findings and decisions before new context code is written.
- Existing call-string behavior counts toward the scope. Fill only the gaps.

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

## RD4: Both methods are selectable and tested
- kind: end-user-interface
- `span analyze --mode=inter` selects the method with `--context=callstring` or `--context=value`. The default is `callstring`. `--k` and `--entry` stay. `--k` applies to call strings.
- Unit tests check each method on each analysis. A final check runs both methods on the dev suite: all four analyses, call strings at k=2, each run reaches a fixed point, and two runs give equal fact dumps.
- Equal value contexts are reused for call sites in a caller until that shared context reaches a fixed point. The implementation must scale enough for that dev-suite check.

## RD5: Coverage meets the sibling gates
- kind: internal-behavior
- New files meet 90%. Other existing files meet 80%. The gate is `make go-cov GO_COV_GATE=1`.
- The final suite is green at those gates.
