# Reviews

Before planning a material review change, understand its reason, compare it with the activity and project definition, challenge tensions constructively, and grill unresolved decisions until the prompter and parent share an understanding. Clear minor corrections need no full planning interview.

A cycle is `reviews/RU<n>.md`, with `status: open | closed`, `scope:`, `state:` and points. Only fix cycles add `kind: fix`. At most one open regular and one open fix cycle. A point is `RU<n>.<m> (user|agent-review|agent)` and ends with open, applied → IDs, planned → M, rejected: reason, or noted: reason. State records deltas since the previous round. Keep labels, point IDs, and user points intact.

**Agent notes.** Parent scratch is `artifacts/agent-notes.md`. Keep `working:` for unsettled facts and questions, and `deferred:` for points the user postponed. Promote working facts to their home when settled. No worker reads it. Before regular review or replan, move applicable deferred points after resolving unclear ones. Keep consequential `god-speed` assumptions deferred until the user explicitly reviews them; keep other deferred lines when the pass stops without recording them or returns no proposals. Fix cycles leave scratch alone. Remove empty scratch.

**Scope and points.** New regular scopes come from `start-review` or the explicit `agent-review` depth. User edits or strikes points in the open cycle. A rerun replaces only open automated points. On the last closed regular cycle with no newer one, the user may reopen by editing it or naming its RU and adding points. Planning agent-review can apply accepted points after the all/some/none response if it opened that cycle. An existing open regular cycle and milestone review only record points. No ordinary chat note opens a review.

**Fix first.** Fix cycles hold only drift; only `fix-activity` opens or refreshes them. Apply them before regular cycles. Recheck open regular points after closure. Mark fixed or obsolete points with the fix ID. Keep valid points open. Confirm changes to user points.

**Where a change lands.** RD or CONV revisions cite the point. A changed choice creates a replacement DC and updates its DD. A product or evidence correction appends one `Apply RU<n>` milestone with its point IDs, areas, tests and reads. Keep checked units and rerun their final check unless explicitly waived. Scope and material requirement changes use the replan gate. Complete stays closed until the user confirms reopening.

**Journal.** Each close or re-close writes Review. A status change writes its own recap instead and cites the RU. Opening, refreshing, and recording open points write no journal.
