# Parent branch context

Load only after the current repository has passed the `playbook/parent/PARENT.md` version gate and `kind` is `aggregate`.

- An aggregate may have a matching feature workset under its own `.dev-notes/branches/`. Use its exact path only when the user or `dev-parent` already identified it. Do not scan for, calculate, create, edit, or require a workset.
- On resumed non-query work, reuse the prior feature branch while it exists. A replacement requires confirmation that the prior branch is merged and deleted. If it is missing without both facts, stop and direct the user to `dev-parent` for recovery.
- A sibling activity starts with its own branch/workset scope; it does not copy participant state from its parent activity. `dev-parent` owns all setup and integration operations.
- Workon activity records keep their existing fields. A missing workset never blocks workon.

Outside a validated aggregate parent, do not read this policy, mention `.dev-notes/branches/`, or direct branch setup to `dev-parent`.
