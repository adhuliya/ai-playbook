# RD6: Parent branch coordination record

The skill defines one feature workset file per aggregate parent feature branch under `.dev-notes/branches/`. The file name clearly identifies the parent checkout branch; the record also stores the exact branch name and checkout/worktree identity. It contains a feature name and short description, associating the aggregate branch with feature branches used by each participating repository. It covers the aggregate and any participating exclusive-parent and project repositories nested below it. It makes the affected top-level modules and nested submodules explicit, so agents do not have to infer scope from the aggregate's direct children alone. Each participant may have a short purpose, or leave it blank until the user supplies one.

## Acceptance checks

- The record identifies the feature/change with a name and short description, plus the aggregate parent branch and base branch.
- The record lives under aggregate `.dev-notes/branches/`, with its filename visibly tied to the current parent checkout branch and exact checkout identity in the contents.
- For each participating repo, the record names its full aggregate-root-relative path, role (aggregate, exclusive parent, or project), optional purpose, intended feature branch, base branch, and whether the work changes repo content, its gitlink, or both.
- The record makes parent/child dependencies and bottom-up integration order explicit.
- It distinguishes participating repositories from unchanged children.
- Repositories outside the participant set remain at their baseline checkout and parent-recorded gitlink; they receive no feature branch or pointer changes.
- When a nested repo participates, every ancestor parent up to the aggregate is included as a gitlink-only participant where needed, so the workset is complete without the user naming each pointer layer.
- A sibling activity starts with an empty participant set; only its own scope adds repos to its workset.
- Removing a participant after work begins records a timestamped scope change but leaves its branch, checkout, and gitlink untouched.
- Before branch or gitlink operations, a preflight compares the record with actual branches, worktree state, and gitlinks, and reports drift. Observed state is refreshed from Git rather than treated as a manually maintained fact.
- `.gitmodules` supplies direct-child path/URL topology and can be inspected recursively; it is not treated as the source of the feature branch currently checked out in a child.

DD: DD1
TC: TC3 (M2)
