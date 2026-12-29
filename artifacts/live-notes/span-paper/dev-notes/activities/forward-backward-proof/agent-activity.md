# Forward-backward proof (soundness, monotonicity, termination)

| Key | Value |
|---|---|
| status | Active |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | forward-backward-proof |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | building M2 inline; one file, so no split into jobs |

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

M1 drafted `fbproof.tex` (done). RU1 found proof defects and asked for notation, assumptions, and a terms-first overview. M2 applies RU1 to `fbproof.tex` after the gates.

# Milestones

- [x] M1: Draft appendix `fbproof.tex`
  Writes the proof appendix and hooks it into `main.tex` and `proof.tex`.
  - reads: RD1, RD2, RD3, RD4, RD5, RD6
  - tests:
    - build: `fbproof.tex` compiles with 0 undefined refs
  - evidence:
    - `make` (log `main.log`)

- [x] M2: Apply RU1 (review milestone)
  Edits the paper's proof appendix `fbproof.tex` to fix the defects the review found, define notation and assumptions in one place, and add the terms-first overview. Also writes the cross-hypothesis report next to the activity artifacts.
  - reads: RD1, RD2, RD3, RD4, RD5, RD6, RD7, RD8, RD9, DD1, DD2, DD3, DD4, DD5, DD6, DD7, DD8
  - [x] Proof fixes: purged-guard view and F4, LV policy pass-through, `x=T` on states, no-null assumption, step-lemma text, address-taken precondition (RU1.4, RU1.5, RU1.6, RU1.7, RU1.14, RU1.17)
  - [x] Solution boundary, termination hypotheses, baseline wording (RU1.13, RU1.16)
  - [x] Notation block, symbol renames, standing-assumptions list, `d=top` note (RU1.2, RU1.8, RU1.9, RU1.15, RU1.18)
  - [x] Terms-first overview citing every result (RU1.3, RU1.10)
  - [x] Consistency verification of the result (RU1.1)
  - tests:
    - read-through log: TC1-TC5 cases (reader, defects found)
    - assumptions list check: TC6
    - notation table check: TC7
    - overview citation check: TC8
    - consistency report: TC9
  - evidence:
    - `make` (clean build, 0 undefined refs)

# Next Steps

1. M2 done. Prompt: `mark-completed`. Confirm A5, A6, A10 (`fbproof.tex`).
