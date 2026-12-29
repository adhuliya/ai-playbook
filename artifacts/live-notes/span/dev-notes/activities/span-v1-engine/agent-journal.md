# Journal

## Created: Complete the analysis engine and four analyses (→ Planning)
- goal: complete the intra engine on SPIR and deliver Points-to, Liveness, Reaching Definitions, and Interval
- from: derived-from `span-v1` (parent M4)
- next: file review, then `approve-plan`

## Approved: engine plan (Planning → Approved)
- 8 milestones (M1-M8); RD1-RD12, DD1-DD10, DC01-DC13; e2e `engine-dev-suite` (M8)
- next: `conventions-ok`, then `start-building`

## Building: build starts (Approved → Active)
- gates passed: `kind` full, `conventions` ok; M1-M8 unchecked; `continue` auto; user away
- next: milestone M1

## Milestone: M1 audit and baselines
- checked: `engine-audit-baseline`; evidence `scripts/run_in_docker.sh make go-cov` (pass)
- artifacts: `engine-review.md` (F1–F31), `engine-baseline.md`; go-cov covers analysis/lattice/clients with DC10 exclusions
- next: milestone M2

## Milestone: M2 Spec, Runner, and botbot
- checked: Spec capabilities, compound product, engine unit cases, `engine-spir-boundary`; evidence `go test ./pkg/analysis/...` and `make test-span` (1032)
- value path: concrete facts + `Spec[F]` API (DC12); CLI still on IntraPAN adapter for botbot (gap parked)
- next: milestone M3

## Milestone: M3 fact containers and call protocol
- checked: EntityMap/small-set/bit cases, toolkit cases, call-protocol forward/backward/recursion; evidence `go test ./pkg/analysis/...` and lattice benches
- settled: DC14 return cell = function id; DC15 `spir.CopyAssign`; DC16 field copies for aggregates
- next: milestone M4 (Liveness)

## Milestone: M4 Liveness
- checked: `intra-liveness`, `liveness-programs`, `liveness-dev-suite`; evidence `make test`, `dev-suite`, `go-cov GO_COV_GATE=1`
- Spec livevars + BitSet; CLI Runner for botbot/livevars; e2e label mask; DC17 cov exclusions
- next: milestone M5 (Reaching definitions)

## Milestone: M5 Reaching definitions
- checked: `intra-reachdefs`, `reachdefs-programs`, `reachdefs-dev-suite`; evidence `make test`, `dev-suite`, `go-cov GO_COV_GATE=1`
- heapBot for weak stores (DC18); interval remains unimplemented in e2e
- next: milestone M6 (Interval)

## Milestone: M6 Interval
- checked: intra-interval, widening, branch-refine, programs, interval-dev-suite; evidence make test/dev-suite/go-cov
- compact Range + sharedBot; coverage tests cleared the new-file gate
- next: milestone M7 (Points-to)

## Milestone: M7 Points-to
- checked: intra-pointsto, pointsto-programs, pointsto-dev-suite; evidence make test, go-cov GO_COV_GATE=1, three-bench digests
- Spec PtsFact + SmallSet + sharedBot; legacy Analysis kept in pointsto_legacy.go for IPA; e2e CHECK Pts{
- next: milestone M8 (driver names, docs, final check)

## Milestone: M8 driver, docs, and final check
- checked: registry-names, analyze-analysis-names, coverage-target-met, engine-dev-suite; evidence make test, go-cov, engine-dev-suite, hygiene
- AnalysisNames + quirks + analysis/dev-guide; make engine-dev-suite; pointsto_legacy excluded from go-cov
- next: prompt mark-completed

## Replan: call-site exit and return protocol (Active → Planning)
- why: user `replan-work` after return-cell, synthetic-bind, and Meet-then-drop discussion
- old status Active; M1–M8 remain checked; engineering stopped
- next: grill open branches, then rewrite RD/DD/DC and file review

## Replan: intended call exit without a return cell
- records: RD5, DD5, DC19 (replaces DC14), scheme artifact, plan outline; M1–M8 stay checked
- choice: handoff only; no new milestone; shipped code unchanged; keep engine Meet
- next: file review, then `approve-plan`

## Approved: call-exit replan (Planning → Approved)
- 8 milestones remain checked (M1–M8); RD5 and DC19 are the handoff change; no new milestone
- next: `start-building` (conventions already ok)

## Building: resume after call-exit replan (Approved → Active)
- gates passed: `kind` full, status `Approved`, `conventions` ok; M1–M8 already checked; no new milestone
- e2e `engine-dev-suite` already passed at M8; product code unchanged; DC19 stays a handoff
- next: prompt `mark-completed`

## Complete: intra engine and four analyses (Active → Complete)
- shipped: Spec runner, compact values, toolkit, call protocol tests, and intra `botbot`, `livevars`, `reachingdefs`, `interval`, `pointsto`
- paths: `span/pkg/analysis`, `span/pkg/analysis/lattice`, `span/pkg/clients`, `span/pkg/spir/copy_assign.go`, `scripts/engine-dev-suite.sh`, `docs/analysis-engine.md`, `docs/analysis-quirks.md`
- evidence: `scripts/run_in_docker.sh make engine-dev-suite` exit 0; three benches, four analyses, two equal dump digests each
- decisions: concrete Spec values; sound intra stub; intended call exit Meets per-return assignments and drops callee locals afterward; engine Meet stays
- gaps: IPA still legacy; shipped lowering may still write `ret(F)`; `create-guide` still owed; retirement of legacy files waits for the user
