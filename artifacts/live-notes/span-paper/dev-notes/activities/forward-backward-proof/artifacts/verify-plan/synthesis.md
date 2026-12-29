# Synthesis
## Proposals
### Empty view on a purged guard variable breaks F4, step lemma, liveness (PTA)
- severity: must
- where: `fbproof.tex` (F4) clause "returns `\emptyset` only on `\fbunr`"; `lem:fb.step` Preparation and (a); `sec:fb.instances` points-to (F1), (F4); checklist item (i); `DD1`; `DC6`
- change:
  - Verified in `sv.tex` `algo:sv.pta`: `*z = w` with `d[z]=\emptyset` and `x = *y` with `d[y]=\emptyset` return `\emptyset`. A purged pointer is `d[z]=\emptyset` (`F_{x=\top}(d)=d[x\mapsto\emptyset]`), so `V_PTA` returns `\emptyset` on `d \neq \fbunr`.
  - Effect: `F_\emptyset=\fbunr`, `\pi_{LV}(s,\emptyset)` drops the pointer from `b^IN`, `thm:fb.sound` is false for the bad fixpoint. Failing programs: `z=&a; *z=w; use(a)` and `y=&a; p=y; q=*y; use(r)` with `p`, `q` dead.
  - State F4 as: `V_k(s,d)=\emptyset` iff `d=\fbunr`.
  - Make the points-to instance meet it. Define `V_PTA(s,d)` for the purged-guard case so the view is non-empty and its guard contains the pointer. Add dead-statement and dead-pointer cases to the worked check, and to checklist item (iii).
  - The fix must also keep `eq:sv.monotone` for `V` (a purged fact is the most precise, its view must not become less precise). Prove monotonicity of the changed `V_PTA`, or weaken the F4 monotonicity claim and carry the case in `thm:fb.monotone`. Decision in Question "Purged guard and view monotonicity".
  - Add one sentence to Preparation naming where non-emptiness comes from (F4 iff-clause).
  - Revise `DD1`/`DC6` text: the unreachable element is a property of the abstract domain and the implementation rule, not of the baseline.
- why: soundness theorem holds only if every non-`\fbunr` view is non-empty; the instance does not guarantee it, so RD2 is unmet.
- from: negative
- keep: honored `Explicit unreachable element distinct from all-purged fact`; honored `Step lemma: (a) local consistency + (b) branch soundness`

### `\pi_{LV}` omits the `\emptyset`/`{s}` pass-through
- severity: must
- where: `fbproof.tex` `\pi_{\mathrm{LV}}` list (last bullet "otherwise `\{s\}`"); `lem:fb.lvmono`(iii); `lem:fb.guard` hypothesis "no `W_j` is `\emptyset`"; `RD3`
- change:
  - Add first bullet `W \in \{\emptyset,\{s\}\}`: `\pi_{LV}(s,W)=W` (matches `algo:policy.livevars`). Make the later bullets require non-empty `W`.
  - Check that `lem:fb.lvmono`(iii) ("`\emptyset` yields `\emptyset`") and the `lem:fb.guard`, `lem:fb.step` unreachable cases then follow.
- why: as written, `\pi_{LV}(assume(e),\emptyset)=\{s\}` and (iii) fails, so `thm:fb.monotone` has a hole (RD3).
- from: negative
- keep: honored `LV policy rejects constant views of plain assignments`

### No standard-state semantics for `x = \top`
- severity: must
- where: `fbproof.tex` extension to `\Sigma^\star` (about L108-117), `lem:fb.transport` second claim, `lem:fb.step`(b) witness bullet 2
- change:
  - Define `\fbSemS{x=\top}\sigma := \sigma[x\mapsto\star]\in\Sigma^\star`. State that `\fbSem{t}\sigma` for `t` of this form lies in `\Sigma^\star`.
  - Or restate the second claim of `lem:fb.transport` as "`Pg_{B_out}(\fbSemS{t'}(Pg_{B_in}\sigma)) = Pg_{B_out}(\fbSem{t}\sigma)` whenever `\fbSemS{t'}\sigma` agrees with `\fbSem{t}\sigma` on `B_out`".
  - Say that `x = \top` extends the paper's restricted views (`def:restricted.view`), so F5 clause two and `\Theta^s` for it are additions.
  - Apply `Pg_B` on `\Sigma^\star` explicitly (defined on `\Sigma`, applied to `\Sigma^\star`).
