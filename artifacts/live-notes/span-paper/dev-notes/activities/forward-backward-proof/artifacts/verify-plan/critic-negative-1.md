# Critic negative
## Findings
### RD6 is not testable and does not cover the three user points
- kind: partial-rd
- severity: must
- where: `RD6`, `TC6`, Traceability row RD6
- issue:
  - RD6 text "intuitive, simple; copy used facts into artifacts; explicit assumptions" has no pass criterion for "intuitive" or "simple". Only TC6 clause "symbols defined before use" is checkable, and TC6 case is "build clean", which proves nothing about it.
  - User point (1) consistency verified: no RD, no TC. RD2-RD4 test the proofs, not cross-surface notation or hypothesis consistency.
  - User point (2) defined at or before first use: only a TC6 clause, not an RD. User point (3) overview section citing lemmas/theorems/corollaries: in no RD, no TC, no DD.
  - "copy used facts into artifacts" is met by `artifacts/span-facts-excerpt.md` (not by `fbproof.tex`), so RD6 mixes an activity-file obligation with a paper obligation.
- propose:
  - Split RD6. Keep RD6 = explicit, consolidated assumptions list. Add RD7 (must) = every symbol, function, view-related term defined at or before first use in `fbproof.tex`. Add RD8 (must) = overview subsection cites every main result and defines each term before use. Add RD9 (must) = consistency check across definitions, lemmas, theorems, instances.
  - Give each a test. RD7: symbol table, each row `first use line >= definition line`, all rows pass. RD8: every `\label{thm:fb.*|lem:fb.*|cor:fb.*}` is `\cref`'d in the overview, or listed as deliberately omitted; overview has at most N displayed formulas; every term it uses is defined in the overview or earlier. RD9: written check report with one row per hypothesis (F1-F6, S1-S3, `eq:sv.*`, `eq:policy.*`) and the line where each is used.
  - Move "copy facts into artifacts" to a process note or its own RD.

### Overview section exists but is not testable and misses the user's point (3)
- kind: partial-rd
- severity: must
- where: `fbproof.tex` `sec:fb.overview` (lines 24-58), `RD6`
- issue:
  - It cites `sec:fb.purged`, `thm:fb.sound`, `lem:fb.step`, `cor:fb.baseline`, `thm:fb.monotone`, `thm:fb.termination`. It omits `lem:fb.guard`, `lem:fb.transport`, `cor:fb.live`, `lem:fb.lvmono`, `lem:fb.dep` and `sec:fb.instances` (worked example, checklist).
  - Uses terms before any definition: "solution", "liveness fact of the solution", "restricted run", "local consistency property", "per-variable top $\top_x$", "concretization", "wildcard", "MFP", "widening", "over-approximate". Also the term "restricted by liveness" never reappears; the theorem is titled "liveness-purged run" (line 479).
  - Assumptions (no faults, intraprocedural, roots, `x = x` augmentation) are not stated in the overview, so it is not a standalone intuitive reading.
  - Sits as a subsection under a section with no `\section` header in this file (title comes from `main.tex`); fine, but the overview duplicates the later formal content instead of giving a reader path.
- propose: rewrite the overview as terms-first. Add a short glossary-by-sentence for purged state, liveness fact, view, solution, guard. Cite each result once with a one-line role (`lem:fb.step` = the only place the two analyses meet; `cor:fb.live` = liveness sound; `thm:fb.monotone`; `thm:fb.termination`). Add the assumptions sentence. Make RD8 test it.

### Symbols used before definition, or never defined in the appendix
- kind: unmet-rd
- severity: must
- where: `fbproof.tex` lines 20-22, 70-81, 92, 211, 237-243, 397; `RD6`/`TC6`
- issue:
  - "view", "view generator", "policy", "restricted view": first used in line 81 and F-block (line 210), defined only by `\cref` to `sec:theta/sv/policy`; the appendix gives no local sentence.
  - $\Theta^s(\cdot)$: first used in F4 (line 237) and the step lemma (line 408); never defined in the appendix.
  - $\mathit{Init}$: used line 92, never defined; first described only through F6.
  - `x = $\top$`: used line 70 and 81, semantics given at line 115, flow functions in F2/F3.
  - $\mathit{vars}(e)$, $\Phi_n$ (line 541, informal), $\mathcal{P}$, $\mathsf{V}_{\mathrm{PTA}}$: no definition.
  - "accepts" in F5 (line 246) never defined (read: $\pi_k(s,W)=W$). The step lemma (b) case 3 and 4 depend on this reading.
  - Overview terms listed in the previous finding.
