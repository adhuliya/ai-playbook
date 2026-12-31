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
