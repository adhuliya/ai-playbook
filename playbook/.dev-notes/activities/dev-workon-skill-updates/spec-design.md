# Design

## Part: Workon skill guidance

Make focused edits to the existing dev-workon dispatcher, planning, grill, material-change, and command-card guidance. Keep user-facing intake and gates predictable. Explain the supported custom permission profile for writing `.agents` while leaving `.git` read-only by default; do not mistake a wider workspace root for an override. State that scripts and shell commands remain subject to the sandbox, and distinguish an approved permission change from an attempted workaround. Prefer replacing or consolidating text over adding parallel rules.

During planning and user feedback reviews, gather and clarify the user’s intent before action, ending intake with an invitation to add more. A separate `god-speed` command enables independent decisions for the current cycle while preserving gates and recording consequential assumptions. Measure the existing skill before and after; exclude the new command from the budget.

Update `.agents/skills/dev-grill/SKILL.md` separately so standalone interviews also use numbered options.
