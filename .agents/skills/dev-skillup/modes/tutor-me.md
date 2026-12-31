# Mode pack — tutor-me

Load only after the learner confirms `tutor-me` (ask-mode). Owns the **tutor
track** (`tutor.md` + session/quiz/mastery flow). Shared Goal / Foundations /
References stay in `learning.md`. Soft sync with docs is user-driven only — do
not auto-offer or auto-rewrite the other track.

## Track file (`tutor.md`)

Create on first confirm of this mode if missing. Status: `Planning` |
`Approved` | `Active` | `Maintaining` | `Paused`. Seed from `templates.md` —
`tutor.md`. Curriculum/Milestones/Mastery/Mental Models catalog and tutor Next
Steps live here. `pause-work` sets `Paused` on this file only.

## Keywords (this mode)

`approve-plan`, `learn-session`, `quiz-me`, `review-progress`,
`create-cheatsheet`, `replan-learning`. Wrong-mode: refuse and prompt `tutor-me`
or `help`.

## Gates

- `learn-session` needs `approve-plan` (status `Approved` or later) and is
  blocked while this track is `Paused` until `resume-work`.
- Thin/missing curriculum on enter: run Planning quality bar, then require
  `approve-plan` before the first session.

## Procedure

- Planning / replan: [`policy/planning-quality-bar.md`](../policy/planning-quality-bar.md)
- Worksheets + grading: [`policy/answer-worksheets.md`](../policy/answer-worksheets.md)
- Knowledge growth: [`policy/knowledge-library.md`](../policy/knowledge-library.md)
- Project Lab (when bound): [`policy/project-lab.md`](../policy/project-lab.md)
- Shapes: [`templates.md`](../templates.md)
- Sessions follow SKILL.md **Learning principles** (+ `conventions.md` when
  present). Every session includes graded practice; mastery is evidence-gated.

## Boundaries

- Project Lab locate/trace/patch and guide-spine work live primarily here.
- Topic Docs under `docs/` are authored in `topic-doc` mode; do not silently
  rewrite chapters from tutor sessions.
