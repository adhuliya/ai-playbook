# Design

## Current Design

Baseline: purged collecting semantics (dynamic strong liveness). Proof device: static `b`-restricted runs, one forward induction (step lemma), dynamic purge as corollary. Per-variable top `T_x` keeps monotonicity. Intraprocedural only. A purged guard variable gets the view `{s}`.

## Decisions

### DD1: Purged collecting semantics as baseline
- cites: DC1, DC13
Baseline is the dynamic strong-liveness purge of standard runs, with partial maps (`*`). Runs include prefixes. The explicit unreachable element sits in the abstract domain, not in the baseline, and stays distinct from the all-purged fact. In `fbproof.tex` the paper's `d=top` tests in `algo:sv.pta` and `algo:sv.ia` read `d=unreachable`.

### DD2: Proof via static restricted runs
- cites: DC2, DC5
Prove against static `b`-restricted runs; derive the dynamic purge as a corollary. A local argument (guards in F4, step lemma) replaces the instrumented Theta.

### DD3: Dead assignment as a view
- cites: DC3, DC4, DC16, DC17
A dead assignment is an `x=x` node viewed as `x=T`. No `filter`, no no-op. `x=x` follows every variable a statement reads and does not assign (precision only). `x=T` has semantics `sigma[x -> star]` on states with stars. `eq:spanFF` stays; the two-stage sketch is removed.

### DD4: Liveness policy assumptions (flagged)
- cites: DC7, DC9, DC14, DC15
`use(v)` components are pure gens with strong kills kept; stores always use the pointer. `assume(e)` generalizes `assume(v)`; address-taken variables count in `x=*y` liveness. The LV policy passes the empty view and `{s}` through, and rejects constant views of plain assignments, which step lemma (a) needs. A forward policy returns its view or `{s}`; `eq:policy.sound` is not used.

### DD5: Intraprocedural scope and state assumptions
- cites: DC10, DC14
Intraprocedural only. Relational-domain lifting is deferred. `Init` and runs produce only addresses of variables in AT. Reachable states never dereference null or a non-address.

### DD6: Overview, notation, and assumptions structure
- cites: DC11
`sec:fb.overview` explains the proof terms first and cites every main result once. One notation block defines each symbol at or before first use. One standing-assumptions list marks the choices to confirm.

### DD7: View of a purged guard variable
- cites: DC19
When the guard variable of a points-to view is purged, the view is `{s}`. The empty view occurs only on the unreachable element (F4). Monotonicity for purged guards follows by dominance.

### DD8: Solution boundary and termination
- cites: DC18
`b^OUT` is empty at nodes without successors. `thm:fb.termination` assumes only monotonicity, descending-chain finiteness, finite CFG and `Var`, and terminating generators and policies. Widening placement is a stated assumption.

## Test Plan

- TC1 (RD1): build clean; read-through log for the semantics definition
- TC2 (RD2): build clean; read-through log for the step lemma and soundness theorem
- TC3 (RD3): build clean; read-through log for monotonicity incl. dead-view case
- TC4 (RD4): build clean; read-through log for termination and widening soundness
- TC5 (RD5): build clean; points-to example and CP/interval checklist present; read-through log
- TC6 (RD6): assumptions list check: each assumption a proof uses is in the list; flagged items marked to confirm
- TC7 (RD7): notation table check: each symbol's first use is at or after its definition line
- TC8 (RD8): overview citation check: every `thm:fb.*`, `lem:fb.*`, `cor:fb.*` label appears in the overview via `\cref`, or is listed as omitted on purpose; no undefined term
- TC9 (RD9): consistency report: one row per hypothesis (F1-F6, S1-S3, `eq:sv.*`, `eq:policy.*`, assumptions) with the lines that use it

## Traceability

| RD | TC | Cases | Paths |
|---|---|---|---|
| RD1 | TC1 | build clean (done by M1); read-through (done by M2) | `fbproof.tex` |
| RD2 | TC2 | build clean (done by M1); read-through (done by M2) | `fbproof.tex` |
| RD3 | TC3 | build clean (done by M1); read-through (done by M2) | `fbproof.tex` |
| RD4 | TC4 | build clean (done by M1); read-through (done by M2) | `fbproof.tex` |
| RD5 | TC5 | build clean (done by M1); read-through (done by M2) | `fbproof.tex` |
| RD6 | TC6 | assumptions list check (done by M2) | `fbproof.tex` `sec:fb.assumptions` |
| RD7 | TC7 | notation table check (done by M2) | `fbproof.tex` `sec:fb.notation` |
| RD8 | TC8 | overview citation check (done by M2) | `fbproof.tex` `sec:fb.overview` |
| RD9 | TC9 | consistency report (done by M2) | `artifacts/consistency-report.md` |
