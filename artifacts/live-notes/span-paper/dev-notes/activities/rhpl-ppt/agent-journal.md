# Journal

## Created: RHPL 2026 SPAN presentation (→ Planning)
- goal: ~20-min PDF Beamer talk on SPAN for RHPL; outline from misc/rhpl-ppt.md; content from main.tex tree
- next: start-building after user confirms plan; resolve cited-context copy choices

## Building: start-building (Planning → Active)
- cited: a+b+d — copy `misc/rhpl-ppt.md` → `artifacts/rhpl-ppt.md`; paper digest stays in `artifacts/agent-notes.md`; defence deck context-only
- next: scaffold `rhpl2026-ppt/` with latexmk Makefile; author outline slides

## Review: RU1 closed (Active)
- points: motivating example figure; SCP accepted wording; trimmed PTA+LV + constants + performance tables (omit def-use)
- planned → M2 then applied on M2

## Milestone: M2 Apply RU1 (Active)
- motivating code+CFG; thank-you “Accepted at SCP”; trimmed PTA+LV / constants / performance tables
- evidence: `cd rhpl2026-ppt && make` → main.pdf
- next: finish M1 outline-check

## Replan: 15-minute speaking length (Active → Planning)
- why: RU2.14 changes the talk from 20 minutes including questions to 15 minutes of speaking, questions extra
- changed: RD1, Goal, Scope, DD2, DC06, CONV1, REF1, M4
- next: `start-building`

## Building: start-building (Planning → Active)
- next: M4, shorten the main talk so it can be spoken in 15 minutes

## Milestone: M4 fit 15-minute speaking (Active)
- dropped the outline frame; merged the interval setup and the policy intro; shortened the result captions
- evidence: `cd rhpl2026-ppt && make` → 39-page `main.pdf`; thank-you on page 36; backups on pages 37–39
- next: `continue` for the M1 outline-check; RU2.14 still needs `apply-review`

## Review: RU2 closed (Active)
- RU2.14 applied after the replan and M4; no new deck edit
- IDs: RD1, DD2, DC06, CONV1, M4
- next: M1 outline-check

## Milestone: M1 outline check (Active)
- starter beats present; reviewed order places results last and cascading plus Lerner before novelty
- evidence: `cd rhpl2026-ppt && make` → 39-page `main.pdf`
- next: `mark-completed`

## Review: RU3 closed (Active)
- CFG animation, Collaboration titles, one color per analysis, and the 15-minute fit
- planned → M5
- next: build the three example animations

## Milestone: M5 CFG example animations (Active)
- interval, live-variables, and journal walks now animate a colored CFG with facts, views, and computed facts
- evidence: `cd rhpl2026-ppt && make` → 40-page `main.pdf`; thank-you on page 37
- next: `mark-completed`
