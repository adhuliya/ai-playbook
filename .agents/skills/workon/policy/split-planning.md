# Plan split records

## Intake

Follow **Choose**. For a larger plan, check project fit against `.dev-notes/definition.md`, ask for free-text objective, boundaries, constraints, and done, then grill unresolved branches one at a time. Keep a small plan to one pass and ask only what blocks it. Explore the repo before asking. Delegate exploration when useful.

For capture, compare claimed work with repo and evidence and mark milestones checked only where verified. For a sibling, choose an independent scope and copy only applicable facts into fresh records and IDs. Keep the parent's history and status. For replan, read `spec-def.md` and only DCs cited by affected DDs. Keep checked work, supersede replaced pending work, and append milestones. Review gates apply again.

## Write

Read `shapes/activity-v2.md` when writing. Put the problem and boundaries in `spec-def.md`, requirements and checks in RD, alternatives in DC, and current decisions in DD. Write the design map and the plan separately. Reuse existing repo helpers. A new equivalent helper needs a strong reason in DC and DD. Record conventions and Setup from the repo and cite load-bearing references. Create `notes-by-user.md` with its heading, journal the event, seed artifacts ignore rules, and update the catalog. Write settled facts to their home at a checkpoint. Save unresolved questions in `artifacts/agent-notes.md`.

Design milestones by observable outcome and area. Give each milestone broad guidance and helpful hints on where and what to change. Cite required RD, DD, and REF in `reads:`; use `none` if empty. Put completion tests, guidance on what each TC should test, and runnable evidence on each milestone. Assign TC IDs to cases linked to requirements, and update each affected RD's DD and TC references when planning or replanning. Full work names unit and integration cases and a final e2e command, plus any interface fake. Thin work uses the user's checks and a clear final check. Keep test and evidence details off the design summary. Write only the requirements-stage records when design is pending. Before full user review, reread just the drafted records and check alignment. Launch no critics during that check.

## Review

In requirements stage show the Problem and requirements, resolve open branches, then prompt `requirements-ok`. In full design stage show the short plan then the design and the changed records. Prompt `approve-plan` only after review. In thin design show the goal and plan and prompt `start-building`. Stop at the gate unless the user typed it and its prerequisites already hold.
