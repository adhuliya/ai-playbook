# Consistency report (TC9, RU1.1)

Source: `fbproof.tex` (line numbers at M2 build). Build: `make`, 0 undefined refs, 0 multiply defined labels, 0 LaTeX errors.

| Hypothesis | Defined | Used by |
|---|---|---|
| F1 | 339 | 363, 405, 560, 611, 631, 659, 797 |
| F2 | 370 | 610, 797 |
| F3 | 374 | 743, 757-783 (dominance of dead assignment) |
| F4 | 378 | 560, 567, 602, 761, 772 |
| F5 | 399 | 618, 743, 754, 782, 797 |
| F6 | 403 | 405, 654, 798 |
| S1 | 476 | 503, 578, 634 |
| S2 | 478 | 656, 669 |
| S3 | 480 | 654 |
| eq:sv.sound | 396 | step lemma (a)/(b) |
| eq:sv.monotone | 382 | 775, 787 (thm:fb.monotone) |
| eq:policy.monotone | 401 | 776 |
| eq:policy.sound | 402 | step lemma |
| A1 | 152 | augmentation, 199-210 |
| A2 | 155 | 216, 292 |
| A3 | 158 | 797 |
| A4 | 160 | 228, 590 |
| A5 | 162 | 718 |
| A6 | 166 | (to confirm) |
| A7 | 170 | 797 |
| A8 | 173 | 485 |
| A9 | 175 | 804 |
| A10 | 176 | 719, 808 (monotonicity only) |

Findings:
- Every hypothesis has a use line; no unused F or S hypothesis.
- Soundness uses F1-F6, A1-A4, A5; it does not use A10.
- Monotonicity and order independence use F3, eq:sv.monotone, eq:policy.monotone, A10 (guard-live).
- Termination (i) uses A7-A9 and S1-S3 only; no monotonicity.

Deviation from user decision (purged guard): view `{s}` is sound, but V is then anti-monotone between blind and non-blind facts. Hence monotonicity is proved for guard-live tuples; dead assignments are covered by F3. A10 is flagged to confirm.

Open, to confirm by user: A5, A6, A10.
