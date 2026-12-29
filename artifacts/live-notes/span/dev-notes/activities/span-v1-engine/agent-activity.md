# Complete the analysis engine and four analyses

| Key | Value |
|---|---|
| status | Complete |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | span-v1-engine |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | |

# Goal

Give SPAN one general, fast analysis interface and an intra engine on SPIR, with a call-site scheme ready for the interprocedural engine, and deliver four analyses on it, one at a time as full slices: Liveness, Reaching Definitions, Interval, and Points-to (with heap objects, arrays, and function pointers). `botbot` is repaired as the engine's smoke analysis. Values are compact, calls are sound, results are deterministic, and the analyses run on the dev suite. Tests are strong and coverage meets its gates.

# Scope

In: audit and baselines; the stateless spec interface with optional capabilities (it may replace the current `Analysis` interface) and the runner; `botbot`; compact fact containers and values; the call-site protocol and its toolkit, tested with a test-only driver; the four analyses; the analysis names in `span analyze`; a dev-suite analyze stage; human and agent docs. Out: call strings, value contexts, and the interprocedural runner (next sibling; its files are ported only to compile, DC11); the SPAN, Lerner, and cascading approaches (their interfaces are specified here, not built); `span link` and `linker.go`; `slang`; the SPIR package except a small accessor with a test.

This sibling is layer D of SPAN v1 (parent milestone M4). SPIR is Complete. The next sibling, `span-v1-contexts`, adds call strings and value contexts on the call-site protocol built here.

# Background and Special Notes

- Parent: `span-v1` (M4 maps to this activity). Next sibling: `span-v1-contexts`.
- Shipped: Spec runner, compact values, toolkit, four intra analyses, registry names, and `make engine-dev-suite`. Intra calls use the sound stub. The IPA path is still the legacy port.
- Handoff for the next sibling: implement the call exit in DD5 and DC19. Do not treat the shipped `ret(F)` lowering as that handoff.
- Read `docs/spir-quirks.md`, `docs/analysis-quirks.md`, and `span/pkg/analysis/dev-guide.md` before a later engine edit.
- Evidence: `scripts/run_in_docker.sh make test`, `make engine-dev-suite`, `make go-cov GO_COV_GATE=1`, and `scripts/check_repo_hygiene.sh`. Dev suite xtu: `401.bzip2`, `456.hmmer`, `458.sjeng`.
- `test/e2e/multi_file_cross_call.test` stays XFAIL. Linker defects stay with the user.
- Unrelated user edits `docs/xtu.md` and `misc/notes.txt` stay untouched.
- `artifacts/guide-for-users.md` is missing.

# Current Design

See `spec-design.md`.

# Current Plan

M1 through M8 are done. The intra engine and the four analyses are shipped. The call-exit replan updated the handoff only. A later fix uses `resume-work`, then the execution gate, then `mark-completed`. The next sibling implements the intended call exit.

# Milestones

- [x] M1: Audit the engine and record baselines
  Review `span/pkg/analysis`, `analysis/lattice`, and `span/pkg/clients`, write `artifacts/engine-review.md` with every finding and its decision, extend `make go-cov` to the engine packages with the DC10 exclusions, and record coverage and the existing analyses' facts, times, and allocations on the dev suite. Touches `span/pkg/analysis` and `span/pkg/clients` (read only), `scripts/`, `Makefile`, and `artifacts/`.
  - reads: RD1, RD11, RD12, DD1, DD9, DD10
  - tests:
    - integration: `engine-audit-baseline`: `make go-cov` reports the engine packages, and `engine-review.md` and the baseline numbers exist
  - evidence:
    - `scripts/run_in_docker.sh make go-cov`
