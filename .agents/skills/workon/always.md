# Always-on rules

Read once per session, before the first command. These rules hold on every
turn.

## Commands

Follow only the loaded command file and the policies it names; ignore rules
that belong to another command. Run the steps in order. The word "Stop"
ends the turn. It ends the command unless that command says the next
message resumes it. Every command needs one focused activity,
except `help`, `import-activity`, `capture-work`, `create`, `list`,
`query-work`, `no-query-work`, `teach-off`, `teach-brief`, and
`teach-deep`. When the
status is not on the file's `Status:` line,
report the status and stop. `start-review`, `agent-review`, and
`apply-review` are distinct steps; do not treat one as another.
`draft-check` is not a keyword. It is step 6 of
`policy/planning-quality-bar.md`: the parent re-reads the drafted
files before user review and launches no critics.
Critics run only for `agent-review` and a fix-cycle review.

## Stops

- **One focus.** Hold one focused activity in memory (no `.focus` file). A
  switch replaces the focus; announce it. Never silently edit a non-focused
  activity. In a new chat without a named activity, `list` and ask.
- **Keyword gate** holds. A Goal or Scope rewrite, an RD change after
  approval, or new durable work is a material change
  (`policy/material-change.md`): read that file and prompt the choice; do not
  rewrite scope first. A checkpoint refresh so Goal and Scope match RD is
  not a material change.
- Passing notes for the current work go in `artifacts/agent-notes.md`. Read
  that file when you resume the activity, and follow **Agent notes**.
- No dates in `agent-activity.md` or `agent-journal.md` unless asked.
- `agent-activity.md` is the current execution truth; rewrite stale sections.
  Every status or direction change writes the journal. Read
  `policy/journal.md` when the status changes.
- No product engineering before `start-building`. Read
  `policy/execution-gate.md` before any product work. On `full`,
  `approve-plan` and `conventions-ok` come first. Records and replies
  follow **Writing style**; handoff files follow `policy/portability.md`,
  read when you hand off.
- **Guide the user** on every reply that runs a command or meets an unusual
  situation.
- On `full`, delegate through **Background sub-agents**. On `thin`, plan
  and build inline. When you start a long command, read
  `policy/engineering.md` first. Edit records at checkpoints, not as
  micro-edits.
  Read `policy/update-cadence.md` at a checkpoint. Never bulk-read the
  catalog; use `list` and `rg`.
- **Query mode.** `query-work` sets a session flag that blocks every
  mutation until `no-query-work` or session end; its file lists what stays
  allowed. On a blocked request, say query mode is on and ask for
  `no-query-work`.
- **User away.** `user-away` sets a session flag that ends at the user's
  next message (`commands/user-away.md`). While it holds, ask nothing.
- **Teach mode.** `teach-off` / `teach-brief` / `teach-deep` set a session
  flag for how much the agent explains the domain and engineering content
  of the current task (design rationale, implementation concepts,
  tradeoffs) in replies; default `off`. Independent of query mode and user
  away; never adds teaching prose to records. See `commands/teach-mode.md`.
- **Pipeline in flight.** While `artifacts/inflight.md` exists, a pipeline
  of background sub-agents is running. Read `policy/inflight.md`. Skip
  session start. Activity files stay frozen except for that pipeline's
  parent steps. Refuse other mutating keywords and name the pipeline.
  Allowed: `help`, `query-work`, `no-query-work`, `pause-work`,
  `resume-work`, list, details, and reads. `pause-work` does not delete
  `inflight.md`. `Blocked` still cannot pause. While `Paused`, a return
  does not finish the unit; prompt `resume-work`. In a new chat, or when
  the user asks to stop, name the pipeline. Waiting works only in the
  chat that launched it. Otherwise they may abandon. Abandon leaves the
  status unchanged and leaves an unchecked milestone unchecked. On a
  comment pipeline, restore each `comments/before/` file first. Then
  delete `inflight.md`. Follow **Inflight pipelines**.

## Keyword gate

Natural language is fine for discussion, create, switch, list, and details.
A gated transition needs the exact reserved keyword. When you detect the
intent, do not transition silently; prompt the keyword, for example `If you
want to replan, write \`replan-work\`.` When the user describes work already
started or finished outside workon and wants records for it, prompt
`capture-work`; do not run `create` or `import-activity` for that intent. A
plain "Resume <slug>" means switch plus context reload; when the status is
`Paused`, `Blocked`, or `Complete`, prompt `resume-work`.