- propose: add one "Notation and terms" paragraph (or table) before the overview or at the start of `sec:fb.states`, with one line per symbol and the paper section it comes from. Define "accepts". Hoist `Init`, `Theta`, `vars`.

### `pi_LV(emptyset)` contradicts the monotonicity lemma
- kind: contradiction
- severity: must
- where: `fbproof.tex` lines 291-301 vs 561-563 (`lem:fb.lvmono`(iii)); `RD3`
- issue:
  - The policy list ends "otherwise $\{s\}$", which maps the empty view to $\{s\}$. `lem:fb.lvmono`(iii) and the end of its proof say "$\emptyset$ yields $\emptyset$". The excerpt confirms `Policy_LV` passes `emptyset` and `{s}` through (`span-facts-excerpt.md`).
  - If $\pi_{\mathrm{LV}}(s,\emptyset)=\{s\}$, then for $W=\emptyset$ and weaker pointee $W'$ the claim $F^{\mathrm{LV}}_{\pi(W')}\supseteq F^{\mathrm{LV}}_{\pi(W)}=F^{\mathrm{LV}}_s$ fails, since $F^{\mathrm{LV}}_{W'}\subseteq F^{\mathrm{LV}}_s$. RD3 (monotone incl. liveness consumer) then has a hole.
  - `lem:fb.guard` also needs "no $W_j$ is $\emptyset$", so the empty-view case is live in the proof.
- propose: add bullet "$W=\emptyset$: $\emptyset$" to the $\pi_{\mathrm{LV}}$ list; then check `lem:fb.guard` and `lem:fb.step` for the unreachable case. Add to RD9 check list.

### Assumptions are scattered, flagged ones are not labelled, Q8 is open
- kind: partial-rd
- severity: must
- where: `RD6`, `DC6`-`DC9`, `fbproof.tex` F1 (line 220), table `tab:fb.G`, line 300, line 695-703
- issue:
  - "explicit assumptions" (RD6, TC6 "assumptions listed") has no single list in `fbproof.tex`. Forward obligations are F1-F6, solution is S1-S3, but program assumptions (no faults, side-effect-free expressions, intraprocedural, roots only `assume`/`use`) sit in lines 62-90, and "Limits" is the last paragraph, after the proofs.
  - DC6 (unreachable element, Q8 unanswered), DC7 (`use(v)` pure gens), DC8 (`assume(e)` generalised, address-taken in `x=*y`), DC9 (LV rejects constant views) appear inline with no marker that the user must confirm them. DC9 is also only in a remark (line 526).
  - Hypotheses used but not listed: every `V_j`, `pi_j` terminates (only in `thm:fb.termination`); domain DCC; AT contains all addresses in `Init`.
- propose: add a "Standing assumptions" list near the top (A1 program form, A2 no faults, A3 AT, A4 liveness policy DC7-DC9, A5 unreachable element DC6). Mark each flagged one "design choice, to confirm". Keep "Limits" as pointer. TC6 then checks: each assumption used in a proof is in the list.

### Evidence: all six TCs are read-through, M1 closed with build only
- kind: evidence-gap
- severity: must
- where: `M1` tests/evidence, `TC1`-`TC6`, Traceability table
- issue:
  - M1 tests list only "`fbproof.tex` compiles with 0 undefined refs". TC1-TC6 each say "build clean; read-through of ...". Traceability "Cases" column reads "build clean (done by M1)" for every RD, so read-through is recorded as done without evidence.
  - M1 `[x]` with reads RD1-RD6 and "Next Steps" item 2 "user reviews" means RD1-RD5 correctness is unverified; no consistency pass (user point 1) exists in plan or milestones.
  - A clean build proves refs resolve. It does not prove proof validity, symbol order or consistency.
- propose: add milestone M2 "Consistency and notation pass" with tests: symbol-table check (RD7), overview cite check (RD8), cross-hypothesis report (RD9), read-through log per TC (who, date, defects). Reopen M1 or mark its evidence "build only". Change the Traceability Cases column to name the read-through artifact.

### Symbol collisions weaken consistency
- kind: contradiction
- severity: should
- where: `fbproof.tex` lines 125-129 vs 117/226/309; 180 vs 211; 236 vs 338; 208-221 vs 639; 99 vs 260
- issue:
  - $W$ is the written-variable set `W(t,\sigma)` (table `tab:fb.G`, proof of `lem:fb.transport`) and also a view $W$, $W_j$, $W'_j$.
  - $k$ is the forward analysis index (`F^k`, `\gamma_k`) and the run horizon (`\fbDL^{k}_{i}`, `cor:fb.live` proof).
  - `\fbGuard(s,W)` (F4, depends on a view) and `\mathrm{Guard}(s,L)` (`lem:fb.guard`, depends on liveness) are two objects with one name.
  - $\top$: domain top (most precise, line 209), $\top_x$, statement `x = $\top$`, liveness $\top=\emptyset$. The unreachable element with $\gamma=\emptyset$ is the lattice top (it is $\bigsqcap\emptyset$, F2), yet it is named $\bot_{\mathrm{unr}}$. `thm:fb.termination` "from $\top$" then reads as the wrong element.
  - AT: "addresses occurring in $\mathit{Init}$ and produced by runs" (semantic, line 99) vs program's address-taken set (syntactic, table `tab:fb.LV`).
  - $\mathit{Out}_k/\mathit{In}$ vs $X^{\mathrm{OUT}}/b^{\mathrm{IN}}$ differ only by case and font.
- propose: rename written set `\mathrm{wr}(t,\sigma)`; horizon `m`; rename `Guard` pair (`\fbGuard` to `\mathsf{gv}`); rename $\bot_{\mathrm{unr}}$ to $\top_{\mathrm{unr}}$ or `\mathsf{unr}` with a sentence that it is the lattice top; define AT once as a syntactic set with assumption `Init` addresses $\subseteq$ AT.

### Baseline definition: prefix runs and the forward-only claim
- kind: unclear
- severity: should
- where: `fbproof.tex` lines 91-93, 180-185, 190-203; `RD1`, `DD1`
- issue:
  - A run may be finite, so every finite prefix is a run. For a prefix of length $i+1$, $\fbDL^{k}_{i}$ with horizon $i$ is $\emptyset$, so $\mathcal{C}_{\mathrm{in}}(n)$ always contains the all-$\star$ state. Soundness still holds (purge-closure), but "purged at the earliest point it ceases to be useful" and "ideal world" no longer describe the set.
  - Line 202 says forward-only gives $\fbDL_i=\fbVar$ and the standard semantics. That is not an instance of `def:fb.purged`, whose $\fbDL_i$ comes from $\mathsf{G}$ and is not $\fbVar$. The later remark (line 534) states the intent correctly.
  - DD1 puts the unreachable element in the baseline; the appendix puts it only in the abstract domain (F1). The baseline has no such element.
  - `lem:fb.dep` is never cited, so nothing links the baseline to "root behaviour is unchanged by purging". RD1 "well-defined" holds, "meaningful baseline" is unargued.
- propose: define runs as maximal (terminated, stuck, or infinite) or state that prefixes are allowed and the all-$\star$ member is harmless. Reword line 202 as a limiting case. Cite `lem:fb.dep` in the overview as the reason the purge is harmless, or drop it. Fix DD1 wording.

### Implicit hypotheses in the step lemma (no-fault stores, view shape)
- kind: evidence-gap
- severity: should
- where: `fbproof.tex` lines 88-90, 427-433 (`lem:fb.step`(a) store case), 407-409, 455-465; `RD2`
- issue:
  - "No faults" says `*x = y` with a non-address in $x$ does nothing. Case (a) for stores assumes $p=\sigma(z)\in\fbAT$ and builds an exact witness `p = w`; the non-address case, and a pointee view that has no witness for it, are not treated.
  - `x = $\top$` is not in the paper's restricted views (excerpt: `def:restricted.view`), so F5 "accepts every restricted view" does not cover it and $\Theta^s$ is undefined for it. The appendix adds F5's second clause, but does not say it extends the restricted views.
  - `table tab:fb.G` row `x = *y` uses $\sigma(y)$ as a variable with no statement for the non-address case (caption says "if it is an address").
- propose: add the non-address case to the store and load arguments (one sentence each, state the nop case), or assume `\sigma(z)\in AT` as a listed assumption. State that `x = $\top$` extends the restricted views.

### Termination theorem: hypotheses and widening claim
- kind: partial-rd
- severity: should
- where: `fbproof.tex` lines 598-621; `RD4`
- issue:
  - States "Assume (F1)-(F6)" but the proof uses only monotonicity (F3-F5, `thm:fb.monotone`), DCC, finiteness of liveness.
  - Widening: "every update is weaker than the transfer value, so (S1)-(S3) hold" needs the widening point set (all nodes or loop heads) and a stable final state; neither is stated. Soundness for any solution is correct and carries RD4's second half.
  - "for every fair order" mixes chaotic iteration with lock-step schedules without a definition of fair.
- propose: restate hypotheses as exactly those used, name the widening placement as an assumption, define fair in one sentence. Keep the MFP-for-any-solution argument.

### Excerpt gloss of `eq:sv.sound` points the wrong way
- kind: evidence-gap
- severity: should
- where: `artifacts/span-facts-excerpt.md` "Theta, restricted views", `fbproof.tex` F4 (line 234-244)
- issue:
  - Excerpt writes `unin(gamma_j(v_j)) superset Theta^s(...)`. In `sv.tex` the relation is `\cConcStronger` ("stronger"), i.e. $\gamma\subseteq\Theta$. F4 uses $\subseteq$-direction (state in $\gamma$ implies state in $\Theta$). `fbproof.tex` is right; the excerpt is the ambiguous copy.
  - RD6 relies on the excerpt as the copied-facts artifact; a reader checking F4 against it sees a contradiction.
- propose: change the excerpt to "gamma strictly stronger-or-equal (subset) than Theta"; apply the same to `eq:policy.sound`.

### Augmentation text differs from the user note
- kind: unclear
- severity: should
- where: `fbproof.tex` lines 72-83; `notes-by-user.md` first bullet
- issue:
  - Note: `x = x` only after statements with $x$ in the RHS only. Appendix: after every variable the statement "reads syntactically but does not assign", and "pointer, address and condition variables count as read".
  - For `*z = w`, $z$ is on the left-hand side in the note's sense, so the appendix inserts nodes the note excludes. For `x = &y`, `y` is not read at all.
  - The proofs only use that `x = x` is a plain assignment, so the choice affects precision, not soundness. Reader still cannot tell which rule the user wants.
- propose: `clarify: should x = x follow *z = w (pointer z) and x = &y (y)? State the rule in one list and say it affects precision only.`

## RD verdicts
- RD1 (must): met with caveats; prefix runs and forward-only wording (finding "Baseline definition"); `DD1` wording differs from the file. Evidence: build only.
- RD2 (must): met; `thm:fb.sound`, `lem:fb.step`, `cor:fb.live`, `cor:fb.baseline` present and the induction is well-founded. Implicit hypotheses (non-address stores, "accepts", `Theta`) are partial; evidence build only.
- RD3 (must): partial; dead-view case is argued (F3 dominance, line 583). `pi_LV(emptyset)` contradicts `lem:fb.lvmono`(iii).
- RD4 (must): met for MFP and any-solution soundness; widening argument partial.
- RD5 (should): met. Points-to instance, CP/interval sketch, checklist and slide example are present. Points-to (F2) is stated as "usual transfer functions", not proved.
- RD6 (must): partial and untestable as worded. Assumptions not consolidated; first-use order broken; overview present but not terms-first. Does not cover consistency, symbol-order or overview requirements; propose RD6-RD9.
- RD6 adequacy for user points: no. (1) consistency has no RD/TC. (2) is a TC6 clause only. (3) is nowhere.
