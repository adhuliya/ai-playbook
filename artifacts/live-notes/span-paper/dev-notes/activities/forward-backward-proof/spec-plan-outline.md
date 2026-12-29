# Plan Outline

This activity writes a rigorous, simple proof that forward-backward SPAN is sound, monotone, and terminating. It targets a purged collecting semantics as the baseline. The appendix `fbproof.tex` proves one forward step lemma over static restricted runs, then derives the dynamic purge as a corollary. Points-to with strong liveness is the worked pair. The draft exists. A review found defects in two views and the liveness policy, and asked for one notation block, one assumptions list, and a terms-first overview that cites every result. The final check is a clean build, a read-through log, and a cross-hypothesis consistency report.

- Draft (details: `agent-activity.md` M1)
  - M1: draft appendix `fbproof.tex` — build only; done
- Apply the review (details: `agent-activity.md` M2)
  - M2: fix the proof, define notation and assumptions in one place, add the overview — tests: assumptions check, notation check, overview citation check, consistency report; evidence: `make`
- Decisions: purge baseline proved through static runs; a blind guard gets the view `{s}`, so monotonicity is proved for guard-live tuples (assumption A10); the unreachable element lives in the abstract domain, so the paper's `d=⊤` tests read as unreachable tests in the appendix only; intraprocedural scope, which rules out relational-domain lifting.
- More: `agent-activity.md` `# Current Plan`
