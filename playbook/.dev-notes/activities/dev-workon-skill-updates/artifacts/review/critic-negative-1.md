# Critic negative

## Findings

### Ordinary feedback still demands a replan gate
- kind: contradiction
- severity: must
- where: `.agents/skills/dev-workon/commands/feedback.md`, `.agents/skills/dev-workon/policy/material-change.md`
- issue: The feedback route requires an explicit replan or sibling gate for scope changes even in initial Planning; the material-change rule allows direct changes before the plan gate. Plain-language feedback takes the conflicting route.
- propose: Route feedback scope changes to **Material-change** instead of requiring a gate unconditionally.

### Initial Planning cannot be distinguished from a reopened plan
- kind: resume-hole
- severity: must
- where: `.agents/skills/dev-workon/policy/material-change.md`, `.agents/skills/dev-workon/commands/replan-work.md`
- issue: The rule depends on whether `approve-plan` or `start-building` has ever happened, but a replanned activity can return to Planning without a documented header marker of that history. A resumed agent cannot reliably select the correct gate from current state alone.
- propose: Define a durable or reliably readable gate-history source and require its use when deciding whether Planning is initial.

### Intake can ask for information already provided
- kind: contradiction
- severity: must
- where: `.agents/skills/dev-workon/policy/split-planning.md`, `.agents/skills/dev-workon/policy/grill.md`
- issue: Intake orders “Ask what work the user wants” for every plan even if the request supplies it; Grill orders meaningful questions and exploration first. A clear request can trigger a repetitive question rather than the agreed final invitation.
- propose: Ask for the work only when it is not already understood; otherwise state the understanding and ask whether anything more should be added.

### `god-speed` cannot operate in an inflight review
- kind: contradiction
- severity: must
- where: `.agents/skills/dev-workon/commands/god-speed.md`, `.agents/skills/dev-workon/always.md`
- issue: `god-speed` claims any status and review cycle, but the inflight stop permits only named pipeline steps, help, query toggles, pause, resume, and reads. An active review interview with `artifacts/inflight.md` cannot accept `god-speed` under that rule.
- propose: Specify whether `god-speed` may join an inflight pipeline and how its assumptions are recorded without bypassing gates or pipeline restrictions.

### Assumptions may be removed before user review
- kind: partial-rd
- severity: must
- where: `.agents/skills/dev-workon/commands/god-speed.md`, `.agents/skills/dev-workon/policy/reviews.md`
- issue: `god-speed` stores consequential assumptions in `agent-notes.md`, where the review policy treats `working:` as scratch and says to promote settled facts and remove empty scratch. The command does not assign a durable note category or say when user review clears it.
- propose: Define a persisted pending-review category and its promotion or removal rule, and point resume and review flows to it.

### Permission instruction applies to every tool run
- kind: replaceable
- severity: should
- where: `.agents/skills/dev-workon/policy/tool-usage.md`
- issue: A Codex-specific permission paragraph is always loaded for tool runs, including non-Codex tasks and tasks that never edit `.agents`; its explanation also repeats sandbox concepts unrelated to ordinary diagnostics.
- propose: Move or condense the guidance into the relevant skill-editing or blocked-write path, retaining the supported narrow override and protected `.git` behavior.

### Review-scope wording repeats distinctions
- kind: redundant
- severity: should
- where: `.agents/skills/dev-workon/policy/split-planning.md`
- issue: The intake and composable-guidance sections separately instruct clarification of meaningful or consequential unknowns, and separately describe milestone evidence. Their overlap adds reading cost to every planning route.
- propose: Keep the interview contract in **Grill** and retain a single milestone-evidence instruction, using short cross-references elsewhere.
