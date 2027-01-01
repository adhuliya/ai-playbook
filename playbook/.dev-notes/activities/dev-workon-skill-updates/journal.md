# Journal

## Created: Update the dev-guides skill
- goal: Review and improve the shared skill's create, update, and audit instructions.
- next: start-building

## Replan: Improve dev-workon planning and routing (Planning → Planning)
- goal: Replace the dev-guides scope with the user's workon intake, numbered options, planning gates, command routing, and Codex permission requirements.
- superseded: M1; replacement: M2.
- next: start-building

## Building: Improve workon planning and review (Planning → Active)
- milestone: M2

## Milestone: Improve workon planning and review
- M2 checked; skill guidance and standalone grill updated.
- evidence: M2 token comparison and `git diff --check`.
- next: mark-completed

## Review: Apply RU1 wording and flow findings
- RU1.1–RU1.7 planned in M3; M2 remains checked.
- next: continue M3

## Milestone: Apply RU1 wording review
- M3 checked; RU1.1–RU1.7 applied.
- evidence: M3 route review, token comparison, and `git diff --check`.
- next: mark-completed

## Complete: Improve dev-workon planning and review (Active → Complete)

- Updated `.agents/skills/dev-workon/` intake, review, gates, internal build routing, protected-write guidance, and `god-speed`; updated standalone `.agents/skills/dev-grill/SKILL.md` numbered choices.
- Applied RU1 consistency and trimming findings in M3. M2 and M3 record the wording review, token comparisons, and successful `git diff --check`; skill changes were committed in `0e2a0f7`.
- Existing workon files were estimated at 38,984 tokens versus a 38,990-token baseline, excluding the new command.
