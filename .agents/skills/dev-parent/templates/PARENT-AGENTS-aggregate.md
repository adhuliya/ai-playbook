# Aggregate parent workspace guidance

This repository is an aggregate parent. Its direct children under `modules/` are exclusive parents; each project repository is nested inside its exclusive parent. Each exclusive parent owns its project's development notes, guides, and workon activities. This aggregate's `.dev-notes/` holds cross-project activities and coordination.

Read each parent's `.gitmodules` for its children. Show the canonical path and repository role before acting, including every `modules/<name>` layer from this root; ask when a name is ambiguous.

## Repository selection

- Work in the repository that owns each change. A parent gitlink records a child commit, not its branch.
- The owner maintains this file after initialization. Keep the common child-reference rule in the root `AGENTS.md` for context.

## Local guidance

<!-- Add owner-maintained parent-specific instructions below. -->
