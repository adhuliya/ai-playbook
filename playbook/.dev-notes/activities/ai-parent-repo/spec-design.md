# Design

## Workspace layers

The vanilla playbook keeps root `AGENTS.md`, `.agents/`, `.codex/`, `.claude/`, and `.cursor/`; other playbook-owned files remain under `playbook/`. A parent checkout adds root `.dev-notes/` and `modules/`, and creates `playbook/parent/` for `PARENT.md` and future parent-only metadata. The vanilla playbook has no `playbook/parent/`.

## Parent identity and composition

`playbook/parent/PARENT.md` is the versioned marker for `kind=exclusive|aggregate`; `.gitmodules` remains the only child list. `dev-parent` owns parent marker validation and repair, child membership, and all parent/child lifecycle commands. `dev-workon` uses the validated parent kind only to select the activity home; parent activities remain under root `.dev-notes/`.

## Asset distribution

Playbook trees remain canonical authoring sources. The sync script no longer manages target project repositories, project guides, or `.dev-notes/`. A bare invocation reads the current hostname's local machine path map, including global `AGENTS.md`; `--machine <name>` selects another path map without remote transport. `--user-assets` explicitly installs canonical `.agents/rules` and `.agents/skills` into `~/.agents/`, and `.codex/agents` into `$CODEX_HOME/agents/` (default `~/.codex/agents/`). It overwrites source-backed assets, reports and preserves destination-only `dev-` assets, and prunes those only with `--prune`. `.claude` and `.cursor` `dev-` assets are reported but not installed until their user destinations are validated.

## Shared contributions

Keep shared asset changes in commits that do not include `playbook/parent/`, module data, or parent activity records; cherry-pick those commits onto the vanilla playbook branch.
