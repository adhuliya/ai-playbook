# Notes by User

The repository currently holds common configs and skills useful across repos and syncs them into target repos. The user considers this model flawed and proposes that this repository become a parent holding skills, configs, scripts, and docs, with one or more project repos as native Git submodules. A module's dev-notes and guides should be maintained in its parent; some modules have no such files initialized and some may never have them.

People should always open the parent root. Its `AGENTS.md` and `dev-guide.md` help the agent discover modules. The agent should infer which module a request concerns and ask when uncertain.

Each module should have one exclusive parent that is its canonical home for notes and guides. Use the exclusive parent by default. Create and work in an aggregate parent only for tasks spanning multiple modules. The aggregate should reuse the module's canonical parent/context so separate aggregate workspaces do not create competing notes and guide histories.

Each parent may be a clone, fork, or branch of this playbook repo. Changes to shared skills, configs, scripts, and docs that should be common should be merged to the playbook's `main` branch. Keep `main` clean by excluding module-specific notes/guides and project submodule pointers from that common contribution path.

The scheme should stay simple and work for an arbitrary number of modules and different module sets on different branches.

For activity separation, playbook-only activities belong in `playbook/.dev-notes/activities/`. The presence of a top-level `modules/` directory indicates a module-enabled workspace. When present, or when a top-level `.dev-notes` exists, the top-level `.dev-notes` is the default home unless the user explicitly says the task is only for the playbook.

In the vanilla playbook, playbook-owned files and folders live under `playbook/`; the outer level keeps `.agents/` and `AGENTS.md`. A module-enabled parent may have other top-level directories such as `modules/`, `docs/`, and `scripts/` for work on its modules. The exclusive parent directly contains the project repo as a submodule; an aggregate parent contains exclusive-parent repos, so the project repo stays nested at the leaf.

## Replan direction

- Implement the vanilla layout on a new `marshal` branch. Keep playbook-owned content, including `machines/`, under `playbook/`; retain root `.agents/`, `AGENTS.md`, and `.gitignore`, with root Codex support and small placeholders for other tools.
- Start parent checkouts with only `PARENT.md`, root `.dev-notes/`, and `modules/`. `PARENT.md` is authoritative, records parent kind and the `dev-parent` layout version, and leaves child membership to `.gitmodules`.
- This replaces the earlier directory-presence heuristic: root `PARENT.md` is the module-enabled parent marker.
- Use `dev-parent` to create and manage exclusive and aggregate parents and their children. `fix-parent` is explicit; it writes to the current parent and inspects children read-only before offering child-scoped repair.
- Use each parent root `.dev-notes/` for activities opened there. Start child-specific work in the exclusive parent; start cross-project work in an aggregate. If a replan broadens scope, leave the original activity in place, recommend a new aggregate activity, then recommend deleting the original once the new activity is up.
- Use `dev-dev` for shared agent assets. Keep common skills and rules in one `.agents/` set; use native tool paths only for tool-specific assets. Test Codex end to end and leave other tool folders as small placeholders. Move the current user Codex agents into project `.codex/agents/` and use `dev-` names.
- The `dev-` prefix applies to playbook skill, rule, and agent names. Keep only one set of files unless a tool's native format or discovery path gives a clear reason for duplication.
- Drop the top-level `artifacts/` directory. Move its dev-notes scaffold to `playbook/templates/dev-notes-structure/` and update the sync script and tests to use that path.
- Keep common changes in commits that contain only shared playbook files, then cherry-pick those commits onto playbook `main`. Split commits that mix shared changes with parent-specific files first.
- The user deleted `artifacts/live-notes/` after its presence was discovered and asked to continue with the approved plan. Preserve that deletion; move the remaining scaffold to `playbook/templates/dev-notes-structure/`.

## Replan direction

- Parent-only metadata, including `PARENT.md`, lives under `playbook/parent/`; create that directory only in parent repos. Vanilla playbook repos do not have it.
- Remove project-specific sync, including project guides and `.dev-notes/`. Default to machine configuration sync for the current host; allow an explicit machine name (such as `docker123`) to select another profile. Include global `AGENTS.md`.
- Provide a separate explicit opt-in for one-way playbook-to-user sync of `dev-` prefixed rules, skills, and agents sourced from `.agents/`, `.codex/`, `.claude/`, and `.cursor/`. Hard-overwrite source-backed assets. Preserve and report destination-only assets by default; prune only when an explicit option is supplied.
