# Review report

## Evidence
- scope: milestones M2
- env: ready
- M2: fail — the wording check found ambiguous intake and gate-history rules; `git diff --check` and the estimated token budget passed.

## Proposals

### Route initial-planning feedback consistently
- severity: must
- where: `.agents/skills/dev-workon/commands/feedback.md`, `.agents/skills/dev-workon/policy/material-change.md`
- change: Route scope changes in feedback through **Material-change**, including direct initial-planning updates.
- why: Feedback currently requires a replan or sibling even when initial Planning permits direct changes.
- from: negative
- keep: none

### Make gate history available after resuming
- severity: must
- where: `.agents/skills/dev-workon/policy/material-change.md`, `.agents/skills/dev-workon/commands/replan-work.md`
- change: Define a durable or reliably readable source for whether the plan gate was crossed, and consult it when Planning resumes.
- why: Current status alone cannot distinguish initial Planning from a return to Planning after approval or building.
- from: tests
- keep: none

### Avoid repeating the user's stated request
- severity: must
- where: `.agents/skills/dev-workon/policy/split-planning.md`, `.agents/skills/dev-workon/policy/grill.md`
- change: Ask what work is wanted when unknown; otherwise state the understanding and invite additions after any meaningful clarification.
- why: An unconditional intake question can repeat a complete request and conflicts with the meaningful-question rule.
- from: tests
- keep: honored `Shared interview closure`

### Define god-speed during inflight reviews
- severity: must
- where: `.agents/skills/dev-workon/commands/god-speed.md`, `.agents/skills/dev-workon/always.md`
- change: Define how `god-speed` interacts with an inflight review and its assumption recording while preserving pipeline restrictions and gates.
- why: The command offers review-cycle use at any status, but the inflight stop does not list it among permitted actions.
- from: negative
- keep: honored `Independent decisions retain gates`

### Retain assumptions for user review
- severity: must
- where: `.agents/skills/dev-workon/commands/god-speed.md`, `.agents/skills/dev-workon/policy/reviews.md`
- change: Define where consequential assumptions remain pending user review and how resume or review resolves them.
- why: The command uses scratch notes without specifying how assumptions remain available until reviewed.
- from: negative
- keep: honored `Independent decisions retain gates`

### Move or condense Codex permission guidance
- severity: should
- where: `.agents/skills/dev-workon/policy/tool-usage.md`
- change: Place concise permission guidance on the relevant skill-editing or blocked-write path, retaining the narrow `.agents` override and protected `.git` behavior.
- why: Every tool run loads Codex-specific guidance even when the task does not edit protected files.
- from: negative
- keep: none

### Consolidate planning instructions
- severity: should
- where: `.agents/skills/dev-workon/policy/split-planning.md`
- change: Keep the interview contract in **Grill** and consolidate overlapping milestone-evidence instructions with short references.
- why: Repeated clarification and evidence instructions increase the planning route's reading cost.
- from: negative
- keep: honored `Shared interview closure`
