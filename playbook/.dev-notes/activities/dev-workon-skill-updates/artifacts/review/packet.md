# Review packet

Scope: M2. Review wording consistency, flow, patchiness, and trim opportunities. Relevant changes: `.agents/skills/dev-workon/` and `.agents/skills/dev-grill/SKILL.md`; distinguish existing unrelated work.

## spec-def.md

# Requirement Definition

## Problem: Make workon planning clear and direct

The dev-workon skill can draft before learning the user's actual request, add avoidable command gates, and leave command-card and Codex write-permission behavior unclear. Align its existing guidance so activity creation asks for the work, missing slugs are confirmed as new work, grill choices are easy to answer, and planning can evolve without an unnecessary replan gate. Explain the narrow Codex setting that makes `.agents` writable while keeping `.git` protected, and keep agents within the sandbox.

## RD1: Improve intake, planning, and permission guidance
- kind: internal-behavior
- Activity creation asks what work the user wants before drafting; a requested slug with no matching activity is treated as a possible new activity and confirmed before creation.
- Grill questions consistently use numbered answer options.
- Initial Planning can be refined directly; `replan-work` is reserved for material replanning after the plan gate (`approve-plan` for full activities, `start-building` for thin activities). The grill is available as an interview behavior without making `grill-me` a required planning gate.
- The skill explains how to make `.agents` writable with a supported, narrow Codex permission profile while keeping `.git` read-only, and does not direct agents to bypass sandbox restrictions with scripts.
- The purpose and routing role of `commands/build.md` are clear. Prefer concise rewrites of existing text and avoid unnecessary net growth.
- DD: none
- TC: TC1 (M2)
- Planning and feedback reviews seek shared understanding through meaningful questions and end intake by asking whether the user has anything more to add. Review feedback is recorded before clarification and clarified before action.
- Add `god-speed` for independent decisions and documented assumptions within the current cycle, without crossing approval or execution gates; keep its command text to about 200 words or fewer.
- Keep all other changes within the existing skill token budget, reducing it where possible. If a necessary change cannot fit, show the smallest overage and ask the user.
- Align the standalone `dev-grill` skill with numbered question options; its token count is outside the workon budget.


## spec-design.md

# Design

## Part: Workon skill guidance

Make focused edits to the existing dev-workon dispatcher, planning, grill, material-change, and command-card guidance. Keep user-facing intake and gates predictable. Explain the supported custom permission profile for writing `.agents` while leaving `.git` read-only by default; do not mistake a wider workspace root for an override. State that scripts and shell commands remain subject to the sandbox, and distinguish an approved permission change from an attempted workaround. Prefer replacing or consolidating text over adding parallel rules.

During planning and user feedback reviews, gather and clarify the user’s intent before action, ending intake with an invitation to add more. A separate `god-speed` command enables independent decisions for the current cycle while preserving gates and recording consequential assumptions. Measure the existing skill before and after; exclude the new command from the budget.

Update `.agents/skills/dev-grill/SKILL.md` separately so standalone interviews also use numbered options.


## agent-plan.md

# Plan

Approach: Trace workon intake, review, planning gates, command routing, and permission guidance. Consolidate existing text to fit the token budget add a concise `god-speed` command, and align standalone `dev-grill` question formatting. See `spec-design.md`.

Final check: Review RD1 against the changed skill files, compare token counts with the baseline excluding the new command, and run `git diff --check`.

- M2: Clarify intake, review, planning gates, routing, and Codex permissions; add `god-speed`; areas `.agents/skills/dev-workon/` and `.agents/skills/dev-grill/`; writing review and token comparison.


## rd/RD1.md

# Requirement

## RD1: Improve intake, planning, and permission guidance

The dev-workon skill asks for the user's intended work before drafting and makes its planning, command, and permission behavior clear.

- kind: internal-behavior
- AC1: Creation asks for the requested work before producing an activity plan.
- AC2: If a requested activity slug has no matching record, the agent explains that and confirms whether to create a new activity before writing one.
- AC3: Grill questions always present numbered options. Initial planning can be refined directly; `replan-work` is required for material replans only after the plan gate (`approve-plan` for full activities, `start-building` for thin activities), and `grill-me` is not a prerequisite to ordinary planning.
- AC4: The skill explains the supported, narrow Codex permission profile that makes `.agents` writable while keeping `.git` read-only by default. It says scripts and shell commands inherit the sandbox and distinguishes an approved permission change from a workaround.
- AC5: `commands/build.md` has a clear internal routing purpose, and edits consolidate existing wording where practical instead of adding redundant text.
- AC6: During planning and feedback reviews, ask meaningful questions until the work is understood, then ask whether the user has anything more to add. Record review feedback before clarification and clarify before proposing or applying changes.
- AC7: `god-speed` stops the interview for the current cycle, permits informed decisions and reasonable assumptions, records consequential assumptions for review, and preserves approval and execution gates. Its command text is about 200 words or fewer.
- AC8: Changes outside the new command do not increase the skill's token count; seek reductions. If required guidance cannot fit, present the smallest overage for the user to decide.
- AC9: The standalone `dev-grill` skill also uses numbered options for questions; the workon token budget excludes that skill.
- DD: none
- TC: TC1 (M2)


## milestones/M2.md

# M2: Improve workon planning and review

status: checked
reads: RD1, REF1, REF2, REF3, REF4
areas: `.agents/skills/dev-workon/`, `.agents/skills/dev-grill/SKILL.md`

- outcome: Workon gathers shared understanding in planning and feedback reviews, handles missing slugs and gates clearly, explains build routing and Codex access, and supports `god-speed` for the current cycle.
- guidance: Clarify feedback before proposing or applying changes; ask if the user has more to add at the end of intake. Number grill options in both workon and standalone dev-grill; exclude dev-grill from the workon token budget. Preserve approval and execution gates under `god-speed`, record consequential assumptions, and keep its command text to about 200 words or fewer. Explain a supported narrow `.agents` permission override while keeping `.git` read-only by default. Reword and consolidate existing guidance to fit the token budget. If required guidance cannot fit, present the smallest overage for user direction.
- tests: Writing review, TC1: check every RD1 acceptance condition against the final skill and compare existing skill token counts before and after, excluding the new command.
- evidence: `git diff --check` passed; `python3 playbook/scripts/measure-workon.py --all` reports 39,095 estimated tokens including the 151-token new command. Existing files: 38,990 before and 38,944 after, estimated as UTF-8 bytes divided by four, rounded up per file. Reviewed RD1 against the edited skill and command routing.
