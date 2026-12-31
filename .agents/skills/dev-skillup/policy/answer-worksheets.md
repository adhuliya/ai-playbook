# Answer worksheets

Pre-written markdown for graded `learn-session` and `quiz-me`. Agent writes
prompts; learner fills **Your answer:** blocks.

| Kind | Worksheet | Graded artifact |
|------|-----------|-----------------|
| Session | `knowledge/artifacts/sessions/<YYYY-MM-DD>-<topic>-worksheet.md` | `…/<YYYY-MM-DD>-<topic>.md` |
| Quiz | `knowledge/artifacts/quizzes/<YYYY-MM-DD>-<topic>-worksheet.md` | `…/<YYYY-MM-DD>-<topic>.md` |

**Workflow (MUST):**

1. After teaching the mental model (session) or scoping the quiz, write the
   worksheet with stable item IDs matching the grade table.
2. Tell the learner the repo-relative path; they edit and reply when done.
3. Grade from the filled worksheet; record scores in the graded artifact.
4. Do **not** ask for a blank file the learner invents, and do **not** rely on
   chat-only answers for multi-item graded work.

**Hands-on code:** pair with `practice/<step-slug>/` when the step includes
`complete-the-code` or `from-scratch`; prose answers stay in the worksheet.

Template: [`templates.md`](../templates.md) — `*-worksheet.md`.

Grading rubric (0–5): 0 no attempt · 1 major gaps · 2 partial · 3 correct with
help · 4 correct, minor slips · 5 fluent and correct. Advance mastery only on
repeated ≥4 evidence.