- [x] M2: The spec interface, the runner, and botbot
  Write the OD25 reproduction first. Define the stateless spec and its optional capabilities, rebuild the runner on it (one fact per branch edge, widening at loop heads, determinism, errors in place of panics, graph-only bodies skipped, per-instruction facts on demand), and repair `botbot` forward and backward on it. Run the value-path spike (generics, concrete fixed shapes, boxed; bias to concrete, DC12) and record the choice. Port the interprocedural files to compile (DC11). Touches `span/pkg/analysis`, `span/pkg/clients`, and `span/test/analyze`.
  - reads: RD2, RD3, DD1, DD2, DD3, DD10
  - tests:
    - unit: `spec-capabilities`: the runner finds each optional capability; `compound-product-spec`: a test-only compound of two small specs runs in lock step
    - unit engine: `botbot-two-successor`, `edge-fact-pair`, `fixed-point-idempotent`, `deterministic-facts`, `widening-terminates`, `graph-only-body-skipped`, `backward-fixed-point`, `insn-fact-on-demand`
    - integration engine to SPIR: `engine-spir-boundary`: `botbot` forward and backward reach a fixed point on every corpus program
    - extend `span/test/analyze/botbot_smoke.analyze.c` with a two-successor program
  - evidence:
    - `cd span && go test ./pkg/analysis/...`
    - `scripts/run_in_docker.sh make test-span`
- [x] M3: Fact containers, the toolkit, and the call-site protocol
  Build `EntityMap`, the small-set and bit forms, and their benchmarks. Build the toolkit: escaped locations, the shared and private partition, summary locals of recursive functions, the functions that match a function type, the havoc set, and the lowering of a call and a return into synthetic assignments with the return cell. Implement the protocol (split, bind, overlay, drop) and the havoc stub, and test it with a test-only context-insensitive driver, forward and backward, with recursion. Settle the open points of the scheme (section 7). Touches `span/pkg/analysis`, `analysis/lattice`, and possibly a small accessor in `span/pkg/spir`.
  - reads: RD4, RD5, DD1, DD4, DD5, DD10
  - tests:
    - unit values: `entity-map-default`, `entity-map-cow`, `small-set-spill`, `entity-map-restrict-overlay`
    - benchmark: `value-benchmarks`: results recorded in `artifacts/engine-baseline.md`
    - unit toolkit: `escaped-locations`, `shared-private-partition`, `recursion-summary-locals`, `type-matched-functions`, `call-havoc-set`, `call-lowering`
    - integration toolkit to SPIR: `toolkit-spir-boundary`: answers on corpus TUs equal hand-written expectations
    - integration call protocol: `call-protocol-forward`, `call-protocol-backward`, `call-protocol-recursion`
  - evidence:
    - `cd span && go test ./pkg/analysis/...`
    - `cd span && go test -bench . ./pkg/analysis/lattice/...`
- [x] M4: Liveness, the first full slice
  Rebuild the backward live-variables client on the new interface with the compact bit value, fields, arrays, the escaped-variable rule, and the sound stub. Add the dev-suite analyze stage and run Liveness on the three benchmarks; record time and allocations; meet the coverage gate for its files; write its doc section. Touches `span/pkg/clients`, `span/test/analyze`, `scripts/`, and `docs/`.
  - reads: RD6, RD11, RD12, DD6, DD7, DD9
  - tests:
    - unit: `intra-liveness`: straight line, branch, loop, struct field, array element, escaped variable across a call
    - integration: `liveness-programs`: expected facts on small corpus programs through `span analyze`
    - integration: `liveness-dev-suite`: fixed point on every function of the three benchmarks, two runs equal
  - evidence:
    - `scripts/run_in_docker.sh make test dev-suite go-cov GO_COV_GATE=1`
- [x] M5: Reaching definitions
  Add the forward may-analysis, with its small-set value, client, registry entry, and tests, as a full slice (dev-suite stage, gate, doc section). Touches `span/pkg/clients`, `span/pkg/analysis/lattice`, `span/test/analyze`, `scripts/`, and `docs/`.
  - reads: RD7, RD11, RD12, DD6, DD7, DD9
  - tests:
    - unit: `intra-reachdefs`: strong kill, weak store, branch merge, loop, call result, parameter at entry
    - integration: `reachdefs-programs`: expected facts on small corpus programs
    - integration: `reachdefs-dev-suite`: fixed point on the three benchmarks, two runs equal
  - evidence:
    - `scripts/run_in_docker.sh make test dev-suite go-cov GO_COV_GATE=1`
