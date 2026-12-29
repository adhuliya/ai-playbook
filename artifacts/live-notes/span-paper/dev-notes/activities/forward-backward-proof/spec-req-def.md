# Requirements

## Problem: forward-backward proof

No rigorous proof that forward-backward SPAN (forward analysis + strong liveness) is sound, monotone, terminating; existing appendix is a rough two-stage sketch.

- RD1 (must): well-defined purged collecting semantics as baseline, analysis-independent.
- RD2 (must): soundness of forward facts w.r.t. RD1; liveness soundness as corollary.
- RD3 (must): monotonicity of composite flow function incl. dead-view case.
- RD4 (must): termination/MFP; soundness for any solution (widening).
- RD5 (should): worked on points-to; checklist for CP/intervals; example from slides.
- RD6 (must): explicit assumptions in one list; design choices the user must confirm (DC7-DC9, DC14) marked "to confirm". Used facts are copied into `artifacts/span-facts-excerpt.md` (REF1). revised-by: RU1.11
- RD7 (must): every symbol, function, and view-related term is defined at or before first use in `fbproof.tex`, in one notation block. Source: RU1.2, RU1.8.
- RD8 (must): an intuitive overview section, terms first, cites every main lemma, theorem, and corollary, with little formalism; the reader sees the logical flow. Source: RU1.3, RU1.10.
- RD9 (must): definitions, hypotheses, and instances agree; a written report maps each hypothesis to the lines that use it. Source: RU1.1.
