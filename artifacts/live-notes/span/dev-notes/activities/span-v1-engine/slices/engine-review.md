# Engine review (M1 audit)

Read-only review of `span/pkg/analysis`, `span/pkg/analysis/lattice`, `span/pkg/clients`. Decisions keyed to the new design: stateless `Spec`, `EntityMap` values, call-site protocol (split / bind / overlay / drop), per-edge facts (`EdgeTransfer`). Baseline: `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."` → analysis ok, lattice ok, clients `[no test files]`.

## `span/pkg/analysis/analyze.go` (IntraPAN)

- **F1** where: `analyze.go:447` (`propagateFactsForward`)
  - what: On a two-successor block (`FalseSucc() != nil`), asserts OUT is `*lattice.Pair` (true/false edge facts). No client emits that shape; OUT is a single lattice. Panic: `Out fact is not a lattice pair`. Documented as OD25 in `docs/spir-quirks.md`.
  - severity: bug
  - decision: **rewrite** — runner builds per-edge pair via optional `EdgeTransfer` (scheme §4); client never wraps OUT itself.
  - repro (minimal): any function with a conditional branch, e.g.
    ```c
    int main(int argc) { if (argc) return 1; return 0; }
    ```
    or `test/programs/ptr/global_ptr_deref.c` (`if (argc)`). Smoke lit `botbot_smoke.analyze.c` has no branch, so it stays green.

- **F2** where: `analyze.go:423-436` (`SetPredBBOutFact`)
  - what: When `SuccCount() > 1`, casts the *new* `val` to `*lattice.Pair` and mutates it. Should update the existing OUT pair (`inout.L2()`). Same edge-pair contract as F1; would panic or corrupt if that path ran.
  - severity: bug
  - decision: **rewrite** with the new per-edge storage.

- **F3** where: `analysis.go:47-66` (`Analysis`), `analysis.go:87-91` (`SetGraph` on `AnalysisClientBase`)
  - what: Spec owns worklist and graph (`AnalysisClientBase`). Blocks compound specs and shared traversal (scheme §2).
  - severity: design
  - decision: **rewrite** — replace with stateless `Spec[F]`; runner owns graph, worklist, fact maps (DD2).

- **F4** where: `analyze.go:255-258` + default `AnalyzeCallStub`
  - what: Intra path calls `AnalyzeCallStub` when `!skipCallsKnob`. Default stub is identity (`analysis.go:148-151`).
  - severity: unsound (for may analyses that do not override)
  - decision: **rewrite** — default call handler is the sound stub (havoc shared, unknown result); see F10–F11.

- **F5** where: `analyze.go:266-268`
  - what: Breaks BB insn walk on first `NoChange`. Safe only if transfer is monotonic and prior OUT was already fixed; fragile for new specs.
  - severity: design
  - decision: **defer** — keep as optimization only after transfer contract is fixed; measure in M2.

- **F6** where: `analyze.go:95-123` (`initialize`)
  - what: Always allocates BB IN/OUT pairs; optional per-insn map. Aligns with scheme "one fact per block boundary; insn on demand".
  - severity: design
  - decision: **reuse** pattern (boundary storage); drop boxed `lattice.Pair` wrapper when values change (M2/M3).

## `span/pkg/analysis/analysis.go`

- **F7** where: `analysis.go:47-66` (`Analysis` interface)
  - what: Stateful client: `WorkList`, `SetInstanceId`, boxed `lattice.Pair`, `AnalyzeBB`/`AnalyzeInsn`/`AnalyzeCallStub`.
  - severity: design
  - decision: **rewrite** → `Spec[F]` + optional capabilities (`EdgeTransfer`, `Widener`, `FrameOps`, …). Keep a non-generic `Runner` face for the registry.

- **F8** where: `analysis.go:129-135` (`BoundaryFact` default)
  - what: Default `(Bot, Top)` TopBot pair; clients override. Fine for smoke; not a general boundary.
  - severity: design
  - decision: **port-only** into botbot Spec; other analyses define their own `Boundary`.

## `span/pkg/analysis/run_intra.go`

- **F9** where: `run_intra.go:63-107` (`RunIntraTU`)
  - what: Walks `DefinedFunctions()`, `EnsureCFG`, builds IntraPAN per function. Good driver shape for the new runner.
  - severity: design
  - decision: **reuse** as the TU loop skeleton; swap IntraPAN for new runner. Skip graph-only / no-body via `HasBody` (already).

