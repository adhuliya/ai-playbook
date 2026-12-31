# Requirement Definition

## Problem

The playbook is becoming a parent workspace and the canonical source for shared AI assets. Parent repositories compose project repositories with Git submodules and keep each project's notes and guides in its exclusive parent; aggregate parents support work spanning projects without competing context. Project-specific sync is no longer part of the playbook. Machine configuration distribution remains, and shared `dev-` rules, skills, and agents can be installed into user directories only through an explicit one-way option. Shared changes must return to playbook `main` without parent-specific state.

## Scope

- Define vanilla, exclusive-parent, and aggregate-parent layouts, native submodule composition, module discovery, and activity homes.
- Add versioned `dev-parent` lifecycle management and `dev-dev` authoring for shared assets, with Codex as the first fully tested tool.
- Keep parent-only metadata under `playbook/parent/`; keep machine configuration sync and add an explicit user-level shared-asset sync.
- Define shared-change promotion and a staged migration with one-project and multi-project proof of concept.

## Constraints

- Implement on `marshal`, based on `main`. Keep root `.agents/`, `AGENTS.md`, `.gitignore`, and Codex agent path; put other playbook-owned content, including `machines/`, under `playbook/`.
- A parent-only `playbook/parent/PARENT.md` records kind and layout version; vanilla playbook repos have no `playbook/parent/`. `.gitmodules` is the only child-membership list.
- Shared skills and rules have one canonical set. Tool-native paths are used only when needed; other tools start with placeholders.
- Project-specific sync is removed. With no mode option, machine sync uses the current machine profile; `--machine <name>` selects a named profile and syncs configuration files and global `AGENTS.md`. User-level shared asset sync is a separate one-way opt-in. It overwrites source-backed `dev-` assets, preserves and reports destination-only assets by default, and prunes them only when explicitly requested.
- Every project has one canonical exclusive parent. Activity records stay in the repository where opened; cross-project replanning recommends a new aggregate activity rather than moving the original.
- Keep playbook `main` free of parent-specific records, module directories, and project submodule pointers.

## Success

A user can work from a parent root, reach the right project and its canonical context, create/check exclusive and aggregate parents with reusable Git state, author common assets without duplication, install shared assets explicitly at user level, and promote shared changes without parent-specific files. A Codex-first proof of concept verifies parent composition, activity routing, user-asset sync, and shared-change promotion.
