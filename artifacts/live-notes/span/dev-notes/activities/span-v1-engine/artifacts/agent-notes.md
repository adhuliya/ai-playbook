# Agent notes

- working: replan handoff is DC19 / RD5 / DD5. Records updated. Shipped `ret(F)` code stays until a later build. Next sibling should follow the no-cell Meet exit.
- working: `start-building` set Active after the approved replan. No new milestone. Prompt `mark-completed`. Confirm the parked assumptions below when closing.

User away from the start of the build. Choices taken without asking; confirm on return.

- working: build under `continue: auto`, M1 to M8 in order; commit at each checkpoint (CONV7).
- working: deletions are only proposed in `artifacts/` (CONV8); no tracked code is removed.
- working: open points of the scheme (section 7: return cell, synthetic instructions, aggregate arguments, global-init function) are settled in M2/M3 by the recommended option and recorded in `spec-design-choices.md` by the parent.

## M2 assumed answers (confirm on return)
- working: Spec API follows `artifacts/engine-interface-scheme.md` (stateless Spec[F], optional capabilities via type assert, non-generic Runner face).
- working: value-path spike on a small synthetic workload plus a bit-set stand-in; bias to concrete types on a close result (DC12); record winner in engine-baseline.md.
- working: IPA files ported only enough to compile and keep their tests green (DC11); no redesign; retirement stays a proposal only (CONV8).
- working: OD25 fixed by one fact per branch edge (Pair or equivalent); panics become errors.

## M2 outcomes to confirm
- taken: DC12 → concrete fixed-shape values + Spec[F] API (boxed dropped on hot path).
- working: `span analyze` still drives botbot through IntraPAN + CLI edgePair adapter; Spec `Runner` is used in unit/integration tests. Wire the driver to `Runner` when livevars/pointsto move (M4+) or at M8; until then OD25 remains on the old IntraPAN path for unrepaired clients.
- taken: DC11 → IPA files mostly untouched; Spec aliases on span/lerners/cascading only.

## M3 assumed answers (confirm on return)
- working: return cell = the function's own entity id (no reserved range); analyses treat it as an assignable cell, not via IsVariable().
- working: synthetic copy instructions via a small `span/pkg/spir` constructor (with unit test); built in memory, not added to the TU.
- working: aggregate args/returns = field-entity list + per-field copies in the toolkit.
- working: global-init function = ordinary function for the intra runner; IPA sibling runs it before main.

## M3 outcomes to confirm
- taken: DC14 return cell = function entity id; DC15 spir.CopyAssign; DC16 field-by-field aggregates.
- taken: global-init is an ordinary intra function; IPA sibling runs it before main.

## M4 coverage exclusions (confirm on return)
- taken: go-cov also excludes legacy boxed lattice (`pair`, `kvlattice`, `maysets`, `lattice.go`, `factchanged*`, `topbot`), `analysis/util.go`, and `pointsto.go` until those clients are rebuilt — same spirit as DC10 IPA exclusions.
- taken: rewritten `livevars.go` / `botbot.go` listed in `go-cov-new.txt`; `runner_dump` unit-tested.

## M4 e2e mask
- taken: `ir_pipeline*.test` also masks `goto` / `if` label names so label-cleanup renames do not break fact compare (facts unchanged).

## M5 reachdefs performance
- taken: weak stores / shared havoc set `ReachFact.heapBot` instead of updating every escaped location (DC09 sound; avoids OOM on large TUs).

## M7 points-to outcomes (confirm on return)
- taken: Spec `PtsFact` = EntityMap[SmallSet] + `sharedBot` for call havoc (scale; same family as heapBot/sharedBot).
- taken: heap site id = `spir.EntityId(insn.Id())` of allocator IASGN_CALL.
- working: unset function-pointer defaults to Bot until VarQualType/PointerVT.Pointee accessors land; TypeMatchedPts unit-tested for assignment narrowing.
- working: `pointsto_legacy.go` kept for IPA NewAnalysis (CONV8 retire proposal once IPA ports to Spec).
- taken: go-cov no longer excludes `pointsto.go`; listed in go-cov-new.txt.

## M8 outcomes (confirm on return)
- taken: `AnalysisNames()` lists botbot, botbot-bwd, livevars, pointsto, reachingdefs, interval; unknown name lists them.
- taken: human `docs/analysis-quirks.md` + agent `span/pkg/analysis/dev-guide.md`; README index rows for human docs only.
- taken: `make engine-dev-suite` rechecks four Spec analyses on existing xtu; documented in docs/dev-usage.md.
- taken: go-cov excludes `pointsto_legacy.go` (IPA legacy face, DC10 spirit).
