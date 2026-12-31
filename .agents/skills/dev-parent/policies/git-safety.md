# Git safety for feature workflows

Load only from a command card that names this policy.

- Pass the current parent marker/version gate before reading `.gitmodules` or child structure. Resolve every operation to a Git root and exact repository-relative path.
- Keep branches, commits, worktrees, and gitlinks in their owning repositories. A parent gitlink stores a child commit, not its branch.
- Refresh observed state from Git before planning branch or pointer operations. Report unknown remote state; never infer it from an old local tracking ref.
- Preview exact operations across all affected repositories, then apply only after the user confirms the full preview. Do not touch nonparticipants.
- Stop on dirty or divergent state, missing bases, invalid or mismatched workset identity, unavailable child commits, or conflicts. Preserve completed steps and report each repository outcome.
- A parent may point to a child commit only after it is published or the child's integration workflow is complete. Do not push or create PRs/MRs from these workflows.
