---
name: dev-workon
description: Manage durable activities and their plans, requirements, decisions, reviews, notes, and status. Use when the user asks to create, resume, build, review, update, or query workon activities or types a workon keyword.
disable-model-invocation: true
---

# dev-workon

An activity is durable work in the resolved activity home at `activities/<slug>/`. Status moves through `Planning → Approved → Active → Complete`, with optional `Paused` and `Blocked`. A thin plan skips `Approved`. Only the user crosses gates by typing the reserved keyword.

Delegate when available and useful for the task. Use independent work with clear inputs and outputs. The delegation rules are in **Background sub-agents**.

## Dispatch

A keyword is an exact workon command name typed by the user, optionally followed by arguments. Prompt for the keyword before a gated action. A reply continues a command only as that card specifies. A pending planning-checkpoint review resumes via `policy/split-milestone.md` on the answer turn.

Plain requests route to `create` (new work), `workon-list` (browse), `build` (active engineering), or `feedback` (chat notes). For already started work outside workon, prompt `capture-work`. Read `commands/<keyword>.md`. The pairs `add-review-comments`/`remove-review-comments`, `query-work`/`no-query-work`, `auto-continue`/`ask-continue`, and the `teach-*` modes use `review-comments.md`, `query-work.md`, `continue-mode.md`, and `teach-mode.md`. `grill-me` uses `policy/grill.md`. `help-next`, `help-all`, `help-intro`, `help-files`, and `help-command` use `commands/help.md`; plain `help` is not a keyword. Natural-language requests can create or update a `review-guide`.

Hold one focused activity and announce switches. Check the requested card's status and prerequisites. With no focus, list and ask when the card needs an activity. Query mode blocks writes. With `artifacts/inflight.md`, follow **Inflight pipelines** and block unrelated writes. Under user-away, ask nothing. Use **Material-change** before durable scope changes. Journal every status or direction change (**Journal policy**). Follow **Update cadence** at checkpoints and **Engineering while focused** for long commands. Activity execution starts only after `start-building`; planning and review of the plan remain allowed.

## Activity home

Resolve the current Git root before looking for, creating, listing, importing, or resuming an activity. Use these rules in order:

1. Parent and child lifecycle, membership, validation, and repair belong to `dev-parent`. This skill only selects the activity home. If a usable parent kind has not been established, stop activity selection and direct the user to resolve the layout with `dev-parent`; do not repair it or prompt a parent-management command here.
2. Use the validated parent kind described by `dev-parent`. In an exclusive parent, activity records are under root `.dev-notes/activities/`.
3. In an aggregate parent, create only cross-project activities under its root `.dev-notes/activities/`. For a child-specific request, use the parent/child layout owned by `dev-parent` to identify the relevant exclusive parent, then recommend opening that parent. Do not create a child-specific activity in the aggregate.
4. If the current Git root is a project repository nested under a parent's `modules/`, walk its ancestor paths to find the nearest containing parent. Do not create an activity in the project repository; recommend opening the nearest exclusive parent for project work.
5. In the vanilla playbook, where root `playbook/AGENTS.md` and `playbook/.dev-notes/` exist without `playbook/parent/PARENT.md`, use `playbook/.dev-notes/activities/`.
6. In an ordinary repository with no parent marker or vanilla playbook layout, use root `.dev-notes/activities/`.

After selecting the home, apply the normal activity version gate to `activity.md`. All other paths and artifact rules are relative to that activity directory. When replanning broadens a child activity across projects, leave the original activity in place, recommend a new aggregate activity, and recommend deleting the original only after the new one is up; never move or rewrite it automatically.

## Version gate

Current record version: **2**. Write `| workon | 2 |` in the metadata of `activity.md`; use `shapes/activity-v2.md`.

Before opening a focused activity or import source, inspect just the version row in the first 16 lines of `activity.md`. A single row with the current version permits access, including query and pipeline continuations. Missing, malformed, duplicate, or different version: stop without other record reads or writes. Prompt `fix-activity` for a local activity. Only that explicit keyword enters migration. Help and `workon-list` may report a slug and header issue.

## Load on demand

Use only the relevant headings of `always.md`: **Stops** for exceptions, **Keyword gate** for continuations, **Asking** for questions, and **Background sub-agents** for launches. Apply material-change, journal, and execution rules at those steps. Follow the card's `Reads:` and open step files only when the step runs. Open a shape when writing its record. Resolve undefined bold terms in `index.md`. Reuse instructions still in context. Never bulk-read a folder. Read the launch kit only before launching a sub-agent. Briefs are for their assigned agents. Use `editing.md` only when editing this skill.

On first focus or resume, after the version check, read the header and each present summary: `spec-def.md`, `spec-design.md`, and `agent-plan.md`. Follow **Activity summaries** for the read cap. Skip orientation for help commands, `workon-list`, an inflight return, or a repair turn. Open other activity files only when the requested step needs them.

Keep prose short, use exact names, and give the current state and next keyword (**Guide the user** for prompts or unusual states). Use concise bullets in records and preserve the user's notes.

## Tool runs and usage

Read and follow `policy/tool-usage.md` for tool runs and development diagnostics.
