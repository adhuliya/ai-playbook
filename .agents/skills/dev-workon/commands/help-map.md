# Command map

Printed by `help-all`.

| Group | Command | What it does |
|---|---|---|
| Start and plan | natural language | Create, switch, or show details of an activity |
| | `workon-list` | List activity slugs and their problem and scope summaries |
| | `requirements-ok` | `stage: requirements` → `design` (requirements-first planning) |
| | `replan-work` | Reopen in-flight scope → `Planning` |
| | `create-sibling` | New `Planning` activity derived from this one |
| | `make-full` | Upgrade in place and return to Planning. |
| | `import-activity` | Adopt activity files from elsewhere → `Planning` (`Complete` kept) |
| | `capture-work` | New activity from work already started or finished outside workon → `Planning` (milestones checked only with evidence) |
| Gates | `approve-plan` | Approve a reviewed plan. |
| | `conventions-ok` | Sign off rules + Setup (one-time) |
| | `start-building` | Enter Active when planning gates allow it. |
| | `continue` | Active engineering turn (`commands/build.md`). Not a reserved keyword |
| | `pause-work` | → `Paused` + journal recap. Allowed while a pipeline is in flight; next keyword is `resume-work` |
| | `resume-work` | Unpause, unblock, reopen `Complete`, or reload context |
| | `mark-completed` | → `Complete` + journal + cleanup |
| Review | `start-review` | Open or refresh a cycle; grill unclear user points. No critics |
| | `agent-review` | Choose depth and run an optional automated review. |
| | `apply-review` | Apply and close one open cycle (fix cycle first) |
| Comments | `add-review-comments` | Raise comments in the activity diff to review level; `review-comments: on` |
| | `remove-review-comments` | Trim comments in the activity diff to default level; `review-comments: off` |
| Notes upkeep | `update-convention` | Add or rewrite convention rules |
| Upkeep | `fix-activity [<target> \| tidy]` | Migrate version mismatch, audit drift, or tidy selected records. |
| | `compact-journal` | Shorten the journal in place |
| | `add-ac` | Draft and append `AC<n>` acceptance criteria for RDs that lack it |
| Output and cleanup | `create-guide` | Write `artifacts/guide-for-users.md` for humans |
| | `detailed-design` | Write an illustrated design guide |
| | `traceability-matrix` | Generate a dated requirement, decision, acceptance and test matrix |
| | `delete-tmp-files` | List activity temporaries; delete on confirm |
| Session | `user-away` | Say you are leaving; the agent takes permissions early and works to a stopping point |
| | `help-next` / `help-intro` / `help-files` / `help-all` / `help-command <command>` | Activity summary and possible commands / basic path / activity files / full map / explain a command |
| Output | `review-guide` | Create or refresh a guide for reviewing this activity |
| | `query-work` / `no-query-work` | Read-only session on / off |
| | `teach-off` / `teach-brief` / `teach-deep` | How much the agent teaches the task's design and code; default `teach-off` |
| | `grill me` / `grill-me` | Interview open branches, one question at a time |
| | `god-speed` | Decide independently for this cycle; preserve gates |
| | `auto-continue` / `ask-continue` | After a milestone, start the next one, or wait for `continue` |
