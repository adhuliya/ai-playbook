# Update cadence

Records are for durability, not a live log.

During Planning, write a settled RD, Design Decision, design fact, or plan
fact in the same turn it becomes clear. Do not hold it only in chat for a
later checkpoint. An important fleeting note with no home yet follows
**Agent notes**.

- `agent-activity.md`: on a scope, design, or plan change, a milestone reached, a
  blocker, and before pause, complete, or handoff. Update a milestone's
  `reads:` line in that same edit. A checked milestone also appends a
  `Milestone` event.
- `spec-plan-outline.md`: in the same edit as any change to `# Current Plan` or
  `# Milestones` (**Plan outline**).
- `spec-design.md` (**Design document**): in the same edit as any Current
  Design or `DD<n>` change, whenever a Design Decision is added or
  superseded, when the Test Plan grows with the milestones, and whenever a
  milestone is
  checked (flip its Traceability tags `planned for` → `done by`, or the
  activity's chosen term, and fill Paths). Always sync it before pause,
  complete, or handoff, like `agent-activity.md`, except an inflight
  `pause-work` (below).
- RD whenever requirements change; it must be current before `approve-plan`.
- Design Decisions when an important choice is made, including a
  reinvention noted in a job report at the milestone checkpoint
  (**Engineering while focused**).
- Conventions (rules and Setup) when observed, confirmed, or tightened.
- `references.md`: when a source is cited or refreshed (**References**).
- `activities.md`: **Catalog**. `agent-journal.md`: **Journal policy**.
- `reviews.md`: when points change, follow **Reviews** (where points go).
- Always sync before `pause-work`, `mark-completed`, or handoff. Skip
  that sync when `pause-work` runs while `inflight.md` exists
  (**Inflight pipelines**).
- After user edits to activity files, run the **Consistency check**.
