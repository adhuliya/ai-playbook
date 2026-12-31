# `resume-work`

Read the header and the available summaries. When history is needed, run `sh .agents/skills/dev-workon/scripts/journal-tail.sh <activity-directory>`. In a validated aggregate parent only, read `policy/parent-branch-context.md` before giving branch/workset guidance. Use inflight metadata for waiting, abandonment, or the safe parent completion step. Never relaunch unfinished work automatically on abandonment.

- Paused or Blocked: summarize current state and ask to confirm restoration, including that a blocker is resolved. Restore valid `prior:` and journal. Resume any saved open question before a gate. Show next keyword for the restored state.
- Planning, Approved, or Active: reload context and report the header's `Next:` without changing status. If missing or superseded by a stop, use `policy/help-next.md`.
- Complete: ask about the issue and determine scope. Independent or major work goes to explicit `create-sibling`. After confirmation, minor work on the same slug reopens to Planning. Keep checked evidence, append delta milestones, and suggest reusing prior evidence. Use full planning when unclear unless the user explicitly chose thin. Journal and prompt the planning gate.

Use **Journal policy** for status changes and update the `Next:` header line.
