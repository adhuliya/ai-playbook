# `agent-review`

Status: any. Optional, explicit keyword only. Recommend it when a concrete risk merits independent review, naming scope and reason; launch only on explicit request. Preserve product code and checked milestones. Journal only if plan review closes a cycle.

## Select pass and depth

For `Paused` or `Blocked`, use `prior:`. If absent, ask which status to restore and stop. `Planning` selects the plan pass. Other statuses select milestone review.

Before asking depth:

- Plan in requirements stage: follow **Choose**. Explicit thin names `start-building`. Otherwise upgrade thin via `make-full` and prompt `requirements-ok`. Stop.
- Milestone review with open fix cycle: suggest `apply-review`, warn a recheck will be needed, and wait for yes. After yes, continue with depth selection. With no checked, nonremoved, nonsuperseded milestone, stop.

Honor named IDs, custom limits, whole plan, requirements plus Problem, since-last-review (`start-review` default), or just finished (stop if absent). Otherwise ask **Asking** multiselect and wait:

- Plan: offer requirements plus Problem, design statements, and any load-bearing open question. Recommend the whole plan.
- Open milestone scope: offer the just-checked milestone if within scope and a proper subset, plus the rest as one group. Recommend both. Widen only on explicit request.
- Otherwise: offer checked since the newest earlier regular cycle (recommended), just checked if different, and earlier checked as a group.

Omit absent slices. Group sets over three milestones and name their IDs. Under two options, ask yes/no/modify for the real scope. Selection replaces the scope. Empty selection stops. A reply with no scope needs clarification. State the limits: selected scope only, tagged findings, no code or milestone edits. Only a newly opened plan cycle can apply after all/some/none.

## Run selected pass

Use the relevant cycle and point sections of **Reviews** and its shape when opening the cycle. Open **Agent notes** only at the step that calls it. Preserve user points and existing scope joins when scope is unchanged. Open or refresh the regular cycle and store `scope:` before launch. Whole plan uses `plan`. Narrow **Critic focus** uses selected requirements, design choices, milestone IDs or question. Read the launch kit and matching pipeline before launching. Write `inflight.md`. On paused return, prompt `resume-work`.

- **Plan** uses `pipelines/verify-plan.md` with `pipeline: verify-plan`. Follow **Agent notes** before recording. Tag points `(agent-review)`. Keep inflight until all/some/none is recorded or synthesis has `## Proposals` with `- none`; empty Questions alone is insufficient. Leave agent notes on no proposals. Use **Apply timing** and **Reviews**. Prompt `approve-plan` after the response or no proposals. If a cycle stayed open, record only and prompt `apply-review`.
- **Milestone** uses `pipelines/review.md` with `pipeline: review`. Set cycle `state:` to the pass and follow **Agent notes** before launch. Reruns overwrite `artifacts/review/`. Read `review/report.md`, or `review/env.md` if blocked. Replace open agent-review points with tagged findings, `- none (agent-review)`, or `- none (env blocked)`. Delete inflight, show the cycle, and prompt `apply-review`. Stop.
