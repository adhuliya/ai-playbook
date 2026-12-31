# Material-change

A change is **material** when it rewrites the Goal or Scope, when it adds,
drops, or rewords an RD entry after approval beyond an in-scope plan
refresh, or when it adds independently durable new work. In-scope
tightening of the plan, design, or conventions on the same Goal is not
material. A checkpoint refresh of Goal and Scope so they match RD is not
material. Do that refresh.

During initial Planning, update scope directly before the plan gate (`approve-plan` for full, `start-building` for thin). When uncertain, inspect `journal.md` for an Approved or Building event; compaction preserves transitions. An imported activity with unverified history counts as past the gate. After that gate, prompt the matching choice before rewriting scope.

| Status | Keyword |
|---|---|
| After the plan gate (`Planning` / `Approved` / `Active` / `Paused`) | `replan-work` (same slug) or `create-sibling` |
| `Blocked` | `resume-work` before `replan-work`. `create-sibling` keeps the parent `Blocked` |
| `Complete` | stay-on-slug (minor) or `create-sibling` (major). Never `replan-work` |

**Complete stay-on-slug** reopens `Complete` → `Planning`, never → `Active`.
Two commands do it. `resume-work` grills and classifies first.
`apply-review` is intake only: stay-on-slug, no sibling, no resume grill;
it reopens only when the cycle adds a review milestone, and a material open
point applies nothing (ask `create-sibling`). A bug fix or other minor
in-scope point may enter through `start-review`, then `apply-review`. For
the grill-and-classify fork, the user runs `resume-work` first. **Complete
sibling:** prompt `create-sibling`. The parent stays `Complete` with no
journal entry. Only the sibling records `derived-from:`; the parent never
points at the sibling.
