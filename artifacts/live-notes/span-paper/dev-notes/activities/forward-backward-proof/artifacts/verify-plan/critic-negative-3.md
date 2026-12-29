# Critic negative
## Findings
Scope: M1 `fbproof.tex` (703 lines), consistency check. Line numbers are `fbproof.tex`. Checked against `sv.tex` (`algo:sv.pta`), `policy.tex` (`algo:policy.livevars`), `theta.tex` (`def:theta`), `proof.tex`, `main.tex`, `resources/myarticle.sty`. All `\cref` targets resolve to the intended results. Lemma graph is acyclic: `lem:fb.guard` → `lem:fb.transport` → `lem:fb.step` → `thm:fb.sound` → `cor:fb.live` → `cor:fb.baseline`; `lem:fb.lvmono` → `thm:fb.monotone` → `thm:fb.termination`. `lem:fb.dep` is never cited.

### PTA view generator returns `∅` on non-unreachable facts; (F4) and the step lemma fail for PTA
- kind: contradiction
- severity: must
- where: `fbproof.tex` L231-232 (F4 "returns ∅ only on unr"), L399-401 (Preparation), L639-646 (PTA F1 "must be unr"), L652-658 (PTA F4); `sv.tex` `algo:sv.pta` (`*x=y → {u=y | u∈d[x]}`, `x=*y → {x=u | u∈d[y]}`; `∅` only on `d=⊤`)
- issue:
  - `V_PTA` returns `∅` whenever `d[z]=∅` (or `d[y]=∅`), also for `d ≠ fbunr`. Under purging `d[z]=∅` is the ordinary fact "`z` purged" (`F_{z=⊤}(d)=d[z↦∅]`, L650). So (F4) "`∅` only on unr" is false for the PTA instance. The instance text (L639-646) only forbids the all-`∅` map as the initial fact; it does not cover any `d` with one purged pointer.
  - Preparation (L399-401) and `lem:fb.guard` (L343) need all `W_j ≠ ∅`. If `W_j=∅`, `π_LV(s,∅)=∅` (`algo:policy.livevars`), so `z` is not forced into `b^IN`, and part (a) fails (branch `∅` does not contain `B_out∖{p}`).
  - Concrete bad fixpoint, reached from `⊤`: `z=&a; *z=w; use(a)`. Start with all `b=∅`. Then `z=&a` is viewed as `z=⊤`, so `d[z]=∅` at the store. `V_PTA` returns `∅` and `Out_PTA=fbunr`. The `LV` branch from the PTA producer is `∅`, so `z∉b^IN`, which keeps `z` dead. This is a solution and it is not sound. `thm:fb.sound` as stated would be false for it.
- propose: add to (F4) `V_k(s,d)=∅` iff `d=fbunr`, and make the PTA instance prove it: define `V_PTA(s,d)={s}` when the guard variable has `d[z]=∅` and `d≠fbunr`. Remove the "optimistic initial fact" sentence's claim that distinctness from all-`∅` is enough (L642-645). Re-run the check of `sv.tex` `algo:sv.pta` and `sv.tex` `algo:sv.ia.eg`. Add one sentence to the Preparation paragraph naming where non-emptiness comes from.