- why: transport lemma and witness bullet 2 use an undefined object.
- from: negative
- keep: honored `Per-variable \top_x purge marker and dead-view dominance`

### PTA value domain and null dereference do not match the state model
- severity: must
- where: `fbproof.tex` `Val` and no-fault rules (about L84-90), PTA `\gamma(d)`, PTA (F4), (F6), `lem:fb.step`(b) exact-witness paragraph; `RD2`, `RD5`
- change:
  - Pick one and state it as a listed assumption (see Question "Null and non-address values in PTA"): (i) `Val = Var \cup \{nullptr\}`, `nullptr` is the non-address value, `d[x]=Var \cup \{nullptr\}` initially, F4 and the step lemma treat null; or (ii) assume reachable states never dereference null or a non-address, drop the "does nothing"/assigns-`0` rules.
  - Restate `\gamma(d)` and (F6) under that choice.
- why: `\gamma(d)` is false for integer-valued variables, (F6) holds all initial states only if values are variable names, and a null `z` has no exact witness.
- from: negative
- keep: none

### Notation and terms block before first use (user point 2)
- severity: must
- where: `fbproof.tex` before `sec:fb.overview` (after the macros) and `sec:fb.states`; `RD6`/new `RD7`, `TC6`
- change:
  - Add one "Notation and terms" table or paragraph; one row per symbol: meaning, first section where used, paper source (`sec:theta`, `sec:sv`, `sec:policy`, `approach.tex`).
  - Rows: view, restricted view, pointee view, constant view, view generator `\mathsf{V}_k`, policy `\pi_k`, `\Theta^s` (state the four cases used: pointee, constant, `assume(0)`, `assume(1)`/`\{s\}`), `\fbunr`, `\top_x` (purged marker; replace "wildcard" by "permits only `\star`, which every fact permits"), `x = \top`, `x = x`, `\star`, `Pg_B`, `\mathit{Init}`, `\mathit{init}_k`, `\fbAT` (defined once as the syntactic address-taken set), `\mathit{vars}(e)`, `W(t,\sigma)`, `U`, `C`, `G`, `\fbDL^k_i`, `\fbDL_i(\rho)`, `X^{IN}_k`, `X^{OUT}_k`, `b^{IN}`, `b^{OUT}`, `\mathit{Out}_k`, `\mathit{In}`, `\Phi_n` (give its formula), `D_k`, `\gamma_k`, `F^k_t`, solution, MFP, widening, DCC, fair order (one clause each).
  - Define "accepts" in F5 (`\pi_k(s,W)=W`). Define the dead/live/useful/purged vocabulary once and use one word per notion.
  - Define `use(x)` (root) versus the use component `use(v)` under different names (`\mathsf{use}^{+}(v)` for the component).
  - Add the `fbproof.tex` terms to the log of term sources: `\Theta^s`, `\mathit{Init}`, `\mathit{vars}` are currently never defined in the appendix.
  - Add the PTA/CP fixes: parenthesise `(d_1[x]\cap d_2[x]) \cup \{\star\}`; say whether CP/IA `\top_x` is the paper's existing top or a new element and give `\gamma` of the non-constant element.
  - Say which `x = x` nodes exist in the motivating example and which `x = x` is viewed `x = \top`.
- why: RD6 "symbols defined before use" fails in many places; this is user point 2.
- from: negative
- keep: honored `Self-contained definitions with consistent macros` (keep macro names; `fbPg` definition stays early and unchanged, glosses go next to it)

