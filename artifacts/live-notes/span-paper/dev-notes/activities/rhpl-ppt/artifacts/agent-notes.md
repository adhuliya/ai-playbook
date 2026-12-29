# Agent notes

## paper-digest (from main.tex tree)

### Paper spine
- Title: Synergistic Program Analyzer (SPAN); accepted at SCP; authors Dhuliya / Komondoor / Khedker
- Problem: pairwise collaboration effort scales; cascading/Lerner use transformations
- Idea: statement views (evanescent) via AbsSim (producer) + Policy (consumer); analyses stay modular
- IR: SpanIR three-address; closed language of allowed views
- Composite lattice + composite TF (approach Def. spanFF / eq:spanFF): each consumer joins TF results over policy-selected views from all producers
- Guarantees: soundness/monotonicity under obligations on AbsSim/Policy; MFP when DCC; else widening

### Outline → source map
| Talk beat | Primary sources |
|---|---|
| Intro / motivation | `introduction.tex`, `abstract.tex`, `rhpl2026_proposal.tex` Problem/Approach |
| TF arrow diagram | `approach.tex` Def. spanFF; defence `guarantees.tex` / single-stmt frames |
| PTA + IA on `if (*t < 1)` | User-invented teaching beat; mechanics from `sv.tex` AbsSim PTA/IA (deref → pointees; assume → assume(0/1)); interval AbsSim in `sv.tex` / `sv_policy_proofs.tex` |
| PTA + LV illustration | `overview_new.tex` motivating walk; defence `single_stmt_example.tex`; `policy.tex` LV policy adding `use()` |
| Complete journal example + results | Motivating example in `introduction.tex`; PTA+LV `tab:results.live.pointsto` |
| Full textual SPAN TF | `approach.tex` eq:spanFF |
| SV obligations + unsound counters | `theta.tex`, `sv.tex`; skip Θ on slides per RU2 |
| Need for policy + example | `policy.tex` |
| Updated TF diagram with policy | Same as TF beats, with Policy node explicit; RU2 wants per-view policy |
| Implementation + results | `experiments.tex` |
| Novelty vs Lerner / cascading | `relatedwork.tex`; RU2: intro slide + backup |

### Paper facts used for grill
- Cascading: sequential analysis then in-place specialize; original program lost; coarse-grained.
- Lerner: fine-grained lock-step transforms; cannot run forward and backward together.
- Motivating example: DCE of `*z=&A` from `process()` needs inlining or a cloned `init`; cascading must PTA → LV → PTA.
- PTA+LV: fewer pairs because LV drops dead stores; not a claim of tighter points-to for live dereferences.
- libquantum memory 1.38: journal attributes extra memory on small programs to view-buffer overhead.
- Journal walk animation: `overview_new.tex` `fig:example.motivating.demo`.
