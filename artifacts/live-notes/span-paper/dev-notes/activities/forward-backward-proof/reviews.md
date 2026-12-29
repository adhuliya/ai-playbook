# Reviews

## RU1: proof consistency, symbol explanations, intuition section

status: closed
scope: plan

state: Planning, stage design. M1 checked. Added RD7–RD9 (RD6 revised), DC11–DC18 (DC13 replaces DC6, DC14 replaces DC8), DD1 and DD3–DD5 revised, DD6–DD8 new, TC6–TC9, and milestone M2 (planned). The `fbproof.tex` edits wait for the execution gate.

- RU1.1 (user): Verify the proof in `fbproof.tex` for consistency (lemma, theorem, and corollary statements, symbols, assumptions, cross-references). — planned → M2
- RU1.2 (user): Explain symbols and functions better; define each at or before first use. — applied → RD7; planned → M2
- RU1.3 (user): Add a section that explains the proof intuitively and cites the relevant lemmas, theorems, and corollaries. Keep it simple, with little formalism. The reader should see the logical flow. Define each complex term before the explanation uses it. — applied → RD8, DD6; planned → M2
- RU1.4 (agent-review): [must] Purged pointer gives an empty view in the PTA view generator, breaking F4 and the step lemma. Return `{s}` for a purged guard; state F4 as `V_k(s,d)=∅` iff `d=⊥unr`; weaken F4 monotonicity for purged guards and cover the case by dominance in `thm:fb.monotone` (verify first). Reason to state: the case does not arise in a real joint run, since strong liveness over-approximates liveness of `z` in `*z = e`. Revise DD1/DC6 text. — applied → DC12, DD7; planned → M2
- RU1.5 (agent-review): [must] `π_LV` omits the `∅`/`{s}` pass-through; add it so `lem:fb.lvmono`(iii) and `lem:fb.guard` hold. — applied → DC15, DD4; planned → M2
- RU1.6 (agent-review): [must] Define `x=⊤` on standard states (`σ[x↦⋆]`) or restate the second claim of `lem:fb.transport`; apply `Pg_B` on `Σ*` explicitly; note `x=⊤` extends the paper's restricted views. — applied → DC16, DD3; planned → M2
- RU1.7 (agent-review): [must] PTA value domain: assume reachable states never dereference null or a non-address; restate `γ(d)`, F4, F6 under that assumption. — applied → DC14, DD5; planned → M2
- RU1.8 (agent-review): [must] Add a Notation and terms block before first use (user point RU1.2). — applied → RD7, DD6; planned → M2
- RU1.9 (agent-review): [must] Add one Standing assumptions list; mark A5 and A6 as design choices to confirm; mark all purge-specific F items with the dagger. — applied → RD6 (revised), DD6; planned → M2
- RU1.10 (agent-review): [must] Rewrite `sec:fb.overview` terms-first, citing every main result once (user point RU1.3). Extend the existing overview; do not add a competing section; cite the no-op remark at L586–589. — applied → RD8, DC11, DD6; planned → M2
- RU1.11 (agent-review): [must] Split RD6 into RD6–RD9 with TC7–TC9, add DD6 citing a new DC11 (material RD change; approved by the user). — applied → RD6 (revised), RD7, RD8, RD9, DC11, DD6
- RU1.12 (agent-review): [must] Add M2 (consistency and notation pass); mark M1 evidence as build only; update Traceability. — applied → M2
- RU1.13 (agent-review): [should] Solution definition: add backward boundary, state exact termination hypotheses, widening placement (A9), define or drop "fair". — applied → DC18, DD8; planned → M2
- RU1.14 (agent-review): [should] Address-taken set: add precondition A4, cite in DC8, fix `tab:fb.G` caption and step-lemma (a) non-address cases. — applied → DC14, DD5; planned → M2
- RU1.15 (agent-review): [should] Resolve symbol collisions (`W`→`wr`, run horizon `k`→`m`, two guard objects, `⊥unr` as top, `⊑`, `⊤`, `W'_j`, witnesses). — planned → M2
- RU1.16 (agent-review): [should] Baseline wording: prefixes are runs; replace forward-only line; cite or drop `lem:fb.dep`; reword DD1. — applied → DD1; planned → M2
- RU1.17 (agent-review): [should] Step lemma and F-list text fixes (attribute `σ(y)`, `use(x)` in F4, `x=⊤` LV view clause, F5 policy wording, F1–F6 and checklist agreement). — applied → DD3, DD4; planned → M2
- RU1.18 (agent-review): [should] DC6 note: in `fbproof.tex` the paper's test `d=⊤` reads `d=⊥unr`; no edit to `sv.tex` (user decision). — applied → DC13, DD1; planned → M2
- RU1.19 (agent-review): [should] Fix the inverted gloss of `eq:sv.sound` in `artifacts/span-facts-excerpt.md`. — applied → `artifacts/span-facts-excerpt.md`
