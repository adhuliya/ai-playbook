# `integrate-feature`

Reads: `policies/git-safety.md`, `scripts/workset.py`, `shapes/workset-v1.md`

Preflight and integrate a coordinated feature from leaf projects outward through exclusive parents to the aggregate.

1. Pass the aggregate version/kind gate. Run `verify-feature` for the selected workset. Require clean participant worktrees, known branch/base state, and no unresolved workset or membership mismatch.
2. Build the integration order from deepest participant path to `.`. For each participant, show its exact feature branch, target base branch, commits, ancestry, upstream, and whether the target child commit is reachable from a configured remote.
3. Preview every operation. Integrate a child feature branch into its own base first (for example, `git switch <base>` then `git merge --no-ff --no-edit <feature>`). A parent may point to a child commit only after that commit is published or the child’s integration workflow is complete. Then switch to the parent feature branch, check out the selected child commit, stage and commit the gitlink update using that repo’s normal commit convention, and integrate the parent feature branch into its base. Continue outward to the aggregate.
4. Show each command and expected commit/gitlink result in order, including any per-repository decision or push required by the existing child workflow. Ask the user to confirm the complete safe set before applying it. Do not push, create PRs, or resolve file conflicts automatically.
5. Apply bottom-up. Stop on a merge conflict, missing/unpublished child commit, unexpected branch state, or failed gitlink update. Preserve completed steps, report the blocked repository and exact state, and do not continue to its parents.
6. Refresh the workset and report each repo’s resulting base/feature commit and parent gitlink. The user’s repository-specific review and publication flow remains responsible for remote integration.
