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
- revised-by: RU1.1, RU1.2, RU1.3, RU1.4, RU1.5, RU1.6, RU1.7
- TC: TC1 (M2), TC2 (M3)
