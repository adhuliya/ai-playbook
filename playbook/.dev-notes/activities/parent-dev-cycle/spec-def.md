# Requirement Definition

## Problem

`dev-parent` manages parent layout and child submodules, but does not resolve nested targets consistently or coordinate feature branches across aggregate, exclusive-parent, and project repositories. Gitlinks point to commits, not child branch names, so coordinated branch intent can be lost.

## Scope

- Resolve natural child references to canonical repository paths and roles through nested parent layers. Keep root guidance short; seed owner-maintained parent guidance without overwriting existing content.
- Give each aggregate feature branch one reviewable workset under `.dev-notes/branches/`, with feature summary, exact checkout identity, nested participants, purposes, and repository-to-branch mapping.
- Stage feature setup as draft, resolve, preflight, preview, and confirmed apply. Use declared submodule defaults as proposed bases while recording actual checkouts and pinned commits separately.
- Track workspace membership proposals and outcomes; support safe verification, synchronization, and bottom-up integration of branches and gitlinks.
- Keep activities opened at an aggregate in aggregate notes. Keep workon portable: only a validated aggregate parent may receive optional workset or `dev-parent` context. Workon adds no workset field and performs no branch operation.
- On resumed aggregate work, reuse the prior branch while it exists. Replace it only after confirmed merge and deletion; otherwise stop for recovery.
- Keep `dev-parent` multi-layered like `dev-workon`, with a thin `SKILL.md` and focused command, detail, and policy files loaded on demand.

## Constraints

- Branches, commits, and gitlinks remain repository-local; a gitlink records a child commit, not its branch.
- `.gitmodules` owns child membership and each child's declared default branch; child paths remain `modules/<name>`.
- Reuse the existing parent feature workflow as context without duplicating generic Git commit policy.

## Success

- Agents resolve nested repository targets and see safe, reviewable feature setup and integration across all affected repositories.
- Parent gitlinks advance only to intended, reachable child commits, with drift and conflicts surfaced before mutation.
- Workon preserves aggregate activity ownership while remaining usable in repositories without parent tooling or worksets.
- `dev-parent` offers focused workflows through a thin entrypoint and on-demand instructions.
