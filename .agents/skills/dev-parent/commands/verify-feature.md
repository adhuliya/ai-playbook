# `verify-feature`

Reads: `policies/git-safety.md`, `scripts/workset.sh`, `shapes/workset-v1.md`

Read-only preflight for Git state; the command refreshes observed facts in the selected aggregate workset.

1. Pass the parent version/kind gate and require an aggregate root. Resolve the exact workset file from the request or current aggregate branch; do not guess among multiple matches.
2. Run `bash <skill-dir>/scripts/workset.sh validate <file> --root <aggregate-root>`. Stop on a schema, branch, worktree, or Git-directory identity mismatch.
3. Run `bash <skill-dir>/scripts/workset.sh refresh <file> --root <aggregate-root>` to update the record’s observed branch, commit, dirty, upstream, remote, base, and parent-pinned state.
4. Run `bash <skill-dir>/scripts/workset.sh membership-status <file> --root <aggregate-root>` and report whether each proposed/applied membership change matches `.gitmodules` and the index gitlink.
5. Summarize branch drift, unavailable or inaccessible remotes, dirty/divergent state, mismatched bases/pins, uninitialized participants, and membership conflicts by exact repository path. Do not mutate branches, `.gitmodules`, or gitlinks.
