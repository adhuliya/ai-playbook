# Design Decisions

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

## DC03: Indirect calls use the sound stub
- level: design-choice
- chosen: An indirect call, and a callee with no body, use the sound stub. Direct calls with a body enter the callee under the chosen context. The engine still does not resolve call targets.
- why: The user chose this. It matches the engine rule that the engine does not resolve function-pointer targets.
- alternatives:
  - Enter every type-matched function: more precise, and it changes the engine rule.
  - Use points-to to enter pointees: makes the other analyses depend on points-to.

## DC04: Coverage gates match the engine sibling
- level: implementation-detail
- chosen: New files 90%. Other existing files 80%. `make go-cov GO_COV_GATE=1` enforces the gates. New basenames go in `scripts/go-cov-new.txt`.
- why: The user chose the same gates as the engine sibling.
- alternatives:
  - 90% on every touched file: stricter than the engine sibling, with no new reason.
  - Report only: the parent requires a recorded coverage target and a green suite.

## DC05: Reuse equal value contexts
- level: major-implementation-detail
- chosen: Call sites in a caller that produce the same value-context key reuse one callee context. That shared context is reanalyzed until the run reaches a fixed point. The final check uses call strings at k=2 and both methods on all four analyses.
- why: The user accepted that check and asked to reuse the value context for call sites in the caller, to avoid duplicate contexts and help the run scale.
- alternatives:
  - One fresh callee analysis per call site: simpler, and it duplicates equal contexts.
  - Require every k from 1 to 4 on the dev suite: slower than the chosen k=2 check. `--k` still accepts 1..4.


