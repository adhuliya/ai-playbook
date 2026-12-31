# Engineering while focused

Only after the **Execution gate**, and outside **Stops** blocks. Update
records at checkpoints only (**Update cadence**). Apply **Test evidence**
while building.

Start from the current milestone or task. Read only the conventions, Setup commands, and record details needed for that work. **Activity summaries** provide orientation without expanding the milestone's read list. Follow `policy/tool-usage.md` for command logs and output.

Honor **Rules** and use the Setup commands for build and test. Where the rules are silent, the repo's
guidelines apply: match the surrounding code (naming, idiom, error
handling, structure, file layout); keep the diff minimal and in scope, and
suggest refactors or reformatting of untouched code separately; reuse
existing helpers, utilities, and patterns before you write new ones;
prefer the standard library and existing dependencies, since a new
dependency is a Design Decision. Avoid redundant conditions and dead
branches (for example a disjunct subsumed by another). Invent parallel
helpers only with a strong reason recorded as a Design Decision
(**Design Decisions**). Mid-milestone reinvention: note it in the job
report; the parent records or supersedes the DC and matching DD at the
milestone checkpoint (**Update cadence**); escalate mid-flight only when
the choice is load-bearing or cross-milestone.

Planning vocabulary stays out of shipped work: no **IDs**, milestone
numbers, or the activity slug in code, comments, or identifiers. Such
labels mean nothing outside the activity files.

When you start a long command, follow the shared tool-usage log rule. Wait while it runs. Do not poll
or launch a watcher. After about 5 minutes, one check may print CPU,
memory, and the last 12 log lines. Repeat at most every 5 minutes.
Matching 12 lines are a stall.
You may keep waiting, report blocked, stop the process and report blocked,
or restart the same command once. Stop the old process before the restart.
A later stall, or a dead process with no result, is blocked. Do not read
the rest of the log. Do not read a transcript. A launched sub-agent
follows its brief instead.

While building, keep the records honest. A missing invariant that would
mislead a fresh reader goes into `spec-design.md` (**Design document**); a new
requirement or important choice goes into its RD or DD and DC files; a newly confirmed convention goes into
Conventions; a material change follows **Material-change**. New source material follows **References** (ask
before copy). Suggest `create-sibling` when work is independently durable.
