# Plan Outline

This activity writes a rigorous, simple proof that forward-backward SPAN is sound, monotone, and terminating. It targets a purged collecting semantics as the baseline. The appendix `fbproof.tex` (`sec:fb-proof`) proves one forward step lemma over static `b`-restricted runs, then derives the dynamic purge as a corollary. Points-to with strong liveness is the worked pair. The final check is a clean build with no undefined references and a user review of the flagged assumptions.

- Draft (details: `agent-activity.md` `# Plan`)
  - Draft `fbproof.tex`: lemmas for soundness, monotonicity, termination; builds clean.
- Review (details: `agent-activity.md` `# Plan`)
  - User reviews the appendix and decides the flagged assumptions (DC6–DC9).
- Decisions: purge baseline with proof via static runs (DC1, DC2); dead assignment as `x=T` view (DC3); intraprocedural only (DC10), which rules out relational-domain lifting.
- More: `agent-activity.md` `# Plan`