### Standing assumptions list in one place
- severity: must
- where: `fbproof.tex` new "Standing assumptions" list before the overview; `Limits` paragraph; `RD6`; `DC6`-`DC9`
- change:
  - List: A1 program form and augmentation rule; A2 no faults and side-effect-free expressions; A3 intraprocedural, finite CFG and finite `Var`; A4 `Init` and runs produce only addresses of variables in `\fbAT` (the set used in `tab:fb.LV`); A5 liveness policy (`use(v)` pure gens, stores use the pointer, `assume(e)` generalised, `x=*y` counts `\fbAT`, constant views rejected); A6 unreachable element; A7 DCC on `D_k`, terminating `V_j` and `\pi_j`; A8 `b^{OUT}` at exit (see S-boundary proposal); A9 widening placement.
  - Mark A5 and A6 "design choice, to confirm" and cite `DC6`-`DC9`. Mark the dagger items (F1)-(F5) all purge-specific, including the F5 clause on `x = \top`.
  - Keep `Limits` as a pointer to this list plus the non-covered features.
  - TC6 then checks: each assumption used in a proof is in the list.
- why: assumptions are scattered and flagged ones are unmarked; RD6 "explicit assumptions" has no single list.
- from: negative
- keep: honored `Obligations labelled (F1)-(F6), checklist, copied facts`; honored `Intraprocedural scope and a stated Limits paragraph`

### Rewrite `sec:fb.overview` terms-first, citing every result (user point 3)
- severity: must
- where: `fbproof.tex` `sec:fb.overview` (L24-58)
- change:
  - Extend the existing overview; do not add a competing section. Keep the circularity statement, the four ideas, and the "proved inside the same induction step" wording.
  - Before the four ideas add a short glossary by sentence: purged state, liveness fact, view, solution, guard, restricted run, over-approximate. Add one sentence of assumptions (A1-A4).
  - Cite each result once with a one-line role: `lem:fb.dep` (one step depends only on read variables; or drop it, see baseline proposal), `lem:fb.guard`, `lem:fb.transport`, `lem:fb.step` (the only place the two analyses meet), `thm:fb.sound`, `cor:fb.live` (liveness sound), `cor:fb.baseline`, `lem:fb.lvmono`, `thm:fb.monotone`, `thm:fb.termination`, `sec:fb.instances`.
  - Use one name for the restricted runs ("restricted by liveness" versus "liveness-purged run" in `thm:fb.sound`).
  - Point to the slide example and the policy remark ("Why the liveness policy matters") instead of repeating them.
  - No displayed formula; every term used is defined earlier in the overview or in the notation block.
- why: user point 3; the draft overview uses undefined terms and omits five results.
- from: negative
- keep: honored `Overview section and design-rationale remarks`; honored `Dependency chain: lem:fb.dep -> lem:fb.guard -> lem:fb.transport -> step lemma`

### Split RD6 and add consistency and notation requirements (material RD change)
- severity: must
- where: `RD6`, `TC6`, Traceability row RD6; new `RD7`, `RD8`, `RD9`, `TC7`-`TC9`
- change:
  - MATERIAL RD CHANGE: needs user decision (see Question "Accept RD split"). Keep `RD6` = explicit, consolidated assumptions list. Move "copy used facts into artifacts" to a process note (met by `artifacts/span-facts-excerpt.md`).
  - `RD7` (must): every symbol, function and view-related term defined at or before first use in `fbproof.tex`. Test `TC7`: notation table; each row has first use at or after its definition line.
  - `RD8` (must): intuitive overview section cites every main result and defines each term before use. Test `TC8`: every `thm:fb.*`, `lem:fb.*`, `cor:fb.*` label appears in the overview via `\cref` or is listed as deliberately omitted; no undefined term.
  - `RD9` (must): consistency of definitions, hypotheses and instances. Test `TC9`: written report, one row per hypothesis (F1-F6, S1-S3, `eq:sv.*`, `eq:policy.*`, A1-A9) with the line where each is used.
  - Add `DD6` (overview and notation structure) citing a new `DC11`: intuition lives in `sec:fb.overview`, notation in one block.
  - Update Traceability and `DD` cites.
- why: user points 1-3 have no RD or TC today; "intuitive" and "simple" in RD6 have no pass criterion.
- from: negative
- keep: none

