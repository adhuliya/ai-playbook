# Journal

## Created: Parent development and maintenance workflow

- Captured the initial use cases in RD1–RD5 and `spec-def.md`.
- REF1 records the existing parent feature workflow prompt as source context.
- next: `grill-me` to resolve workflow ownership and command boundaries.

## Replan: Narrowed to coordinated feature branches (Planning → Planning)

- Narrowed the draft to repository targeting, parent-to-child branch association, nested branch setup/integration, and aggregate activity ownership.
- Superseded RD1–RD2 as already-covered or out-of-scope; added RD6–RD8.
- Captured the need for a durable branch coordination record; next: `grill-me` on its repository identity model.

## Replan: Natural child phrases and branch grouping

- Applied the user's Planning-stage clarification without a replan gate; removed uncommitted brainstorm RD1–RD2 and refined RD3 around natural-language child references.
- Added branch-name grouping as a candidate while keeping the coordination record authoritative (RD6).
- next: `grill-me` on when a short child phrase may resolve automatically.

## Replan: Always-on child references and aggregate routing

- Recorded unique-match resolution as the working rule and the user's proposal to surface it through root `AGENTS.md`.
- Found that `init-parent` does not seed `AGENTS.md`; also found `dev-workon` currently routes single-child aggregate work to the exclusive parent, conflicting with aggregate activity ownership.
- next: `grill-me` on whether to include the `dev-workon` routing change in this activity.

## Replan: Align aggregate workon and seed parent guidance

- Included the `dev-workon` change: aggregate-root work stays in aggregate notes; suggesting an exclusive-parent workspace is optional only.
- Captured the root `AGENTS.md` model: minimal vanilla guidance, parent-specific scaffold seeded at initialization, local customization area, and preservation of existing text.
- next: `grill-me` on how seeded guidance should evolve after initialization.

## Replan: Owner-maintained parent instructions

- Confirmed the parent-specific root `AGENTS.md` section is seeded once and then owner-maintained, with vanilla guidance preserved and marked not to remove.
- No automatic refresh or rewrite is part of the workflow.
- next: `grill-me` on where the branch coordination record lives.

## Replan: Define branch coordination contents

- Put the branch set's work identity, root branch/base, participating repo paths/roles, per-repo feature branch/base, change type, and integration dependencies in the record.
- Use `.gitmodules` for recursive topology discovery only; actual checked-out branch and gitlink state are verified from Git.
- Keep observed state refreshed from Git and use a shared work prefix to relate branch names.

## Replan: Feature workset and membership history

- Expanded the branch coordination record into a feature workset with description, explicit nested participants, optional per-repo purpose, branch mapping, and integration order.
- Added timestamped proposed/applied workspace membership changes as a separate section; distinguish participant changes from `.gitmodules` membership changes (RD9).
- Treat Git files and gitlinks as actual state; the workset provides intent, verification, and a previewable apply path.

## Replan: Branch workset location and membership separation

- Put one workset file per aggregate feature branch under `.dev-notes/branches/`, with the checkout branch clear in the filename and exact checkout identity in the record; `dev-workon` may refer to it.
- Confirmed that feature participation changes and permanent `.gitmodules` membership changes are distinct; only explicit workspace changes apply to `.gitmodules` and gitlinks.

## Replan: Record workon branch context

- Confirmed `dev-workon` currently has only a singular `branch` header field and no multi-repo map or refresh workflow.
- Added RD10: record the activity home's actual branch and refer to the authoritative aggregate workset for participating repo branches.
- Confirmed a full preview followed by one explicit apply step, with per-repo outcomes on partial failure (RD9).

## Replan: Use declared submodule base branches

- Use the branch declared in each containing `.gitmodules` as the proposed submodule feature-branch base; record the parent-pinned commit and current checkout separately (RD6).
- Added the invariant that every submodule has an explicit default branch declaration and that add/check/preflight workflows maintain and verify it (RD12).

## Replan: Confirm detected submodule defaults

- For missing `.gitmodules` branch declarations, propose the detected remote default for user confirmation; ask for an explicit value when detection fails (RD12).

## Replan: Use declared default for clean submodule setup

