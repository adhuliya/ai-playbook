# Plan split records

## Intake

Explore, then use **Grill** for shared understanding in every plan, including thin plans; ask what work is wanted if unknown. For larger plans, check project fit against `.dev-notes/definition.md` and ask for objective, boundaries, constraints, and done. Follow **Choose**.

For capture, compare claimed work with repo and evidence and mark milestones checked only where verified. For a sibling, choose an independent scope and copy only applicable facts into fresh records and IDs. Keep the parent's history and status. For replan, read `spec-def.md` and only DCs cited by affected DDs. Keep checked work, supersede replaced pending work, and append milestones. Review gates apply again.

## Write

Read `shapes/activity-v2.md` when writing. Put the problem and boundaries in `spec-def.md`, requirements and checks in RD, alternatives in DC, and current decisions in DD. Write the design map and the plan separately. Reuse existing repo helpers. A new equivalent helper needs a strong reason in DC and DD. Record conventions and Setup from the repo and cite load-bearing references. Create `notes-by-user.md` with its heading, journal the event, and seed artifacts ignore rules. Write settled facts to their home at a checkpoint. Save unresolved questions in `artifacts/agent-notes.md`.

Design milestones by observable outcome and area. Give each milestone broad guidance and helpful hints on where and what to change. Cite required RD, DD, and REF in `reads:`; use `none` if empty. Put completion checks, TC guidance, and verifiable evidence on each milestone; use runnable commands where applicable. Assign TC IDs to cases linked to requirements, and update each affected RD's DD and TC references when planning or replanning. For implementation, name useful unit and integration cases and a final runnable end-to-end check, plus any interface fake. For research, writing and reviews, name appropriate verifiable final evidence. Thin work uses the user's checks and a clear final check. Keep test and evidence details off the design summary. Write only the requirements-stage records when design is pending. Before full user review, reread just the drafted records and check alignment. Launch no critics during that check.

## Review

In requirements stage show the Problem and requirements, resolve open branches, then prompt `requirements-ok`. In full design stage show the short plan then the design and the changed records. Prompt `approve-plan` only after review. In thin design show the goal and plan and prompt `start-building`. Stop at the gate unless the user typed it and its prerequisites already hold.

## Composable planning guidance

Name applicable modules: implementation, research, writing, or review; mix by milestone. Clarify consequential choices. Define outcomes and interfaces before dividing work. Default to an end-to-end skeleton; where sequencing matters, present credible alternatives, their first deliverables and trade-offs.

Read `policy/planning-implementation.md`, `policy/planning-research.md`, `policy/planning-writing.md`, or `policy/planning-review.md` only for the work units that need them. Every milestone names appropriate evidence.

Give workers clear contracts, inputs, unknowns, checks, and useful logging guidance using MUST/SHOULD/MAY; workers validate and correct. Keep optional shared handoffs concise and reference records. Offer `review-guide` at meaningful review points; do not create it by default.

An exploratory milestone may be followed by an explicit planning checkpoint with its decision, evidence and provisional follow-on work. At that checkpoint stop for user review even if findings confirm the plan. Apply material-change and approval rules when needed; always require `start-building` before work resumes.