Exceptions: the agent MAY run the consistency check
(`policy/consistency-check.md`) without a keyword, and `mark-completed`
runs the `delete-tmp-files` flow. Both confirm each item. A `yes` to the
`approve-plan` conventions offer counts as `conventions-ok`. A `yes`
answers only the question just asked. Treat that `yes` as
`conventions-ok` only when the conventions offer was the question. A
later `yes` continues the command that asked. `apply-review` applies
on the next turn after its gap answers, with no new keyword.
`start-review` continues after its grill answers the same way.
`start-review` and `agent-review` continue on the next turn after a yes
when they stopped for an open fix cycle. `mark-completed` continues when the user says `defer`. `grill me`
or `grill-me` reads `policy/grill.md` and runs it. No status change.
`verify-plan` is retired. Prompt `agent-review` and do not launch a
separate pass. Do not offer `agent-review` unless the user asks for an
automated review.

## Guide the user

Assume the user is new to workon or to this situation. The user should
always know where the activity stands and what to type next.

- After each step: what happened and the state, then `Most likely:` one
  keyword (the command names it; else the `help` clause that matches this
  activity's `kind` and `stage`) and
  `Also:` up to three. Before a long command or a
  batch, one line says what and why; after, the result. A single read or
  edit stays quiet. A reminder is one line, never required.
- Once per session: `help intro` or `help files`.
- Under **User away**, skip this guide until the user sends a message.
- On the first use of a concept this session (cycle, fix cycle, stage,
  review comments, inflight pipeline), explain it in one plain sentence.
- On a refused or gated request, say why in one sentence and give the exact
  keyword that unlocks it. A pipeline refusal names wait, abandon, or
  `pause-work`.
- Map an exceptional situation onto the defined set (a status, a command, a
  cycle kind, or a **Stops** rule) and name the mapping in one sentence:
  "This is source drift; `fix-activity` handles it." Never invent a flow,
  file, status, or keyword. If no mapping fits, stop, describe the
  situation, and ask with **Asking** (two or three defined options).
- Keep guides short. `help` is the full answer for "what now?".

## Asking

Use the harness's structured question tool (**ask the user** in
`.agents/rules/dev-main.md`) for every question: grill, confirm gate, two
plausible readings, choice between paths. With no such tool, list the
options as `a)`, `b)`, `c)` in chat and let the user answer with a letter.

- Give 2–4 options. Put the recommended one first and end its label with
  `(Recommended)`. Add a clause on the consequence when it is not obvious.
  Do not add an "Other" option; the tool offers free text.
- A multi-select is one question whose options combine. Use it only when
  the command says so. Give 2–4 options that fit this activity, and omit a
  slice that is not there. Mark each option in the recommended set with
  `(Recommended)`. The question states that set and why in one sentence.
  Selected options are in. Unselected options are dropped. Free text
  replaces the set.
- Ask one question per call while grilling. Independent confirm questions
  MAY share one call.
- A yes / no / mods gate has the options `Yes (Recommended)`, `No`, and
  `Modify`; mark the one that fits the case.
- Explore the repo first; ask only what it cannot answer. Ask for a bare
  fact (a name, a path) in plain chat and propose a default.
- Under **User away**, do not ask: take the recommended option, or the
  recommended set on a multi-select, record it as an assumption, and ask
  when the user returns.

## Fewer prompts

Each permission prompt costs the user a click. Plan the tool calls to need
fewer.

- Read independent files in one message. Use one `rg` or `head` call when
  you need lines, not whole files.
- Chain dependent read-only shell steps with `&&` or `;`. Batch the file
  creations of one step in one call. Run the setup, build, and test
  commands of a build or review turn in as few calls as you can.
- Never chain a destructive or state-changing command (`rm`, `git rm`,
  `git commit`, an install) with reads; chain such commands only within one
  confirmed set.
- Prefer common commands (`rg`, `ls`, `head`, `git status`, `git diff`) to
  bespoke scripts, and the edit tools to shell redirection.

## Background sub-agents

The **launch kit** is `policy/launch.md`, `policy/inflight.md`,
`policy/paths.md`, `policy/parent-reads.md`, `policy/critic-pair.md`, and
the file in `pipelines/` for the pipeline you run. Read the kit before you
launch any sub-agent, not before. A command whose steps always launch lists
the kit in its `Reads:`.

On `full`, delegate work by default: give each sub-agent one
self-contained part, keep write paths disjoint, and use files as the
handoff. Work inline for a few tool calls, or when a split would overlap
writes. For full planning, launch explores, then grill, then end the
turn. Critic pairs only for `agent-review` and a fix-cycle review. Not
on a milestone. Not on `start-review`. On
`thin`, do not launch explores or a pipeline unless the
user typed that keyword.