### Add M2 "Consistency and notation pass"; downgrade M1 evidence
- severity: must
- where: `agent-activity.md` `# Milestones` (M1, new M2); Traceability "Cases" column
- change:
  - Mark M1 evidence "build only" (reads RD1-RD6; clean build proves refs resolve, not proof validity).
  - Add `M2`: apply the accepted proposals to `fbproof.tex`. Tests: notation-table check (TC7), overview cite check (TC8), cross-hypothesis report (TC9), read-through log per TC1-TC6 (reader, defects found).
  - Add `M2` reads: RD1-RD9. Change the Traceability "Cases" column from "build clean (done by M1)" to the read-through artifact path.
- why: the plan records read-through as done without evidence; user point 1 (verify consistency) has no milestone.
- from: negative
- keep: none

### Solution definition: backward boundary, termination hypotheses, widening
- severity: should
- where: `fbproof.tex` (S1)-(S3), `thm:fb.termination`; `RD4`
- change:
  - Add a boundary to the solution: `b^{OUT}(n) = \emptyset` at nodes without successors (or state "any set" and that MFP computes `\emptyset`).
  - State the hypothesis of `thm:fb.termination` as exactly the parts used: monotonicity of F3-F5 (`thm:fb.monotone`), DCC on `D_k`, finite liveness lattice, terminating `V_j` and `\pi_j`, finite CFG and `Var` (A3, A7). Drop F1, F2, F6 and the soundness form of F4 from it.
  - Widening: state the placement (all nodes or loop heads) as A9. Write three lines: updates move only down (`old \nabla new` weaker than both, `def:span.widen`), forward product times finite liveness chains is finite, stability gives (S1)-(S3).
  - Define "fair" order in one sentence, or drop "fair" and say "any chaotic iteration".
  - Replace "establish the claims of `sec:approach`" by the exact claim names from `approach.tex`.
- why: the MFP-for-any-solution argument stands; the stated hypotheses and widening steps do not match the proof.
- from: negative
- keep: honored `Explicit assumptions F1-F6, solution S1-S3, and designer checklist` (do not renumber F1-F6)

### Address-taken set and `Init` precondition
- severity: should
- where: `fbproof.tex` "Standard states and runs" (`\fbAT`), `tab:fb.LV` rows `x = *y`, `*z = w`, `lem:fb.step`(a); `DC8`
- change:
  - Add the precondition as standing assumption A4: every address in `\mathit{Init}` and every address a run produces is in `\fbAT`, where `\fbAT` is the syntactic set used in `tab:fb.LV`. Cite it in `DC8`.
  - Say in the `G` paragraph that `F^{LV}` over-approximates `G` because `\sigma(y),\sigma(z)\in\fbAT`.
  - Add the non-address case for stores and loads to `lem:fb.step`(a): one sentence each (nop case), or rely on A2.
  - Fix `tab:fb.G` caption for `W(*z=w,\sigma)=\emptyset` when `\sigma(z)` is not an address.
- why: step lemma (a) fails for `x=*y`, `*z=w` when `Init` holds an address outside `\fbAT`; the draft states it as a definition.
- from: negative
- keep: honored `LV policy rejects constant views of plain assignments`

### Symbol collisions
- severity: should
- where: `fbproof.tex`: `W` (L125-129 vs L233, L346), `k` (analysis index vs horizon), `\fbGuard` vs `\mathrm{Guard}`, `\bot_{unr}`, `\top`, `\sqsubseteq`, `W'_j`, witness `t^*`, `\fbAT`, `Out_k/In` versus `X^{OUT}/b^{IN}`
- change:
  - Rename the written set `W(t,\sigma)` to `\mathrm{wr}(t,\sigma)`; run horizon `k` to `m`.
  - Name the two guard objects differently (view-based `\fbGuard(s,W)`; liveness-based `\mathrm{Need}(s,L)`), and say in the step lemma why `x = *y` with `x \notin L` differs (`\emptyset` versus `\{y\}`); case 3 of (b) avoids needing it.
  - Typeset `\fbunr` as the lattice top (`\top_{\mathrm{unr}}`, macro name unchanged) with one sentence: `\gamma=\emptyset`, greatest element. Align `thm:fb.termination` "from `\top`".
  - Use one symbol per meaning for `\sqsubseteq` (purging of states: `\preceq`), `\top` (domain top, `\top_x`, statement `x = \top`, liveness `\emptyset`), `W'_j` (policy output `P_{k,j}`), witnesses (`t^{\mathrm{ex}}`, `t^{\mathrm{pg}}`), `DL_i(\rho)` throughout.
  - Use "branch" for program branch only; "operand" for join operands and "producer" for analysis `j`.
  - Change macro output, not macro names.
