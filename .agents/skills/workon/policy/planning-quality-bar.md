# Planning quality bar

Use these steps only when `kind` is `full`: create, `create-sibling`,
`replan-work`, and `make-full` after the kind change. A thin activity
does not run them. In `stage: requirements`, run steps 1–4 only
(**Planning stages**). Run **Grill**. Do not skip it to draft files.

The order is mandatory:

1. **Project-fit** against `.dev-notes/definition.md`. Do not proceed until
   it fits. When the file is missing, empty, or only `TODO`, run
   **Definition bootstrap** first.
2. **Intake:** free-text scope (objective, in / out, constraints, done).
   Then write the **Problem header** in `spec-req-def.md`.
3. Grill the remaining branches: goal, success, scope, constraints,
   assumptions, risks, interfaces, non-goals. Classify each requirement and
   write RD as it becomes clear. Record Design Decisions as they are made.
   Write each settled fact to its home record in the same turn. Do not leave
   it only in chat. An important unsettled note with no home yet goes to
   **Agent notes** as `working:`. Draft Conventions (rules and Setup)
   best-effort from repo and activity facts; the user corrects.
4. If the user cited files, run **Cited context**.
5. Draft Goal (RD summary), `spec-design.md` (**Design document**: Current
   Design, `DD<n>` blocks that cite their `DC` entries, a `TC<n>` Test
   Plan, and a Traceability table with every case tagged `(planned for
   M<n>)`), Plan, MECE milestones (`M1`, `M2`, …), evidence, Next Steps,
   and `spec-plan-outline.md`. Each real milestone has a `reads:` line
   and a short paragraph of what it does and which parts of the project
   tree it touches (**agent-activity.md**). Cited sources go to
   `references.md`. Each milestone lists unit cases per part and
   integration cases for the boundaries it completes; the last names the e2e
   (and any interface fake). Use the same case names in the milestone test
   bullets and in `spec-design.md`'s `TC<n>` Test Plan and Traceability. Note
   existing tests to extend (**Test evidence**). Best-effort reuse inventory:
   search for existing helpers and patterns (rg/glob, cited paths; optional
   **Planning explores** when unclear). Record reuse targets in the plan or
   Design Decisions. Inventing over an existing helper needs a strong-reason
   DC and matching DD (**Design Decisions**). Do not mandate an explore
   sub-agent; `agent-review` critics hunt reuse harder, and milestone
   execution may lock task-specific reinvention (**Engineering while
   focused**).
6. **draft-check:** the parent re-reads the drafted files before user
   review. No critics. Critics wait for `agent-review` or a fix-cycle
   review.

Required project-fit prompt (or equivalent):

> Before scope: how does this activity fit the larger project? State the
> problem and lay it out against the project scope in `.dev-notes/definition.md`.

Required intake prompt (or equivalent):

> In free text, define this activity's scope: objective, in-scope work,
> out-of-scope boundaries, constraints, and what "done" looks like.

If the current message already supplied both, acknowledge and continue
grilling. On `make-full`, `replan-work`, and a requirements reopen, an
answer already in the records counts as supplied. Grill only open
branches. Do not re-ask a settled fact.
