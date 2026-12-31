# Journal

## Created: AI parent repo model
- Opened a requirements-stage activity to define and evaluate the parent-repo proposal.
- Captured the user proposal in `notes-by-user.md`; initial requirements are RD1–RD5.
- next: `requirements-ok`

## Replan: Add asset management and Codex-first support
- Added `dev-parent` and `dev-dev` to the activity scope; updated the parent layout and activity-home requirements (RD1, RD7–RD10).
- Chose `PARENT.md` as the parent marker, `.gitmodules` as child-membership source, and a Codex-first native agent workflow with placeholders for other tools.
- next: `requirements-ok`

## Requirements
- Reviewed the replan requirements, including parent lifecycle, activity homes, vanilla layout, and Codex-first shared asset management (RD1–RD10).
- next: draft the design and plan

## Replan: Move scaffold and define promotion path
- Move the notes scaffold to `playbook/templates/dev-notes-structure/` and remove the unused top-level `artifacts/` directory.
- Separate shared asset commits from project-specific changes and cherry-pick only the shared commits onto the playbook branch (RD5, RD8; M4).
- next: review design and plan


## Approved
- Approved the four-milestone design and moved the activity to Approved.
- Enabled auto-continue as requested; the pending conventions gate remains before implementation starts.
- next: `conventions-ok`


## Building
- Accepted the pending conventions and started M1, vanilla playbook layout and path updates.
- Enabled auto-continue remains in effect for later milestones.
- next: M1 layout and sync regression


## Material-change found
- The approved layout assumed `artifacts/live-notes/` was absent. It contains 517 tracked files across four projects and five ignored in-flight markers. No product files were moved; preserving and relocating these records needs a replan.
- next: `replan-work`

## Resume M1
- The user deleted `artifacts/live-notes/` and asked to continue. Verified the directory and its ignored in-flight markers are absent; preserve the deletion and resume the approved layout move.
- next: M1 layout and sync regression

## M1 checked
- Restructured the vanilla layout, renamed existing skills and agents, and updated sync paths and docs. The four named sync/Vim smoke checks passed.
- next: M2 parent lifecycle management

## M2 checked
- Added the versioned `dev-parent` skill and parent layout check. The local exclusive/aggregate fixture passed; Codex completed exclusive initialization and project-child addition, and initialized the aggregate. Aggregate child addition remains unverified in Codex after its local remote check stalled.
- Updated `dev-workon` activity-home routing for vanilla, exclusive, aggregate, and nested-project roots.
- next: M3 Codex-first shared asset management

## M3 started
- Added the initial `dev-dev` command set for shared skills, shared rules, and Codex project agents.
- Copied the four personal Codex agents into this project with `dev-` names, confirmed the Goose configuration matches, and removed the four user-level source files as requested.
- Ran the Codex disposable-fixture asset workflow: skill, rule, and project agent creation passed; the new agent reported its fixture assets through the agent mechanism. The Goose installer test passed.
- next: M4 shared change promotion

## M4 started
- M3 passed its Codex asset workflow and project agent layout checks.
- Documented the shared-only commit and cherry-pick flow and tested it with separate shared and parent-specific commits, including a project submodule gitlink.
- The seven named regression checks passed: four sync/Vim smoke checks, parent layout, Goose installer, and shared-change promotion.
- next: `mark-completed`

## Replan: Move parent metadata and narrow sync (Active → Planning)
- RU1.1 removes project-specific sync and defines machine configuration plus explicit user-asset sync; RU1.2 moves parent metadata under `playbook/parent/`.
- Updated the problem, scope, constraints, and affected parent-layout requirements. M1–M4 remain checked; design and new milestones await requirements review.
- next: `requirements-ok`

## Replan: Select machine profiles explicitly (Planning)
- Default configuration sync uses the current machine profile; `--machine <name>` selects another named machine or user path profile.
- Updated RU1.1 and RD11. User-asset sync remains a separate explicit mode.
- next: `requirements-ok`

## Requirements
- Re-reviewed the changed parent metadata location and the narrowed machine/user sync requirements (RD5, RD8–RD11).
- Kept M1–M4 checked; added test links for the new parent and sync requirements.
- next: review the design and plan

