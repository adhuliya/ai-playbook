# Execution gate

`kind` is `thin` or `full` (**Activity kind**). No activity execution, including research, writing, or review work, before `start-building`; planning and review of the plan remain allowed.

On `thin`, `approve-plan` and `conventions-ok` are not required.
`conventions: pending` does not block. `start-building` runs from
`Planning` when `stage` is `design`. On `stage: requirements`, follow
**Choose**. A typed `thin` stays thin and names `start-building`.
Otherwise set `kind` to `full` and follow `commands/make-full.md`.
Do not prompt `make-full`. Name `requirements-ok`.

On `full`, no product engineering until `approve-plan`, `conventions-ok`,
and then `start-building`. `conventions-ok` may come before or after
`approve-plan`. It is one-time: once `conventions: ok`, it stays `ok`
through edits, `replan-work`, and reopens. Only `import-activity` resets
it. After a Complete stay-on-slug reopen to `Planning`, `approve-plan`
and `start-building` run again.

`make-full` sets `kind: full` and `status: Planning`. The full gate then
applies again, including when `start-building` already ran.