- why: one symbol with several meanings blocks the consistency check (user point 1).
- from: negative
- keep: honored `Self-contained definitions with consistent macros`

### Baseline definition: runs, forward-only wording, `lem:fb.dep`
- severity: should
- where: `fbproof.tex` run definition (L91-97), `\fbDL^k_i` (L178-186), `def:fb.purged` ("ideal world", forward-only line L201-203), `lem:fb.dep`; `DD1`
- change:
  - Say prefixes are runs. The all-`\star` state is in `\mathcal{C}_{in}(n)` for every reachable `n`; this is harmless because `\gamma_k` is purge-closed. Alternatively define `\rho` over complete runs (end at exit or infinite); use one choice and reword "purged at the earliest point it ceases to be useful".
  - Replace the forward-only line by "with `b=\fbVar` the semantics is the standard collecting semantics"; the existing remark (L534-539) already states it.
  - Cite `lem:fb.dep` in the overview as the one-step reason purging is harmless, or delete it. Do not cite a multi-step claim it does not prove.
  - Reword `DD1`: the unreachable element sits in the abstract domain (F1), not in the baseline.
- why: the text and definition disagree; the baseline is well-defined (RD1 holds) but the commentary overstates it.
- from: negative
- keep: honored `Analysis-independent purged baseline`; honored `Purged collecting semantics (baseline) with analysis-independent definition`

### Step lemma and F-list text fixes
- severity: should
- where: `fbproof.tex` `lem:fb.step` (a) store/`x = *y` cases (L426-441), (F4), (F5), PTA (F1) wording
- change:
  - Attribute `\sigma(y)` to the witness and `y` to `x = use(y)` in case `x = *y` of (a).
  - Cross-reference L408-410 for why `assume(0)` is never a branch; add `use(x)` to (F4): `V_k(use(x),d)=\{s\}` unless `d=\fbunr`.
  - Add the `x = \top` LV view clause: `x \notin B_out` is rejected to `\{s\}` by `\pi_{LV}`, so the equality `F^{LV}_s(B_out)=G` holds.
  - State in (F5) that the forward policy returns the view or `\{s\}`, that `eq:policy.sound` is not used, and that monotonicity is required only for restricted views, not `x = \top`. Record the narrowing in `DD4`.
  - Remove "optimistic initial fact ... distinctness is enough" wording in PTA (F1); the rule is the iff-clause of the first proposal.
  - Make (F1)-(F6) and checklist (i)-(iv) agree: put "strict" into (F2), say `D_k=Var\to A_k` with greatest element `\top_x` in (F1), say `\fbunr` is the top of `D_k` and `F_t(\fbunr)=\fbunr`; let the checklist cite F1-F6 instead of restating them.
- why: small mismatches that a reader hits when checking the lemma line by line.
- from: negative
- keep: honored `Step lemma: (a) local consistency + (b) branch soundness`; honored `Per-variable \top_x purge marker and dead-view dominance` (distinct `\fbunr` repetition stays in the instance checks)

### DC6 reinterprets `d = \top` in `algo:sv.pta` and `algo:sv.ia`
- severity: should
- where: `DC6`, `DD1`, `fbproof.tex` `sec:fb.instances`
- change:
  - Add one sentence naming `algo:sv.pta` and `algo:sv.ia.eg`: in `fbproof.tex` the test `d = \top` reads `d = \fbunr`. Add the same sentence to `DC6`/`DD1` text.
  - No edit to `sv.tex` (see Question "Edit `sv.tex`").