- After the full preview, a clean submodule at its pinned commit may be moved to the confirmed declared default to create the feature branch; dirty or divergent state blocks setup (RD6, RD11–RD12).

## Replan: Fresh branches for resumed and sibling work

- Query-only work may remain on parent main; other work gets a fresh feature branch/workset, including later resumption and sibling activities (RD10).
- Keep the parent main branch clean by re-setting up participating modules on the fresh workset.

## Replan: Keep branch operations in dev-parent

- Reversed automatic workon branch lifecycle integration: workon only advises use of `dev-parent` for fresh branches/worksets when resuming or creating a non-query sibling.
- Workon still records the activity-home branch and references the multi-repo workset; it does not create branches or gate lifecycle transitions (RD10).

## Replan: Keep workon independent of worksets

- Removed the proposed activity-header workset pointer. Workon guidance may refer to a matching `.dev-notes/branches/` file, but workon remains usable without it and does not change record shape (RD10).
- Aggregate activity-home routing remains a guidance alignment; branch creation remains in `dev-parent`.

## Replan: Stage feature startup

- Added one staged `start-feature` flow that drafts the workset and branch plan, previews the complete setup, and applies after confirmation (RD13).

## Replan: Include ancestor gitlink participants

- Selecting a nested project automatically includes the parent chain through the aggregate as gitlink-only participants where needed (RD6–RD7, RD13).

## Replan: Seed resumed workset for review

- A resumed activity's fresh workset copies prior participants and purposes as a draft, then revalidates repo paths, membership, bases, and branch names before applying setup (RD6).

## Replan: Keep sibling worksets independent

- A sibling feature starts with an empty participant set and chooses repos from its own scope (RD6, RD13).

## Replan: Leave removed participants untouched

- Removing a participant only updates workset scope/history; branch, checkout, and gitlink cleanup requires a separate explicit change (RD6, RD9).

## Pause: Planning paused for later continuation (Planning → Paused)

- why: user requested `pause-work` while planning the multi-repo feature workflow.
- done: captured target resolution, workset, branch setup, membership changes, merge order, aggregate notes, and workon guidance (RD3, RD6–RD13).
- next: `resume-work`; settle how a fresh resume branch carries unmerged commits from its prior branch.

## Replan: Shared branch names

- Set the same full `work/<id>/<topic>` branch name as the default in participating repos, with per-repo exceptions captured in the workset (RD6).

## Replan: Ask before naming and inspect existing branches

- Branch naming is user-selected: ask before using the shared `work/<id>/<topic>` suggestion; support project-specific per-repo names (RD6).
- Added preflight for local/remote branch existence and existing state before branch setup (RD11).

## Replan: Keep nonparticipants at baseline

- Added that modules outside the feature participant set retain their baseline checkout and parent-recorded gitlink, with no branch creation or pointer updates (RD6–RD7).
- Interpreted “default” as baseline state because submodules may be detached at the parent-recorded commit.

## Replan: Reuse existing branch only after review

- On a branch-name match, show local/remote state and ask whether to reuse or choose another name.
- Dirty or divergent repos stop branch setup until resolved; no automatic discard, rebase, or merge (RD11).

## Resume: Branch capture review (Paused → Planning)

- Restored the activity after the user clarified that an existing feature branch is reused; a fresh branch is only created after the prior branch is merged and deleted.
- Replan workon guidance to remain independent of `dev-parent` and branch worksets, including in repositories without those concepts.
- next: `replan-work` to update RD6/RD10 and the workon exposure.

## Replan: Reuse resumed branches and scope workon context

- Updated RD6: resumed work reuses the prior branch while it exists; a replacement requires confirmed merge and deletion, otherwise recovery is surfaced.
- Updated RD10 and `spec-def.md`: workon's branch/workset guidance is aggregate-parent-only; ordinary repositories need no `dev-parent` or branches directory.
- next: `requirements-ok` to review the revised requirements.

## Replan: Specify layered skill structure

