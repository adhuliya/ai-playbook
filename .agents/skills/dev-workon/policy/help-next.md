# Next action by state

| State | Next actions |
|---|---|
| Query mode on | Read and ask freely. `no-query-work` to allow edits. |
| Pipeline in flight | `pause-work` keeps the pipeline. Next is `resume-work`. Or wait, or ask to abandon. |
| Fix cycle `open` | Review its points in the open `reviews/RU<n>.md`; then `apply-review` (applies drift fixes first). `Paused` or `Blocked` still needs `resume-work`. |
| Regular cycle `open` | Add or edit points, then `apply-review`. `Paused` or `Blocked` still needs `resume-work`. After it closes: requirements names `requirements-ok`, a deeper design names `approve-plan`, and a short design names `start-building`. |
| No focused activity | Name an activity to switch to it, describe new work to create one, or `capture-work` for work already started outside workon. |
| `Planning`, `stage: requirements` | Answer open questions. Review RD and the Problem header. Then `requirements-ok`. The agent deepens a short plan first when the request needs it. |
| `Planning`, `kind: thin` | Review the short files (start with `agent-plan.md`). A same-Goal note follows **Agent notes**. Then `start-building`. |
| `Planning` | Answer open questions. Review the files, starting with `agent-plan.md`. Feedback follows **Agent notes**. Then `approve-plan` (it offers to accept the conventions if `pending`). |
| `Approved` | `conventions-ok` if `pending`; then `start-building`. |
| Any status with `checkpoint: awaiting-review M<n>` | Review the findings and answer the pending question; the reply resumes the checkpoint. |
| `Active` with `checkpoint: awaiting-start` | `start-building` resumes after the reviewed planning checkpoint. |
| `Active` | `continue` when that row is `ask` or missing. When `auto`, the next building turn starts the remaining work. This help reply does not. `mark-completed` when the milestones and their final evidence pass. `pause-work` to stop. |
| `Paused` | `resume-work`. |
| `Blocked` | Resolve the blocker in `notes` (quote it); then `resume-work`. |
| `Complete` | `create-guide` if `artifacts/guide-for-users.md` is missing. Otherwise the status is `Complete`. `start-review` for a bug fix or other minor in-scope point. `resume-work` reopens this slug. `create-sibling` for major new work. |

Add one optional line when it applies: an `open` review cycle →
`apply-review`; a short `Planning` design names `start-building`, and a
deeper one names `approve-plan` or `requirements-ok`.
`Active` or `Complete` after a checked milestone →
`start-review`; `review-comments: on` at `Active` with all milestones
checked → `remove-review-comments`.
