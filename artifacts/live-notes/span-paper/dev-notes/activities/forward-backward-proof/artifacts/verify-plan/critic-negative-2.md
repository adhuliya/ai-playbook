# Critic negative
## Findings
### Purged pointer gives empty pointee view; F4 non-empty clause fails for points-to
- kind: contradiction
- severity: must
- where: `DC6`, `DD1`, `fbproof.tex` (F4) "returns `\emptyset` only on `\fbunr`"; `lem:fb.step` Preparation, (a) case `x = *y` with `x \notin B_out`, (b) third witness bullet; `sec:fb.instances` points-to (F4)
- issue:
  - Instance sets purged `d[y] = \emptyset` (`F_{x=\top}(d) = d[x \mapsto \emptyset]`). `algo:sv.pta` (`sv.tex`) returns `{x = u | u \in d[y]}` for `x = *y`, so `d[y] = \emptyset` with `d \ne \fbunr` returns the empty view. Same for `*z = w` with `d[z] = \emptyset`. F4 says the empty view occurs only on `\fbunr`; the instance never checks this clause, and it is false.
  - Failing run: `y = &a; p = y; q = *y; use(r)` with `p`, `q` dead. Augmented node `y = y` after `p = y` sees `y` dead, so `d[y] := \emptyset`. Then `q = *y` (`q` dead, so `y` not live, so `\texttt{y}` not in `B_in`) gets the empty view; `F_\emptyset = \fbunr`, so `X_OUT` is `\fbunr` and everything after is unreachable. Unsound, and `lem:fb.step` hides it: Preparation assumes non-empty views, the third witness bullet picks `t^* \in W_j` from an empty `W_j`, and (a) assumes every assignment flow function contains `B_out \setminus {x}` (the empty view's does not). Liveness is hit too: `\pi_{LV}(s,\emptyset)` is `\emptyset`, so `b_IN` can drop live variables.
  - The guard form of F4 itself stays true (vacuous when the guard is not in `B`); only the non-empty clause and its three uses break.
- propose: in the points-to instance and in checklist item (iii), require the view generator to return `{s}` when the guard variable's fact is purged-only (`d[y] = \emptyset`, `d[z] = \emptyset`), and prove F4 for that rule. Restate the F4 clause as: `V_k(s,d) = \emptyset` only if `\gamma_k(d) = \emptyset`, and add it to the instance check. Add this case (dead statement, dead pointer) to the points-to worked check. Keep `\fbunr` (DC6): the fix does not remove the need for it.

### DC6 changes `algo:sv.pta` but is recorded only as an implementation note
- kind: evidence-gap
- severity: should
- where: `DC6`, `fbproof.tex` (F1) and `sec:fb.instances` points-to (F1), `sv.tex` `algo:sv.pta` test `d = \top`
- issue:
  - In the paper, `d = \top` is the lattice top (all per-variable sets empty, join is pointwise intersection). Under purge-closed `\gamma`, the all-`\emptyset` map is the all-purged fact, so the paper's "top" test must become an `\fbunr` test. This reinterprets existing algorithms and the initial fact of the paper, not only a flagged assumption.
  - Text says only "requirement on the implementation"; no `DD` entry or checklist item says the paper's `algo:sv.pta`/`algo:sv.ia` tests change. The DC6 flag is correct and needed (the empty view must mean unreachable), but its scope is understated.
- propose: add one sentence in `sec:fb.instances` naming `algo:sv.pta` and `algo:sv.ia` (`d = \top` becomes `d = \fbunr`), and add the same to DD1/DC6 text for the user's decision.

### Termination theorem assumes all of F1-F6
- kind: replaceable
- severity: should
- where: `DD2`, `fbproof.tex` `thm:fb.termination`, `RD4`
- issue:
  - Proof uses monotone `\Phi_n` (F3-F5 monotone parts), DCC and finite liveness lattice only. Soundness obligations F1, F2, F6 and the soundness form of F4 are not used. A designer who only needs termination must still prove them.
  - "MFP is a solution" needs only (S1)-(S3), which are definitional.
- propose: state hypothesis as "Assume the monotonicity parts of (F3)-(F5)" and drop F1, F2, F6 from `thm:fb.termination`. Keeps RD4 independent of RD2.

### Address-taken set and `Init` assumption is unflagged
- kind: evidence-gap
- severity: should
- where: `DC8`, `fbproof.tex` "Standard states and runs" (`AT`), `tab:fb.LV` rows `x = *y`, `*z = w`, `lem:fb.step` (a)
- issue:
  - Soundness of liveness needs: every address in `Init` and every address a run produces is in `AT`, and `AT` is the set the analysis uses. The text gives this as a definitional sentence, not as a numbered assumption. If `Init` holds the address of a variable outside `AT`, (a) fails for `x = *y` and `*z = w`.
  - DC8 mentions address-taken variables for liveness but not this precondition on `Init`; (F6) covers forward facts only.
- propose: add an item (F7) or a boundary assumption: `Init` and runs produce addresses only of variables in `AT`, with `AT` the set used in `tab:fb.LV`. Cite it in DC8.

### Augmentation rule is wider than the user's rule and DD3 omits it
- kind: convention-fight
- severity: should
- where: `DD3`, `DC3`, `notes-by-user.md` ("`x=x` only after statements with x in RHS only"), `fbproof.tex` "Augmentation"
- issue:
  - Text inserts `x = x` for every variable the statement "reads syntactically but does not assign", including the pointer `z` in `*z = w` (on the left side), condition variables and the argument of `use(x)`. The note limits it to variables in the right-hand side only. The DD3 summary records no augmentation rule at all.
  - Wider insertion is sound (identity node) but changes which variables can be purged; user may disagree.
- propose: add the augmentation rule and its scope to DD3/DC3 for user confirmation, or restrict the text to the note's rule and state `z` of `*z = w` stays in forward facts.

### Forward policies and view order for `x = \top` are narrower or looser than F5 claims
- kind: unclear
- severity: should
- where: `DD4`, `fbproof.tex` (F5), `thm:fb.monotone` liveness-producer case, `eq:policy.sound` (dropped)
- issue:
  - F5 limits `\pi_k` to accept-or-reject (`{s}`), narrower than the paper's policies; `eq:policy.sound` is not in the F-list and is not used. Narrowing and drop are not flagged in any DC.
  - F5 says `\pi_k` is monotone by `eq:policy.monotone`, but that order is defined through `\Theta^s`, which has no case for `\{x = \top\}`. The proof avoids the gap by the two-case argument in `lem:fb.lvmono`(i), so F5's monotonicity claim for `x = \top` is unused but unclear.
- propose: say in F5 that the forward policy is the identity or `{s}`, and that monotonicity is required only for restricted views (not `x = \top`). Record the narrowing in DD4.
