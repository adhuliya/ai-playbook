# `imported-learning`

Mode: any.

Reads: policy/contracts.md, policy/planning-quality-bar.md, templates.md

Adopt a `learning.md` + `journal.md` brought from elsewhere (and `conventions.md`
/ track files when present).

1. Locate the pair (ask if ambiguous); treat files as sole truth; bring
   `conventions.md`, `doc.md`, `tutor.md` if they accompany them.
2. Read `learning.md` fully, then track files if present, then recent
   `journal.md`, then `conventions.md` if present.
3. Migrate legacy shape if needed: drop global `status` from `learning.md`; move
   Curriculum/Milestones/Mastery/Mental Models into `tutor.md` and Topic Docs
   registry into `doc.md` when those sections still live in `learning.md`.
4. Verify progress: re-pose a sample of milestone evidence; note mastery drift.
5. Orientation summary: goal, foundations, track statuses, claimed vs verified
   mastery, covered vs remaining, gaps, next action; note conventions highlights
   if any.
6. Place under `<learning-root>/<slug>/`, reconcile drift. If tutor track exists
   without approval, set `tutor.md` `status` to `Planning` (or `Approved` if
   approved now). Seed default `conventions.md` stub only if none arrived.
   Dated import journal entry. Do not run a tutor session until `approve-plan`.
7. **Ask-mode** if mode unset: ask which mode; propose `topic-doc`; load pack on
   confirm.