- Made the modularity requirement explicit: `dev-parent` should use a thin `SKILL.md`, focused command cards, and on-demand shared policy/detail files like `dev-workon`.
- Added RD14 acceptance checks for entrypoint scope, command boundaries, and selective reads.
- next: `requirements-ok` to review the revised requirements.

## Requirements: Confirmed scope and entered design (Planning)

- Accepted the current problem and requirements, including resumed branch reuse, aggregate-only workon branch context, and the thin skill entrypoint requirement (RD3, RD6–RD14).
- Moved the activity to design; carried only workset filename encoding into design, with workon explicitly outside that lookup.
- next: `approve-plan` after design review.

## Approved: Parent coordination design (Planning → Approved)

- Approved the four-milestone plan for nested target resolution, feature worksets, membership/integration, and portable workon guidance.
- Final planned end-to-end evidence: `.agents/skills/dev-parent/tests/test_e2e.py`, including isolated asset sync.
- next: `conventions-ok`.

## Building: Began parent coordination work (Approved → Active)

- Started M1: resolve nested parent targets and seed parent guidance.
- next: implement and verify M1 before checkpoint.

## Milestone: Resolved parent targets and branch defaults

- M1 checked: root guidance, init scaffold, and recursive branch declaration validation are in place.
- Evidence: `playbook/tests/test-parent-layout.sh` and `playbook/tests/test-parent-guidance.sh` passed.
- next: M2 feature workset capture and preflight.

## Milestone: Captured and preflighted feature worksets

- M2 checked: added the workset shape, collision-safe path/discovery/validation/refresh helper, and staged `start-feature` flow.
- Evidence: `playbook/tests/test-parent-workset.sh` passed on a nested repository fixture, including remote branch and divergence observations.
- next: M3 membership changes and bottom-up integration.

## Milestone: Tracked membership and integration order

- M3 checked: added proposed/applied membership validation and explicit bottom-up integration and conflict-stop command cards.
- Evidence: `playbook/tests/test-parent-membership.sh` passed for staged membership state and command gates.
- next: M4 workon portability and skill-layer verification.

## Milestone: Kept workon portable and verified skill layers

- M4 checked: branch/workset context is aggregate-only, and command cards load shared policies and helpers on demand.
- Evidence: `python3 -m unittest discover -s .agents/skills/dev-parent/tests -p 'test_e2e.py'` passed (3 tests), including isolated user-asset sync.
- next: `mark-completed`.

## Replan: Automate reviewed bottom-up integration

- Completion preflights and previews the full bottom-up merge and gitlink sequence, then applies the reviewed safe set in one explicit step.
- Stop on conflicts and report the completed and blocked repo steps (RD7).

## Replan: Require reachable child commits

- Parent gitlinks may advance only to child commits published to a shared remote or completed through the child repository's integration workflow (RD7).

## Replan: Keep review workflows per repo

- Removed the draft child build/commit/PR/MR lifecycle requirement; repo-specific review and fixes stay in each repo's workflow.
- `dev-parent` coordinates feature branches, publication/integration dependencies, and parent gitlinks (RD6–RD7, RD11–RD12).

## Review: Planned parent template and script corrections

- RU1 closed; M5 covers the marker rename, kind-specific guidance, and Bash helpers.
- next: build M5 and rerun the relevant checks.

## Milestone: Applied parent template and portability corrections

- M5 checked: marker, kind-specific guidance, Bash helpers, and text worksets (RU1, DC02).
- Nested workflow, isolated installation, and contribution checks passed; macOS Bash 3.2 exercised, Linux execution not verified.
- next: `mark-completed`.

## Complete: Parent development and maintenance workflow (Active → Complete)

Root guidance resolves nested child references; the layered `dev-parent` skill coordinates aggregate and exclusive parents, feature worksets, membership, and bottom-up integration. `dev-workon` retains its independent activity lifecycle and conditional aggregate context. Parent markers use `version`, kind-specific guidance is seeded without replacing owner guidance, and Bash helpers use readable text worksets with portable utility fallbacks (M1–M5, RU1, DC01–DC02).

The final end-to-end suite passed again, including nested repositories and isolated skill installation; the contribution-path check passed (M5). macOS system Bash 3.2 was exercised. Linux execution remains unverified.
