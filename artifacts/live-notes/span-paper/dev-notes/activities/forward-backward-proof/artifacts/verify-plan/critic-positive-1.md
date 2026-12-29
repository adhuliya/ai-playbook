# Critic positive
## Keep
### Analysis-independent purged baseline (RD1, DD1)
- weight: load-bearing
- where: `RD1`, `DD1`, `DC1`; `fbproof.tex` `def:fb.purged`, `sec:fb.purged`, `tab:fb.G`
- why:
  - `RD1` is `must`, testable by read-through, and every other RD is stated against it. Without it `RD2` has no target.
  - Defined from the program only: dynamic strong-liveness step `G(t,σ)(L)`, partial maps (`⋆`). No forward analysis occurs in the definition. This is what stops the forward/backward circularity named in `sec:fb.overview`.
  - `lem:fb.dep` proves the step is a sound dependency, so the baseline is a real "ideal machine", not a convention.
  - Churn (e.g. defining the baseline through the analyses' own liveness fact) makes `RD1` and `RD2` circular again.

### Static restricted-run proof device, local step lemma (DD2, DC2, DC5)
- weight: load-bearing
- where: `DD2`, `DC2`, `DC5`; `fbproof.tex` `lem:fb.step`, `thm:fb.sound`, `cor:fb.baseline`
- why:
  - Real alternatives existed (`DC2` vs dynamic-only; `DC5` vs the Q11 instrumented Θ). The chosen path needs one forward induction and a local (a)-then-(b) argument inside one step.
  - Soundness is proved for every solution, with liveness not assumed correct. This meets `RD2` (liveness soundness as corollary `cor:fb.live`) and `RD4` (soundness for any solution, so widening and any schedule) in one theorem.
  - The dynamic purge follows as corollary `cor:fb.baseline`, so `RD1` is still the stated baseline.
  - Churn (dropping the static device) loses the no-circularity argument and the any-solution claim.

### Dead assignment as `x=x` viewed `x=T`; `eq:spanFF` unchanged (DD3, DC3, DC4)
- weight: load-bearing
- where: `DD3`, `DC3`, `DC4`, `RD3`; `fbproof.tex` `thm:fb.monotone`, (F3), `sec:fb.states` "Augmentation"
- why:
  - Matches the user's notes (`x=x` views, `filter` retired, `x=x` inserted only after statements with `x` on the RHS only).
  - A no-op view of a dead assignment is not monotone in the liveness fact. The proof shows this in the "forward consumer, liveness producer" case and uses dominance `F_s(d) ⊑ F_{x=T}(d)` (F3).
  - Keeping `eq:spanFF` unchanged means `RD3` is only the dead-view case on top of the paper's existing monotonicity proof. No new flow-function machinery.
  - Churn (no-op or new `filter`) breaks `RD3`, a `must`.

### LV policy rejects constant views of plain assignments (DD4, DC7, DC8, DC9)
- weight: load-bearing
- where: `DD4`, `DC9`; `fbproof.tex` `lem:fb.step`(a), `lem:fb.guard`, `fbremark` "Why the liveness policy matters", `algo:policy.livevars`
- why:
  - Step lemma part (a) (liveness never drops a read the statement performs) holds only because pointee and branch views always keep the pointer or condition live, and constant views of `x=e` are rejected.
  - The remark shows the counterexample (`x=y+1` with `y=5`), so the assumption is justified and not arbitrary. Flagged as DC9, as it should be, for user decision.
  - Strong kills kept, `use(v)` as pure gens (DC7), and address-taken variables in `x=*y` (DC8) keep `tab:fb.LV` equal to `tab:fb.G` in effect. Churn breaks `cor:fb.live`.

### Explicit unreachable element distinct from all-purged fact (DD1, DC6)
- weight: strong
- where: `DD1`, `DC6`; `fbproof.tex` (F1), (F4), points-to instance, checklist item (i)
- why:
  - (F4) lets a view be `∅` only on `⊥_unr`. The step lemma "Preparation" uses this to get non-empty views from (H). Merging `⊥_unr` with the all-`⊤_x` fact (which contains the all-`⋆` state) makes a reachable fully purged point look unreachable, or the reverse.
  - Gives an implementation requirement (the optimistic "not visited" fact must be `⊥_unr`), stated in the PTA instance and in the designer checklist.
  - Flagged (Q8 unanswered, default A). Keep the flag; keep the distinction.

### Obligations labelled (F1)-(F6), checklist, copied facts (RD5, RD6)
- weight: strong
- where: `RD5`, `RD6`; `fbproof.tex` `sec:fb.analyses`, `sec:fb.instances` "Checklist for a new forward analysis"
- why:
  - Each assumption is a labelled item; the purge-specific ones carry a dagger and the rest cite existing paper equations. This makes "explicit assumptions" (`RD6`) checkable and keeps the proof short (`RD6` "simple").
  - PTA is worked through all six items (`RD5` `should`); CP/intervals are covered by a one-lattice-element extension (`⊤_x`, strict ops). The checklist ends with "liveness designer needs nothing about forward analyses", which is the main design benefit.
  - Facts are copied into `artifacts/span-facts-excerpt.md` (`RD6`, REF1), and the user notes say to copy needed facts.
  - Churn (merging F-items into prose) hides which assumptions are new.

### Intraprocedural scope and a stated Limits paragraph (DD5, DC10)
- weight: nice
- where: `DD5`, `DC10`; `fbproof.tex` "Limits", Scope in packet
- why:
  - Keeps the proof tractable. Calls, heap allocation, relational lifting, and the dead-store pointee view are listed as not covered, so no claim goes past the proof.
  - Stating the limit costs no proof. Widening scope would require re-checking F1 exactness for relational domains.