## Review: Narrow sync responsibilities
- Closed RU1 after mapping the parent metadata move to M5 and the sync change to M6, with M7 end-to-end/regression evidence.
- next: `approve-plan`

## Approved
- Approved the seven-milestone plan, including M5 parent metadata/routing, M6 machine and opt-in user-asset sync, and M7 Codex end-to-end plus regression checks.
- Conventions were already accepted; implementation is gated on `start-building`.
- next: `start-building`

## Building
- Started the approved implementation with M5, moving parent metadata and routing to `playbook/parent/PARENT.md`.
- Auto-continue remains enabled for later milestones.
- next: M5 parent metadata and routing

## M5 checked
- Moved parent marker gates, initialization and repair instructions, aggregate child checks, documentation, and fixtures to `playbook/parent/PARENT.md`; added legacy root-marker handling through explicit `fix-parent`.
- The M5 parent-layout, workon-routing, contribution-path, and diff checks passed.
- Auto-continued to M6, simplifying machine and user-asset sync.
- next: M6 machine and user-asset sync

## M6 checked
- Replaced project sync with current/named machine path-map sync and explicit `--user-assets` installation; added opt-in `--prune` and removed project registry/guide/note behavior.
- Updated machine/user sync docs and global config instructions. Machine and user-asset fixture checks passed, along with the parent checks re-run for M5.
- Auto-continued to M7, Codex end-to-end and regression checks.
- next: M7 Codex end-to-end and regression checks

## M7 checked
- Codex completed the exclusive/aggregate fixture lifecycle, submodule composition, parent marker check, legacy marker migration, workon routing, user skill discovery, and user-agent invocation in a disposable home.
- All ten parent, sync, contribution, Goose, Vim, agent-box, and Muse regression checks passed.
- All seven milestones are checked; next: `mark-completed`

## Complete: Parent repo and sync workflows
- Completed M5–M7: moved parent metadata to `playbook/parent/`, simplified sync to machine profiles and explicit user-asset install, and verified the Codex-first lifecycle and contribution path.
- Final evidence: all ten regression checks passed, including the Codex fixture, legacy marker repair, routing, and user-agent invocation. Refreshed the design map for user-level destinations and unverified tool paths.
- No temporary activity files or workon snapshot refs were found; retained the activity artifacts and closed review record. The activity has no `dev-guide.md`; next: `create-guide`.

## Resume: Review parent command ownership (Complete → Planning)
- Reopened the completed activity for the in-scope `dev-workon` / `dev-parent` ownership correction; RU2.1 records the requested boundary.
- M5–M7 remain checked; next: `apply-review`.

## Review: Parent command ownership
- Closed RU2 with the approved ownership correction planned as M8.
- `dev-workon` skill edits remain behind the full activity's `approve-plan` and `start-building` gates; next: `approve-plan`.

## Approved: Parent command ownership
- Approved the M8 plan to keep parent and child management commands and repair guidance in `dev-parent`, while preserving activity-home selection in `dev-workon`.
- Conventions remain accepted; next: `start-building`.

## Building: Parent command ownership (Approved → Active)
- Started M8 to make `dev-parent` the sole home for parent and child management commands and repair guidance.
- Preserve read-only activity-home selection in `dev-workon`; next: update both skill kernels and manually review their boundary.

## Milestone: M8 parent command ownership
- Moved parent and child management ownership and repair routing into `dev-parent`; kept activity-home selection in `dev-workon`.
- Manual skill review confirmed no parent or child management command references remain in `dev-workon`, and `dev-parent` retains its command set and repair flow. Next: `mark-completed`.

## Review: Parent command ownership applied
- RU2.1 is applied in M8; the boundary change is complete.

## Complete: Parent command ownership
- M8 made `dev-parent` the sole skill for parent and child management commands and repair guidance. `dev-workon` retains activity-home selection and routes parent layout issues without prompting parent-management commands.
- Updated the design map. M7's runnable final evidence remains checked; M8's manual skill review found no parent or child management command references in `dev-workon`.
- No temporary activity files or `refs/workon` entries were found. Next: `create-guide`.
