# Notes by User

- Improve workon intake so it asks what work is wanted before drafting. If a requested slug has no activity record, confirm whether this should be a new activity.
- Use numbered options for grill questions.
- Explain how to fix Codex write access for `.agents`; do not work around the sandbox with scripts.
- Remove the unnecessary `grill-me` gate and allow replanning during initial Planning. Require `replan-work` only after approval.
- Explain why `commands/build.md` exists and how it is routed.
- Prefer rewording existing guidance to adding redundant lines.
- Interview the user to reach a shared understanding, asking genuine clarification questions when needed. Even when the request is clear, ask whether they have anything more to add before drafting.
- When a missing slug is confirmed as new, begin the normal intake interview before creating the activity.
- For thin activities, require `replan-work` for material scope changes after `start-building`.
- Use the agent's judgment on whether the build card should remain; explain its significance and why its presence is justified.
- Interview for shared understanding during planning and during `start-review` cycles involving user feedback; clarify feedback before acting on it.
- During `start-review`, record feedback first, then clarify it before proposing or applying changes. Once the feedback is understood, ask whether the user has anything more to add, as in planning.
- Add `god-speed` in about 200 words or fewer. For the current planning, review, execution, or other cycle, it stops grilling and lets the agent make informed decisions, use reasonable assumptions, and work around blockers where possible. Record consequential assumptions for later user review. It ends with the cycle or earlier cancellation and does not cross approval or execution gates.
- Incorporate the requested changes, excluding the new `god-speed` command, without increasing the skill's token count; reduce it where possible. If a required clarification cannot fit, show the smallest overage and ask how to proceed.
- Keep the final question asking whether the user has anything more to add in the skill.
- Include the standalone `dev-grill` skill: use numbered options there too. The workon token budget applies only to `dev-workon`.