## `span/pkg/analysis/run_ipa.go`

- **F10** where: `run_ipa.go:291-308` (`makeCalleeBoundary`)
  - what: Seeds callee entry/exit with the **whole** caller call-site fact (`cloneLat(callInOut.L1())` forward). No shared/private split; caller locals enter the callee. Violates call-site protocol (scheme §5).
  - severity: unsound
  - decision: **port-only** now (DC11: compile + keep tests); **rewrite** in the IPA sibling on split / synthetic binds / overlay.

- **F11** where: `run_ipa.go:311-333` (`applySummary`)
  - what: After call, OUT ← entire callee exit summary (forward); no `Frame(caller) overlay Shared(callee)`. Caller frame lost; callee privates leak into caller fact.
  - severity: unsound
  - decision: **port-only** (DC11); **rewrite** with protocol epilogue.

- **F12** where: `run_ipa.go:65-137` (`RunInterTU`) + `ipaBoundClient`
  - what: Working k-limiting call-string driver over IntraPAN. Useful structure; bound to old `Analysis`.
  - severity: design
  - decision: **port-only** to new Spec (DC11); redesign contexts in next sibling.

## `span/pkg/analysis/callstrings.go`

- **F13** where: `CallString`, `Extend`, `EmptyCallString`
  - what: Fixed array k≤4; Extend drops oldest. Used by `run_ipa.go`.
  - severity: design
  - decision: **reuse** / **port-only** with IPA. `CallStringsInfo` and stack-based `CreateCallString` look unused by the current IPA path → **retire-proposed** (CONV8; list only).

## `span/pkg/analysis/ipa.go`

- **F14** where: `InterPA` / `InterPACtx`
  - what: Sketch interfaces; no implementers tied to `RunInterTU`.
  - severity: design
  - decision: **retire-proposed** once Spec + call protocol land; or absorb into context method sibling. Do not delete in M1.

## `span/pkg/analysis/span.go`, `lerners.go`, `cascading.go`

- **F15** where: `SpanAnalysis`, `LernersAnalysis`, `CascadingATPair`
  - what: Capability sketches over old `Analysis`. Scheme §2 maps them to `StmtView` / `StmtGraph` / `Rewrite` over `Spec[F]`. No implementers.
  - severity: design
  - decision: **rewrite** signatures onto `Spec[F]` when compound work starts; keep files (DC10 exclude). M3 proves with a test-only product Spec.

## `span/pkg/analysis/util.go`

- **F16** where: `StmtView` helper
  - what: Builds view insns (`AssignI`, `IfI`, …) for SPAN-style expansion. Useful for `StmtView` capability.
  - severity: design
  - decision: **reuse** / port after Spec rewrite; incomplete `DeadAssignView` / self-assign (FIXME).

## `span/pkg/analysis/fact_dump.go`

- **F17** where: `WriteFactDump`, `IntraTUResultFromIPA`
  - what: Dump format consumed by lit FileCheck. Tied to `IntraTUResult` / `lattice.Pair` stringers.
  - severity: design
  - decision: **port-only** dump API when fact types change; keep FileCheck surface stable for lit tests that stay green.

## `span/pkg/analysis/lattice`

- **F18** where: `lattice.go` boxed `Lattice` / `ConstLattice` / `ChainedLattice` / `ScopedLattice`
  - what: Interface boxing and chained parents conflict with compact `EntityMap` values (scheme §3, DC13).
  - severity: perf / design
  - decision: **rewrite** value path (M2 spike). Keep Meet/Equal vocabulary (Top = precise, Bot = approximate).

- **F19** where: `factid.go`
  - what: Packed FactId (analysis / entity / point / version). Tests in `factid_test.go`.
  - severity: design
  - decision: **reuse** (DC13). Useful for dump keys and versioning even with new containers.

- **F20** where: `range.go` (+ `range_test.go`)
  - what: Typed range arithmetic (meet/join/widen, int/float encodings). Matches interval plan (two 64-bit words).
  - severity: design
  - decision: **reuse** arithmetic; wrap as value type inside `EntityMap[Range]` (not boxed `*RangeLattice` on the hot path). Widen-without-narrowing already present for loops (DC08).

