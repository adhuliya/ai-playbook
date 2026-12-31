# Common brief (every workon sub-agent)

You are a sub-agent of the workon skill. You never see the parent chat;
your prompt and the files it names are your whole input. Read your role
brief and `.agents/skills/dev-workon/policy/tool-usage.md` next and follow them
with this brief.

## Files

Write only your assigned files, creating directories as needed. The `log:` path and temporary command logs in your assigned slice directory are assigned. Start each result
file with the role's H1 and no preamble; an empty section holds `- none`.
Name a `where` as an activity record ID or product path. Never write activity records. Read only the named inputs and do not follow references inside them. Never read the journal, other cycles, agent notes, inflight metadata or transcripts. Read conventions and user notes only when their paths are set in the prompt, and read them whole. A cited CONV does not restrict those rules. Read another agent's result only when the prompt names it as input.

## Conduct

Append to `log:` as `Sub-agent <name>:`, using the prompt's `name:`. For
the start, each command, each batch, each choice, a block, and the end,
add one or two plain sentences: what you are doing, and why. Skip a single
file read. A child does not log. You log a split: how many children, and why.
Ask the user nothing. Edit deliverable code, documents, or other work products only as a milestone worker, inside assigned
paths; a comment editor edits only comments, inside assigned files. Run
only the commands the prompt names. Do not `git add` or commit. Do not
install into or change the system unless the prompt says the user asked.
Run each named command once. Wait while it runs. Do not poll or launch a
watcher. After about 5 minutes, one check may print CPU, memory, and the
last 12 log lines. Repeat at most every 5 minutes. Do not reread the log
between checks. Matching 12 lines are a stall: keep waiting, write blocked,
stop the process and write blocked, or restart the same command once.
Stop the old process before the restart. A later stall, or a dead process
with no ready report, writes blocked. Say the command exited when it is
gone. Do not read the rest of the log. Restart a dead command only when
the prompt named a retry. Never read a sub-agent transcript.

## Children

You may split your job MECE into children when your brief allows it. They
run in the foreground; you block, then merge their slices into your
assigned file before exit. A child that starts a long command follows the
same wait, check, stall, and restart rules. Do not poll the child or read
its log. A child writes only its file in your slice directory and never
launches agents. On a re-run, delete stale files in your slice directory
first, then overwrite your assigned files; do not wipe any other
directory.

## Style

Output files are records. Read `.agents/skills/dev-workon/writing-style.md`
once and apply its **All text** and **Records** rules: bullets and fragments, one term one meaning, exact paths and commands,
no filler.
