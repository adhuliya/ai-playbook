# Critic positive
## Keep
### Step lemma: (a) local consistency + (b) branch soundness in one step, no circularity
- weight: load-bearing
- where: `fbproof.tex` L384-L472 (`lem:fb.step`); framing L474-L477; overview item 2 L41-L48
- why:
  - Core of RD2. Liveness consistency (a) uses forward facts through (H); forward soundness (b) uses (a). Both concern one step, so the induction in `thm:fb.sound` (L479-L497) is well-founded.
  - Intuition text must not move the "two analyses meet" remark (L474-L477) away from the lemma, nor weaken "proved inside the same induction step" (L44-L46). Without them the circularity worry returns.
  - Case split by statement in (a) (L422-L441) and by witness kind in (b) (L451-L466) is the proof. Symbol glosses may sit around it; do not reorder or merge cases.

### Dependency chain: `lem:fb.dep` -> `lem:fb.guard` -> `lem:fb.transport` -> step lemma
- weight: load-bearing
- where: `fbproof.tex` L162-L176 (`lem:fb.dep`); L336-L354 (`lem:fb.guard`); L356-L382 (`lem:fb.transport`)
- why:
  - Small, separately stated lemmas; the step lemma cites them by label (L402, L433-L434, L453-L466). Merging them into an intuition section or inlining breaks `\cref` targets and the proof's modularity (RD6 simple).
  - `lem:fb.transport` second claim (L367-L370) carries the `x = $\top$` and dead-view witness cases. Removing it breaks branch (b) bullets 2-3 (L453-L463).
  - `lem:fb.guard` hypothesis "no `W_j` is empty" (L342) matches the Preparation paragraph (L400-L402). Keep both aligned.

### Purged collecting semantics (baseline) with analysis-independent definition
- weight: load-bearing
- where: `fbproof.tex` L117-L204 (`sec:fb.purged`, `tab:fb.G`, `def:fb.purged`); `DL^k_i` build-up L178-L186
- why:
  - RD1 baseline. Defined from the program and runs only (L199-L202), then sound against by `cor:fb.baseline` (L512-L524). Moving analysis facts into it would reintroduce circularity.
  - Prefix-limit construction of `DL_i` (L178-L186) handles infinite runs and monotone growth in `k`; `cor:fb.live` (L501-L510) depends on `DL^k_i`.
  - `tab:fb.G` (W, U, C columns, L140-L160) is the symbol explanation the user wants more of. Extend it with prose or captions; keep the three-way split because `lem:fb.dep` and `lem:fb.transport` cite `W`, `U`, `C` directly.
  - Sanity line "forward-only: `DL_i = Var` gives the standard collecting semantics" (L201-L203) anchors intuition; keep.

### Per-variable `\top_x` purge marker and dead-view dominance (F3 dagger)
- weight: load-bearing
- where: `fbproof.tex` L226-L230 (F3); L49-L53 (overview item 3); L580-L589 (monotonicity, liveness producer case); L657-L671 (CP/interval instance)
- why:
  - RD3 dead-view case. The `x = $\top$` view with dominance `F_s(d) ⊑ F_{x=T}(d)` is the single place monotonicity holds. The no-op explanation (L586-L589) says why the identity fails; this is the best intuition passage in the draft and an intuition section should cite it, not replace it.
  - DD3 choice (`x=x` viewed `x=T`, no `filter`) is stated at L19-L21, L72-L82. Keep the augmentation rationale "gives liveness a statement whose left-hand side is `x`" (L80-L82); it motivates why `x = x` nodes exist.
  - Distinct `fbunr` vs all-`\top_x` fact is stated in three places (F1 L220-L223, PTA L642-L646, CP L668). The repetition is deliberate for implementers; do not dedupe away from the instance checks.

### Overview section and design-rationale remarks
- weight: strong
- where: `fbproof.tex` L24-L58 (`sec:fb.overview`); L525-L532 (`fbremark` "Why the liveness policy matters"); L534-L538 (forward-only remark)
- why:
  - Overview already states the mutual-dependence problem (L26-L32) and four ideas with `\cref` links. It is the base for the user's requested intuition section; extend it rather than create a competing one, to avoid duplicate facts (writing-style: one fact, one home).
  - Policy remark (L525-L532) names the concrete failure (constant view of `x = y + 1`) and ties to DC9 / step lemma (a). Removing it hides why `pi_LV` rejects constant views (RD6 explicit assumption).
  - Forward-only remark links to the existing proof (`sec:span.soundness.monotonicity.proofs`); keep as the sanity check. (Its sentence at L536-L537 reads "the step lemma reduces to the soundness theorem"; a fix for grammar must keep the link.)

### Explicit assumptions F1-F6, solution S1-S3, and designer checklist
- weight: strong
- where: `fbproof.tex` L212-L251 (F1-F6, daggers mark purge-specific items); L318-L329 (S1-S3, "not assumed correct" L328-L329); L686-L694 (checklist); L696-L704 (limits)
- why:
  - RD6 explicit assumptions. Daggers separate new obligations from the existing `sec:theta`, `sec:sv`, `sec:policy` ones (L212-L214). Renumbering or dropping the dagger convention breaks the checklist (L686-L694) and cross-references "(F4)", "(F5)", "(F1)" throughout.
  - S1-S3 as inequalities, not equalities, make soundness cover MFP, widening, and any schedule (L322-L329, L622-L628). `thm:fb.termination` and `thm:fb.sound` both depend on this.
  - (F4) guard form (L232-L246) is the only non-obvious new obligation. Keep its guard table inline; a gloss for `guard(s,W)` may be added, not removed.
  - Checklist and Limits give RD5 and honest scope (DD5). The "Limits" paragraph is a strength, not a gap.

### Worked points-to instance and the defence-slide example
- weight: strong
- where: `fbproof.tex` L632-L658 (PTA F1-F6); L673-L684 (motivating example)
- why:
  - RD5. PTA is the only fully checked instance; the example explains in plain words how `b=1`, `assume(0)`, `use(b)` and `x = $\top$` interact, and points to `lem:fb.step` for soundness (L681-L684). This is ready-made intuition; place it near or reference it from the new intuition section, do not duplicate.
  - Implementation note on `fbunr` vs all-empty map (L642-L646) is a real bug-class warning for code; keep.

### Self-contained definitions with consistent macros
- weight: nice
- where: `fbproof.tex` L5-L13 (macros `fbVar`, `fbVal`, `fbAT`, `fbPg`, `fbDL`, `fbSem`, `fbSemS`, `fbG`, `fbGuard`, `fbunr`); L62-L116 (programs, augmentation, states, purged states)
- why:
  - Macros use the `fb` prefix per `conventions.md` Setup; environments `fblemma`/`fbcor`/`fbremark` come from `resources/myarticle.sty`. Renaming macros while adding symbol glosses breaks every use.
  - `fbPg{B}{σ}` (L104-L108) is used in nearly every lemma; keep its definition early and unchanged, add gloss next to it.
  - Augmentation paragraph (L72-L82) defines the `x = x` rule per notes-by-user ("only after statements with x in RHS only" is refined to "reads syntactically but does not assign", L72-L73; the user note and text may differ, do not edit it without checking).
