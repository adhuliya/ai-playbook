# Forward-backward proof (soundness, monotonicity, termination)

| Key | Value |
|---|---|
| status | Planning |
| kind | full |
| stage | design |
| conventions | pending |
| review-comments | on |
| continue | auto |
| slug | forward-backward-proof |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | draft appendix written unattended; awaiting user review |

# Goal

Rigorous, simple proof that forward-backward SPAN (forward analyses paired with strong liveness) is sound, monotone and terminating, against a well-defined purged collecting semantics. Worked pair: points-to + strong liveness; CP/intervals via a checklist.

# Scope

Appendix section `fbproof.tex` (`sec:fb-proof`), hooked in `main.tex` after Proofs; pointer in `proof.tex`. Intraprocedural; roots `assume`/`use`; no faults. Supersedes the two-stage sketch (`sec:fb-proof-outline`).

# Background and Special Notes

- See `spec-req-def.md`, `spec-design-choices.md`, `artifacts/span-facts-excerpt.md` (REF1).
- Dead assignment = view `x=T` via inserted `x=x` nodes (old `filter(x)` retired).

# Current Design

See `spec-design.md`.

# Current Plan

Draft `fbproof.tex` (done, builds clean, 0 undefined refs). User reviews; revise lemmas and assumptions.

# Milestones

- [x] M1: Draft appendix `fbproof.tex`
  Writes the proof appendix and hooks it into `main.tex` and `proof.tex`.
  - reads: RD1, RD2, RD3, RD4, RD5, RD6
  - tests:
    - build: `fbproof.tex` compiles with 0 undefined refs
  - evidence:
    - `make` (log `main.log`)

# Next Steps

1. Run `apply-review` to apply RU1 (21 points: 3 user, 16 agent-review, accepted).
2. User reviews appendix; decide flagged assumptions (`spec-design-choices.md` DC6-DC9).