- [x] M6: Interval
  Add the integer interval client with the two-word range value, widening at loop heads, and per-edge branch refinement, as a full slice. Touches `span/pkg/clients`, `span/pkg/analysis/lattice`, `span/test/analyze`, `scripts/`, and `docs/`.
  - reads: RD8, RD11, RD12, DD6, DD7, DD9
  - tests:
    - unit: `intra-interval`: constants, arithmetic, overflow by type, calls
    - unit: `interval-widening`: loops terminate; `interval-branch-refine`: both edges of `<`, `<=`, `==`, `!=`
    - integration: `interval-programs`: expected facts on small corpus programs
    - integration: `interval-dev-suite`: fixed point on the three benchmarks, two runs equal
  - evidence:
    - `scripts/run_in_docker.sh make test dev-suite go-cov GO_COV_GATE=1`
- [x] M7: Points-to
  Rebuild the flow-sensitive points-to client with the compact pointee set, heap objects per allocation site, array summaries, function pointers as regular pointers, and the sound stub, as a full slice. Touches `span/pkg/clients`, `span/pkg/analysis/lattice`, `span/test/analyze`, `scripts/`, and `docs/`.
  - reads: RD9, RD11, RD12, DD6, DD7, DD9
  - tests:
    - unit: `intra-pointsto`: address and copy, load and store, fields, allocation sites, array summary, function pointer type set, weak and strong update, call stub
    - integration: `pointsto-programs`: expected facts on small corpus programs
    - integration: `pointsto-dev-suite`: fixed point on the three benchmarks, two runs equal
  - evidence:
    - `scripts/run_in_docker.sh make test dev-suite go-cov GO_COV_GATE=1`
- [x] M8: Driver names, docs, and the final check
  Register all analysis names with a clear error for an unknown name, write `docs/analysis-engine.md` (README index entry), the agent dev-guide and the quirks catalog, finish `engine-baseline.md`, and run the combined check. Touches `span/pkg/clients`, `span/pkg/cmdline`, `scripts/`, `docs/`, and `README.md` (index row only).
  - reads: RD10, RD11, RD12, DD8, DD9
  - tests:
    - unit registry: `registry-names`: the name list and the unknown-name error
    - integration: `analyze-analysis-names`: each analysis name runs through `span analyze`
    - integration: `coverage-target-met`: suite green at the gates (new files 90%, other existing files 80%)
    - e2e: `engine-dev-suite`: all four analyses run on the three dev benchmarks, every function reaches a fixed point, two runs give equal facts
  - evidence:
    - `scripts/run_in_docker.sh make test dev-suite go-cov GO_COV_GATE=1`
    - `scripts/check_repo_hygiene.sh`

# Next Steps

1. `resume-work` (Complete path) for a later fix, then `mark-completed`. Missing `artifacts/guide-for-users.md`: run `create-guide`.
2. Minor-fix runway. Read first: `docs/analysis-quirks.md`, `docs/spir-quirks.md`, and `span/pkg/analysis/dev-guide.md`. Fastest checks, in the container: `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."`. Full gate: `scripts/run_in_docker.sh make test engine-dev-suite go-cov GO_COV_GATE=1`, then `scripts/check_repo_hygiene.sh`. Safest first edit targets: docs and quirk entries, then a client Transfer case in `span/pkg/clients`, then `span/pkg/analysis` runner or toolkit.
3. Left open on purpose: the next sibling implements the intended call exit; intra `span analyze` stays on the sound stub; `pointsto_legacy.go`, the IPA files, and the leftover boxed lattice stay until the user approves a retirement.
