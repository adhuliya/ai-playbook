# Goal

Rigorous, simple proof that forward-backward SPAN (forward analyses paired with strong liveness) is sound, monotone and terminating, against a well-defined purged collecting semantics. Worked pair: points-to + strong liveness; CP/intervals via a checklist.

# Scope

Appendix section `fbproof.tex` (`sec:fb-proof`), hooked in `main.tex` after Proofs; pointer in `proof.tex`. Intraprocedural; roots `assume`/`use`; no faults. Supersedes the two-stage sketch (`sec:fb-proof-outline`).

# Background and Special Notes

- See `spec-req-def.md`, `spec-design-choices.md`, `artifacts/span-facts-excerpt.md` (REF1).
- Dead assignment = view `x=T` via inserted `x=x` nodes (old `filter(x)` retired).

# Current Plan

Draft `fbproof.tex` (done, builds clean, 0 undefined refs). User reviews; revise lemmas and assumptions.

# Milestones

- [x] M1: Draft appendix `fbproof.tex`
  Writes the proof appendix and hooks it into `main.tex` and `proof.tex`.
  - reads: RD1, RD2, RD3, RD4, RD5, RD6
  - tests:
    - build: `fbproof.tex` compiles with 0 undefined refs
  - evidence:
    - `make` (log `main.log`)

# Next Steps

1. In progress: verify-plan RU1
2. User reviews appendix; decide flagged assumptions (`spec-design-choices.md` DC6-DC9).
# Notes by user

- Use `x=x` views (`x=T` when dead); `filter(x)` retired; `x=x` only after statements with x in RHS only.
- Define purged collecting semantics (variable removed after last use); all analyses over-approximate it.
- Liveness needs forward analyses for pointees and branch outcomes.
- Unattended: "make your best assumptions"; copy needed facts from writeups.
- Q1 A, Q2 A, Q5 P (partial syntactic erasure), Q7 A, Q9 A, Q10 A, Q11 A, Q8 unanswered.
# Requirements

## Problem: forward-backward proof

No rigorous proof that forward-backward SPAN (forward analysis + strong liveness) is sound, monotone, terminating; existing appendix is a rough two-stage sketch.

- RD1 (must): well-defined purged collecting semantics as baseline, analysis-independent.
- RD2 (must): soundness of forward facts w.r.t. RD1; liveness soundness as corollary.
- RD3 (must): monotonicity of composite flow function incl. dead-view case.
- RD4 (must): termination/MFP; soundness for any solution (widening).
- RD5 (should): worked on points-to; checklist for CP/intervals; example from slides.
- RD6 (must): intuitive, simple; copy used facts into artifacts; explicit assumptions.
The DC entries below are choice history. The current statements are the DD blocks in spec-design.md.
# Design Choices

- DC1: Baseline = dynamic strong-liveness purge of standard runs; partial maps (`*`). Why: user Q6.
- DC2: Prove vs static `b`-restricted runs, derive dynamic as corollary. Why: avoids circularity.
- DC3: Dead assignment = `x=x` node viewed `x=T`; no `filter`, no no-op. Why: no-op not monotone.
- DC4: `eq:spanFF` unchanged; sketch's two stages/S2 removed.
- DC5: Replaced Q11 instrumented Theta with local argument (guards in F4, step lemma).
- DC6 (flag): explicit unreachable element distinct from all-purged fact (Q8 default A).
- DC7 (flag): `use(v)` components are pure gens (strong kills kept); stores always use pointer.
- DC8 (flag): `assume(e)` generalized from `assume(v)`; address-taken vars in `x=*y` liveness.
- DC9 (flag): LV policy rejects constant views of plain assignments; needed for step lemma (a).
- DC10: Intraprocedural only; relational-domain lifting deferred.
# Design

## Current Design

Baseline: purged collecting semantics (dynamic strong liveness). Proof device: static `b`-restricted runs, one forward induction (step lemma), dynamic purge as corollary. Per-variable top `T_x` keeps monotonicity. Intraprocedural only.

## Decisions

### DD1: Purged collecting semantics as baseline
- cites: DC1, DC6
Baseline is the dynamic strong-liveness purge of standard runs, with partial maps (`*`). An explicit unreachable element stays distinct from the all-purged fact (flagged).

### DD2: Proof via static restricted runs
- cites: DC2, DC5
Prove against static `b`-restricted runs; derive the dynamic purge as a corollary. A local argument (guards in F4, step lemma) replaces the instrumented Theta.

### DD3: Dead assignment as a view
- cites: DC3, DC4
A dead assignment is an `x=x` node viewed as `x=T`. No `filter`, no no-op. `eq:spanFF` stays; the two-stage sketch is removed.

### DD4: Liveness policy assumptions (flagged)
- cites: DC7, DC8, DC9
`use(v)` components are pure gens with strong kills kept; stores always use the pointer. `assume(e)` generalizes `assume(v)`; address-taken variables count in `x=*y` liveness. The LV policy rejects constant views of plain assignments, which step lemma (a) needs.

### DD5: Intraprocedural scope
- cites: DC10
Intraprocedural only. Relational-domain lifting is deferred.

## Test Plan

- TC1 (RD1): build clean; read-through of the semantics definition
- TC2 (RD2): build clean; read-through of the step lemma and soundness theorem
- TC3 (RD3): build clean; read-through of monotonicity incl. dead-view case
- TC4 (RD4): build clean; read-through of termination and widening soundness
- TC5 (RD5): build clean; points-to worked example and CP/interval checklist present
- TC6 (RD6): build clean; assumptions listed; symbols defined before use

## Traceability

| RD | TC | Cases | Paths |
|---|---|---|---|
| RD1 | TC1 | build clean (done by M1) | `fbproof.tex` |
| RD2 | TC2 | build clean (done by M1) | `fbproof.tex` |
| RD3 | TC3 | build clean (done by M1) | `fbproof.tex` |
| RD4 | TC4 | build clean (done by M1) | `fbproof.tex` |
| RD5 | TC5 | build clean (done by M1) | `fbproof.tex` |
| RD6 | TC6 | build clean (done by M1) | `fbproof.tex` |