- why: the paper's `\top` (all per-variable sets empty) is the all-purged fact here; reading it as `\fbunr` changes the paper's algorithms and the user must see it.
- from: negative
- keep: honored `Explicit unreachable element distinct from all-purged fact`

### Excerpt gloss of `eq:sv.sound` points the wrong way
- severity: should
- where: `artifacts/span-facts-excerpt.md` "Theta, restricted views"; `fbproof.tex` F4
- change:
  - Write "`\gamma_j(v_j)` stronger than or equal to `\Theta^s` (subset)" for `eq:sv.sound`; same for `eq:policy.sound`. `fbproof.tex` F4 direction is correct.
- why: RD6 uses the excerpt as the copied-facts artifact; the excerpt reads as the opposite direction of F4.
- from: negative
- keep: none

## Questions
### Accept RD split
- ask: Approve RD6 split into RD6-RD9 and new M2 (material RD change)?
- recommend: yes; keeps each requirement testable and covers user points 1-3.
- why-it-matters: unlocks proposals "Split RD6 and add consistency and notation requirements" and "Add M2"; if no, the notation, overview and consistency work stays as TC6 clauses with no pass criteria.

### Augmentation rule for `x = x`
- ask: After which statements does `x = x` follow? User note: only statements with `x` in the RHS only. Draft: every variable read syntactically and not assigned, including `z` of `*z = w`, condition variables, `use(x)` and `y` of `x = &y`.
- recommend: keep the wider draft rule (sound, identity node), state it in `DD3`/`DC3` as affecting precision only, list per statement the variables that get a node.
- why-it-matters: decides the `DD3`/`DC3` text, assumption A1, and the notation entry for augmentation; no change is proposed until the user answers.

### Purged guard and view monotonicity
- ask: When the guard variable of a pointee view is purged (`d[z]=\emptyset`, `d \neq \fbunr`), what view does `V` return? `\{s\}` is sound, but it is the weakest view on the most precise fact, so it may break `eq:sv.monotone`.
- recommend: return `\{s\}`, weaken the F4 monotonicity claim to facts with unpurged guards, and cover the purged case by dominance in `thm:fb.monotone` (as for F3). Verify before accepting.
- why-it-matters: kills or reshapes proposal "Empty view on a purged guard variable"; wrong choice breaks RD3.

### Null and non-address values in PTA
- ask: Model `nullptr` in the PTA value domain (`Val = Var \cup \{nullptr\}`), or assume reachable states never dereference null or a non-address?
- recommend: assume no null or non-address dereference in reachable states (option ii); consistent with "no faults" in scope.
- why-it-matters: decides the `Val`, `\gamma(d)`, (F4), (F6) rewrite in proposal "PTA value domain and null dereference".

### Edit `sv.tex`
- ask: Edit `algo:sv.pta` and `algo:sv.ia.eg` (`d = \top` to the unreachable test), or only state the reinterpretation in `fbproof.tex`?
- recommend: state it only in `fbproof.tex`; the paper's main text stays unchanged.
- why-it-matters: scope of proposal "DC6 reinterprets `d = \top`"; editing `sv.tex` touches main-paper claims outside this activity.

### Q8 unreachable element
- ask: Confirm DC6 (explicit unreachable element distinct from all-purged fact; Q8 default A).
- recommend: confirm; the first proposal depends on the distinction.
- why-it-matters: proposals "Empty view on a purged guard variable" and "DC6 reinterprets `d = \top`".

## Answers (parent, question gate)
- Accept RD split: yes (RD6–RD9, M2).
- Augmentation rule: keep wider draft rule; document in DD3/DC3 as precision-only.
- Purged guard: return `{s}`. User: the case does not arise in a real joint run, because strong liveness over-approximates liveness of `z` in `*z = e`. State this as the reason; weaken F4 monotonicity for purged guards, cover by dominance. Verify before writing.
- Null / non-address: assume none dereferenced in reachable states (option ii).
- Edit `sv.tex`: no; state reinterpretation in `fbproof.tex` and DC6 only.
- Q8: confirmed (DC6).