- **F21** where: `topbot.go`
  - what: Const Top/Bot for botbot smoke.
  - severity: design
  - decision: **reuse** for botbot Spec.

- **F22** where: `pair.go`
  - what: IN/OUT (and misused as true/false edge) pair of boxed lattices. Double duty caused F1.
  - severity: design
  - decision: **rewrite** — runner holds IN/OUT and optional edge pair separately; no client-facing Pair of lattices.

- **F23** where: `kvlattice.go` (`EntityIdMapKVLattice`)
  - what: Map-backed entity→ConstLattice with parent chain, strong/weak `Set`. Used by pointsto. Allocation-heavy; no small-size / COW path.
  - severity: perf / design
  - decision: **rewrite** → `EntityMap[V]` (scheme §3). Port strong/weak update semantics.

- **F24** where: `maysets.go` / `mayset_helpers.go`
  - what: May-set of EntityIds (union meet). Used as pointee sets.
  - severity: design
  - decision: **reuse** idea; **rewrite** representation to inline ≤3 pointees + spill (scheme §3 points-to). Keep helpers' semantics as reference.

- **F25** where: `factchanged.go`
  - what: Change flags including TrueOut/FalseOut and Nop* variants. Over-rich for new runner.
  - severity: design
  - decision: **rewrite** to a small changed bool (or IN/OUT/edge bits) on the Spec contract; **retire-proposed** Nop* complexity unless measured useful.

## `span/pkg/clients`

### `botbot.go`

- **F26** where: forward/backward BotBot
  - what: Identity transfer of Bot; smoke client. Triggers F1 on any branch BB.
  - severity: bug (via F1) / design
  - decision: **rewrite** as first Spec smoke (M2); keep name `botbot` in registry. Lit `botbot_smoke` must stay green (straight-line only today).

### `livevars.go`

- **F27** where: `LiveVarsAn` transfer + `LiveVarsSet`
  - what: Backward strong live; EidSet lattice; assign kill/gen; call stub adds args+globals, kills call lhs. Transfer logic is a usable starting point.
  - severity: design
  - decision: **reuse** transfer rules as seed for M4 liveness Spec; **rewrite** fact to bitset / compact set (scheme §3). Call stub closer to sound than pointsto but still not the full protocol.

### `pointsto.go`

- **F28** where: `AnalyzeCallStub` (`pointsto.go:98-110`)
  - what: **Identity call stub**: copies IN→OUT; only clears lhs of `IASGN_CALL`. Does not havoc globals, escaped locals, or heap. Callee stores through pointers are invisible → **unsound** may-points-to under intra (and under IPA until summary overlay is fixed).
  - severity: unsound
  - decision: **rewrite** stub to scheme sound stub (havoc shared; unknown result). Transfer for `&` / `*` / member is a **reuse** seed for M7.

- **F29** where: KV + MaySet path
  - what: Flow-sensitive may pts via `EntityIdMapKVLattice`. Field-aware via member eids.
  - severity: perf / design
  - decision: **port-only** transfer ideas; **rewrite** storage to `EntityMap[PtsSet]`.

### `registry.go`

- **F30** where: `NewAnalysis`
  - what: Names `botbot|livevars|pointsto`; stubs `reachingdefs|interval` as not implemented.
  - severity: design
  - decision: **reuse** name map; wire to `NewRunner[F](Spec)` when Spec lands (M8 driver names).

- **F31** where: `span/pkg/clients` (package)
  - what: No `*_test.go` in clients. Coverage relies on `run_intra_test` / `run_ipa_test` and lit.
  - severity: test-gap
  - decision: **defer** unit tests to each analysis milestone (CONV2); add Spec-level tests beside Specs.

## Tests that must stay green (later port)