### `π_LV` policy text drops the `∅` / `{s}` pass-through, contradicting `lem:fb.lvmono`(iii)
- kind: contradiction
- severity: must
- where: `fbproof.tex` L291-301 (policy bullets, last bullet "otherwise `{s}`"), L560-563 (`lem:fb.lvmono`(iii) "`∅` yields `∅`"), L263 (`F^LV_∅(L)=∅`); `policy.tex` `algo:policy.livevars` (`sts=∅ ∨ sts={s} ⇒ sts`)
- issue:
  - The paper's policy returns `∅` and `{s}` unchanged. `fbproof.tex` L291-301 omits this rule. Read literally, `π_LV(assume(e),∅)={s}` and `F^LV=L∪vars(e)`. Then (iii) fails: for `W'={assume(0)}`, `F^LV=vars(e) ⊉ L∪vars(e)`. So `thm:fb.monotone` (liveness consumer, L590-592) is not proved by the text as written.
  - For a store, `∅` read as a vacuous pointee view gives `{use(z)}`. That differs again.
  - `lem:fb.guard` hypothesis "no `W_j` is `∅`" (L343) only makes sense if `π_LV(s,∅)=∅`.
- propose: add first bullet `W ∈ {∅,{s}}: π_LV(s,W)=W` (matches `algo:policy.livevars`), and make later bullets require `W` non-empty.

### `x = ⊤` has no standard-state semantics, yet the transport lemma and step (b) use `⟦x=⊤⟧σ`
- kind: partial-rd
- severity: must
- where: `fbproof.tex` L108-117 (extension to `Σ^⋆`), L366-370 (second claim of `lem:fb.transport`), L455-458 (witness bullet 2)
- issue:
  - L116 says `⟦·⟧^⋆` "coincides with `⟦t⟧` on `Σ`", but `⟦x=⊤⟧σ` is never defined: its result has `⋆`, so it is not in `Σ`.
  - `lem:fb.transport` (second claim) compares `⟦t'⟧σ` with `⟦t⟧σ` on `B_out`. Bullet 2 sets `t'=x=⊤` and says it "agrees with `s` outside `x`". Both rest on the undefined `⟦x=⊤⟧σ`.
  - Bullet 3 (L459-463) has the same dependency for `t*∈W_j` (this one is on `Σ`, fine).
- propose: define `⟦x=⊤⟧σ := σ[x↦⋆] ∈ Σ^⋆` and say `⟦t⟧σ` takes values in `Σ^⋆` for `t` of this form; or restate the second claim of `lem:fb.transport` as "`Pg_{B_out}(⟦t'⟧^⋆(Pg_{B_in}σ)) = Pg_{B_out}(⟦t⟧σ)` whenever `⟦t'⟧^⋆σ` agrees with `⟦t⟧σ` on `B_out`".

### PTA instance: value domain, `nullptr`, and initial fact do not match the state model
- kind: contradiction
- severity: must
- where: `fbproof.tex` L84-90 (`Val`, no-fault rules), L630-636 (`γ(d)`), L659 (F6 `{(x,Var)}`), L652-656 (F4, `Θ^{*z=w}`); `theta.tex` `def:theta` (pointee views select `σ(z)∈{u_i}` as variables)
- issue:
  - `γ(d)={τ | ∀x. τ(x)∈d[x]∪{⋆}}` with `d:Var→P(Var∪{nullptr})` is false for any variable holding an integer. F6 `{(x,Var)}` holds all initial states only if every initial value is a variable name. The text never relates `nullptr` to `0` (L88-90 use `0`), nor says `Val ⊆ Var ∪ {nullptr}`.
  - F4 for PTA says `σ(z)∈d[z]` gives `σ∈Θ^{*z=w}({u=w | u∈d[z]})`. If `nullptr∈d[z]` and `σ(z)` is null (a legal state under the no-fault rule "does nothing"), `σ` is not in `Θ` of a pointee view. So there is no exact witness and the step lemma's "exact witness" paragraph (L405-409) fails. Likewise `x=*y` with null `y` assigns `0` (L89), which a PTA transfer does not model.
- propose: choose one of: (i) restrict PTA to pointer-typed variables and add `Val = Var ∪ {nullptr}` with `nullptr` = the value that `*` treats as non-address; (ii) assume null and non-address dereferences do not occur in reachable states (drop L89-90 rules). Then state F6 as `d[x] = Var ∪ {nullptr}` and re-state F4 under that choice.

### Baseline definition: prefix runs, "forward-only" claim, and unused `lem:fb.dep`
- kind: unclear
- severity: should
- where: `fbproof.tex` L91-97 (run), L176-186 (`DL`), L188-204 (`def:fb.purged`, "ideal world", forward-only remark), L163-176 (`lem:fb.dep`)
- issue:
  - Runs are any finite or infinite sequence, so every prefix is a run. A prefix of length `i+1` has `DL_i=∅`, so the all-`⋆` state is in `C_in(n)` for every reachable `n`. Soundness is unaffected, but the text "purges at the earliest point where it ceases to be useful" (L198-200) is not what the definition computes. Say whether runs are complete runs.
  - L201-203 "nothing is ever dead, `DL_i=Var`" does not follow from the definition (`DL` is computed by `G`). The forward-only remark L536-539 is the right statement (`b=Var`).
  - L178 "the purged state is all the rest of the run depends on" is only supported by the one-step `lem:fb.dep`; the multi-step claim is not proved, and `lem:fb.dep` is never cited. `lem:fb.transport` proves what the proof needs.
  - `DL_i` vs `DL_i(ρ)` (L184, L192, L501, L519).
- propose: add "a run is complete if it ends at an exit node or is infinite" and take `ρ` over complete runs, or note that prefixes are included and harmless. Replace L201-203 by "with `b=Var` it is the standard collecting semantics". Delete `lem:fb.dep` or cite it in a two-line induction that the purged run determines the root effects. Use `DL_i(ρ)` throughout.

### Notation: one symbol, several meanings
- kind: convention-fight
- severity: should
- where: `fbproof.tex` L104-106 / L209 / L257 / L550 (`⊑`); L209, L222, L257, L637, L661 (`⊤`); L127 vs L233, L346 (`W`); L346, L420, L443, L575 (`W'_j`); L407 vs L445 (witness `t*`); L338-341 vs L236-239 (`Guard` vs `guard`); L261 vs L279 (`use`)
- issue:
  - `⊑` means purging of states (L104), weaker fact (L209), reverse inclusion of sets (L257), and weaker view (L550).
  - `⊤` means top of `D_k` (L209, L602), per-variable purge element `⊤_x`, the statement `x=⊤`, liveness top `∅` (L257), pointee top `∅` (L637).
  - `W(t,σ)` (written variable, L127) vs `W_j`, `W` (views).
  - `W'_j` is `π_LV(s,W_j)` in L346 and L420, `π_k(s,W_j)` in L443, `V_j(s,X'^{IN}_j)` in L575.
  - "witness": exact witness `⟦t*⟧σ=⟦s⟧σ` (L407) and purged witness `Pg_{B_out}(⟦t*⟧^⋆τ)=Pg_{B_out}(⟦s⟧σ)` (L445); same name `t*`.
  - `guard(s,W)` (view-based, L236) vs `Guard(s,L)` (liveness-based, L338) differ in arity and case only.
  - `use(x)` is the root statement (table row L279: `L∪{x}`); "use component `use(v)`" contributes only `{v}` (L261). Same syntax, two flow functions.
  - `fbunr` is typeset `⊥_unr` (L16) but is the greatest element of `D_k` (`γ=∅`, `F_∅`, L225).
- propose: rename (`⊑_σ` or `≼` for purging; `W→wr(t,σ)` for the written variable; `V_j`-view `W_j`, policy output `P_{k,j}`, primed fact `W^{X'}_j`; `t^{ex}` vs `t^{pg}`; `Need(s,L)` for liveness side; `use^+(v)` for the component; `\fbunr` as `\top_{\mathrm{unr}}` or `\mathsf{unr}`). Add a one-line symbol table after L22.

### Assumption list inconsistencies (F1)-(F6) and checklist
- kind: partial-rd
- severity: should
- where: `fbproof.tex` L211-214, L216-251, L688-692 (checklist)
- issue:
  - L213 says "two purge-specific items marked †". The text has † in F1 (two items under one dagger), F3, F4; F5's "accepts `x=⊤`" is also purge-specific and unmarked. The checklist (L688-692) lists four additions (i)-(iv) with extra requirements ("strict flow functions", `F_{x=⊤}(d)=d[x↦⊤_x]`) that (F1)-(F6) do not state.
  - F1 L221 and F3 L228 use "every variable is `⊤_x`" and `x=⊤` before `⊤_x` is defined; `D_k` is assumed to be a per-variable map domain only in the instances (L636, L661). Relational domains are excluded only at L668-671.
  - F2 says `F_∅=fbunr`, which needs `fbunr` to be the top of `D_k`; this is never stated. `thm:fb.termination` starts "from `⊤`" (L602) and needs the same.
  - `F_t(fbunr)` is not specified. Monotonicity of `F_t` with `F_{x=⊤}(fbunr)` forces `F_t(fbunr)=fbunr`; the PTA instance defines `F_{x=⊤}` on maps only (L650).
  - The termination hypothesis "calls of `V_j`, `π_j` terminate" and the finiteness of the CFG and of `Var` (L612) are assumed without being listed.
- propose: one list, one count: mark † on all purge-specific items (incl. F5), say "per-variable domain `D_k=Var→A_k` with greatest element `⊤_x`" in (F1), say `fbunr` is the top of `D_k` and `F_t(fbunr)=fbunr`, move "strict" into (F2), and let the checklist cite F1-F6 instead of restating them. Add finiteness of CFG and `Var` to the scope.

### Step lemma text: wrong attribution, missing cases, and unstated facts
- kind: partial-rd
- severity: should
- where: `fbproof.tex` L402-418, L426-431, L436-441, L440
- issue:
  - L430-431: witness `x=σ(y)` "contributes `y` and `σ(y)` (through `x = use(y)`)". `σ(y)` comes from the witness (`vars(x=σ(y))`); `y` comes from `x = use(y)`.
  - (a) for `assume(e)` (L437-439) lists `{s}` and `assume(1)` but not why `assume(0)` cannot be a branch; that is only in L408-410. Cross-reference it.
  - L440 "the single view is `{s}`" for `use(x)`: neither `def:restricted.view` nor (F4)/(F5) says `V_k(use(x),d)={s}` for `d≠fbunr`.
  - `Guard(s,L)` (L338-341) and `guard(s,W)` (L236-239) disagree on `x=*y` with `x∉L` (`∅` vs `{y}`); the proof is fine only because case 3 of (b) (L459-463) avoids needing it. Say so.
  - The equality case `F^LV_s(B_out)=G` for `x=e` (L422-423) holds only for `V_LV`'s `{s}` or after `π_LV` rejects constant views; one clause covers the LV `x=⊤` view (`x∉B_out`, rejected to `{s}`).
- propose: fix the attribution; add "`assume(0)` is excluded by L408-410" to (a); add `use(x)` to (F4) ("`V_k(use(x),d)={s}` unless `d=fbunr`"); add a sentence on `Guard` vs `guard`.

### Termination with widening and missing backward boundary
- kind: evidence-gap
- severity: should
- where: `fbproof.tex` L319-328 (S1-S3), L598-621 (`thm:fb.termination`), L626-628
- issue:
  - (S1)-(S3) have no boundary for liveness at nodes without successors. `b^OUT(exit)` is unconstrained, which is sound but is not what the MFP computes (it should be `∅`). State the choice.
  - The widening branch (L618-621) says "every update is weaker than the transfer value" and "finiteness of the widened chains" in one sentence. It needs: (1) updates only move down (`old ∇ new` weaker than both, `def:span.widen`), (2) the liveness component is finite, (3) stability gives S1-S3. Without the order of updates it does not show the mixed forward/liveness iteration terminates, because a forward fact moving down changes `b`, which changes views.
  - L627-629: "establish the claims of `sec:approach`" is not checked against `approach.tex`.
- propose: add `b^OUT(exit)=∅` or "any set" to the solution definition; expand L618-621 into three lines (monotone descent, finite product, stability); replace L627-629 with the exact claim names.

### Thin or missing explanations (user request: better explanations)
- kind: unclear
- severity: should
- where: see sub-bullets
- issue:
  - `Θ^s`: used at L240 and L407 and L551-553 (view order). Never defined or referenced (`\cref{def:theta}`, `\cref{eq:theta.partialOrder}` is cited at L553 only). State the four cases used (pointee, constant, `assume(0)`, `assume(1)`/`{s}`).
  - "restricted view" (L233 via `def:restricted.view`), "pointee view", "constant view", "view", "alternative": never glossed; "branch" has three meanings (program branch L64, join operand L345/L420, producer `j` L443).
  - `⟦·⟧`, `⟦·⟧^⋆` (L88, L110-117): `use(x)`, `x=x`, `x=c`, `u=w`, `assume(0)`, `assume(1)`, `x=use(y)`, `use(v)` are statements that appear only in views; L69-70 lists only `x=x` and `x=⊤`. `⟦W⟧^⋆τ` (L117) is defined and never used.
  - `W(t,σ)`, `U`, `C` (L125-128, `tab:fb.G`): `C` for the reads that matter "if the written variable is useful"; the caption explains only `σ(y)` for `x=*y`, not that `W(*z=w,σ)={σ(z)}` is empty when `σ(z)` is not an address.
  - `G` (L130-135): first use of "dynamic" before "static" liveness (L257-282); say that `F^LV` over-approximates `G` because `σ(y),σ(z)∈AT` (L98-100), which `lem:fb.step`(a) uses silently.
  - `DL^k_i`, `DL_i` (L180-186): no sentence says `DL` depends on `ρ`.
  - `Init`, `init_k`, `AT`, `vars(e)`: `Init` and `vars` are never defined; `AT` is defined by an assumption (L98-100), not as a set.
  - `X^IN_k`, `X^OUT_k`, `b^IN`, `b^OUT`, `Out_k(n)`, `In(n)`: first used L306-311, defined L315-316. `Out_k` and `In` carry different indices; say that `In` is the liveness side. `Φ_n` (L544) has no formula.
  - `V_k`, `π_k`, `F^k_t`, `D_k`, `γ_k` (L207-212): no map to the paper's `AbsSim`, `Policy`, `F`, `\cGamma` names in `approach.tex`, `sv.tex`, `policy.tex`.
  - `⊤_x` (L50, L221, L228): described as a "wildcard" (L51), but `γ(⊤_x)={⋆}` (L662) forbids every value, while `⋆` is a permitted value of every fact; "wildcard" misleads.
  - `⋆`, "purging of": `Pg_B` is defined on `Σ` (L106-108) but applied to `Σ^⋆` (L362, L446).
  - Augmentation (L71-82): "address ... variables count as read" is unclear for `x=&y` (`y` is not read); list per statement the variables that get an `x=x` node. Also say why `x=x` after `use(x)` and after `assume` edges is fine.
  - "useful", "live", "dead", "purged" are used for the same notion (L121, L134, L257, L679).
  - "fair order", "chaotic iteration", "MFP", "descending chain condition" (L36, L601-608, L617): one clause each.
  - PTA instance: `d[x↦S]`, `{(x,Var)}` (L659), `γ` without index (L634), and the precedence in L641 (`d_1[x]∩d_2[x] ∪ {⋆}` should be `(d_1[x]∩d_2[x]) ∪ {⋆}`).
  - CP/IA instance (L660-671): the paper's lattices already have a per-variable top above all constants and the empty interval; say whether `⊤_x` is that element (reinterpreted) or a new one, and give `γ` of the non-constant element.
  - Motivating example (L672-686): say where the `x=x` nodes sit (after `y=x*2`, after `assume(b)`), and which `x=x` view is `x=⊤`.
- propose: add the glosses above; the cheapest set is one symbol table after L22 plus one paragraph restating `Θ^s` and "view" near L233.
