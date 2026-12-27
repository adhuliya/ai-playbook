# Help commands

Status: any; read-only; no focused activity needed. On incompatible metadata, show the version issue and prompt `fix-activity` instead of reading cycle state.

- `help-next`: one state line (slug, status, `kind`, `stage` when `Planning`,
  `conventions`). Query mode and an open review cycle are banners. Use `policy/help-next.md` and the header's `Next:` to select a short, prioritized list of applicable commands with a few words on each; include `help-all`. A pipeline in flight stays
  exclusive. Use the **Guide the user**
  close. In flight, name `artifacts/sub-agents-log.txt`. End with
  `help-all`, then the **Guide the user** footer.
- `help-intro`: teach the basic path in ≤ 8 lines, and no other commands.
  1. Describe the work in plain words (e.g. `workon add CSV export`).
     A clear small request stays a short plan: short files, no grill.
  2. Review the files. A small clear plan: `start-building`. A deeper plan: `approve-plan`, then `yes` if asked, then `start-building`. Requirements: `requirements-ok`. The agent deepens a thin requirements plan before that.
  3. Reply `continue` to keep building.
  4. `mark-completed` closes the work when the tests pass.
  Add: type `help-next` at any time for the next step.
- `help-all`: read `commands/help-map.md` and print its command map. Open a card only when the user asks about it.
- `help-files`: explain the folder from `shapes/activity-v2.md`, plus `artifacts/sub-agents-log.txt`. Name the slug.
  No file bodies.
- `help-command <command>`: explain that command in 2–5 sentences. The file is
  `commands/<command>.md`, or the shared file `SKILL.md` names in Dispatch. Help aliases themselves resolve to `commands/help.md`.
  `grill-me` is `policy/grill.md`. When the command is `verify-plan`, say
  that it is retired and explain `agent-review`. When the command is
  `continue`, explain the Active engineering turn in `commands/build.md`. When the command
  is `draft-check`, say it is not a command. Point at the draft check in `policy/split-planning.md`. Otherwise say when to use
  the command, what it changes, and what it needs first. `files` is the
  folder mode above, not a command.