| Test | Exercises | Keep green |
|---|---|---|
| `run_intra_test.go` `TestRunIntraTU_BotBot` | Intra + botbot + dump on `NewSmokeAnalyzeTU` (no branch) | yes |
| `run_intra_test.go` / `run_ipa_test.go` livevars+pointsto | Intra and IPA k=2 on smoke TU | yes (port with DC11) |
| `lattice/factid_test.go`, `range_test.go` | FactId packing; range ops | yes |
| `span/test/analyze/botbot_smoke.analyze.c` | CLI botbot intra BB dump; helper+main; **no two-succ BB** | yes |
| `span/test/analyze/livevars_intra.analyze.c` | livevars intra dump `Live{` | yes |
| `span/test/analyze/pointsto_intra.analyze.c` | pointsto intra on `&x`/`*p` | yes |
| `span/test/analyze/waveA_inter.analyze.c` | livevars+pointsto `--mode=inter --k=2` | yes until IPA rewrite; then update expectations |

Gap: no lit/unit case with a branch under botbot (would hit F1). Add when EdgeTransfer lands. No clients package unit tests (F31).

## Deletion candidates (PROPOSAL only — CONV8; do not delete)

- `CallStringsInfo` / unused stack ctor path in `callstrings.go` if IPA keeps only `CallString`+`Extend`.
- `ipa.go` `InterPA`/`InterPACtx` once Spec+protocol replace them.
- Boxed `ChainedLattice` / parent-KV path after `EntityMap` COW exists.
- `FactChanged` Nop* enum values if unused by new Spec.
- `util.go` incomplete `DeadAssignView` branch if SPAN views are redesigned.
- Do **not** delete `run_ipa.go` / `callstrings.go` / `span.go` / `lerners.go` / `cascading.go` without user OK (CONV9/DC11).

## Inputs for later milestones

### M2 (Spec + runner + botbot + value spike)

- Reuse: `FactId`, TopBot, `RunIntraTU` loop, `WriteFactDump` shape, `NewSmokeAnalyzeTU`, botbot transfer idea.
- Replace: `Analysis` stateful methods; boxed OUT-as-edge-`Pair` (fix F1 with `EdgeTransfer`).
- Spike inputs: botbot + bitset liveness meet/equal/copy vs generics vs concrete 64-bit shapes; compare allocs to M1 baseline numbers (sibling baseline job).

### M3 (EntityMap + toolkit + call-site protocol, test-only driver)

- SPIR APIs the call lowering needs (already present; small accessor OK under CONV9):
  - `tu.CallSiteArgs(site CallSiteId) []EntityId` — actual args at site (`tu_query.go`).
  - `fun.ParamIds() []EntityId` — formals for `pi := ai` binds (`TU.go`).
  - `fun.HasBody() bool` — skip decls / enter only definitions (`tu_query.go`).
  - Return operand: `insn.IsReturn()`; value is first-half expr (`GetFirstHalfExpr()` / `GetOperands()` e1); lower to `ret(F) := o`.
  - Global init: `tu.GlobalInitFuncId()`; name quirk `f:00_glbl_init:…` (`docs/spir-quirks.md` N16); has body; analyze before `main` for shared entry (scheme §7.4). `MainFuncIdSafe()` for entry.
  - `EntityStack` kept for call-string stacks (`callstrings.go`); do not remove.
  - CFG: `EnsureCFG` / `EnsureFuncCFG`; skip graph-only bodies without `insns` where editor rules say so (OD23); engine should prefer linear `insns`.
  - Assign ctor for synthetics: `spir.AssignI(lhs, rhs)` exists; decide engine-side lightweight stmt vs SPIR ctor (scheme open point §7.2).
- Reuse transfer seeds: livevars kill/gen; pointsto `evalPTS` / `weakStore`.
- Prove compound: product of two small Specs (lock-step) as test-only.

### M4–M7 (per-analysis slices)

- M4 liveness: port `LiveVarsAn` rules; bitset fact; backward; call protocol backward form.
- M5 reaching defs: new Spec; no points-to read (DC09).
- M6 interval: reuse `range.go` arithmetic; `Widener`; optional `EdgeTransfer` for branch refinement.
- M7 points-to: port transfer; sound stub; heap alloc sites + array summary (user choice); fn-ptr as regular ptr by type match.

### IPA sibling (after this activity)

- Replace F10/F11 with protocol; keep k-limiting `CallString` until value contexts land.
- Escaped-local recursion summary (scheme §6) needs toolkit SCC over direct calls.

### Coverage / gates (for baseline sibling; not this job)

- DC10: measure `analysis` + `lattice` + `clients`; exclude `run_ipa.go`, `callstrings.go`, `span.go`, `lerners.go`, `cascading.go`.
