# Journal

## Created: Define the LLVM learning-book project (→ Planning)
- goal: refine project charter for report→book growth; no report/book authoring here
- from: user dump in `.dev-notes/definition.md` plus create request
- next: grill remaining requirement branches; then `requirements-ok`

## Requirements: Charter requirements accepted
- stage: requirements → design
- rd: 8 (RD1–RD8); dc: 9 (DC01–DC09) at acceptance; DC10 added for the section order
- next: draft the plan, then `approve-plan`

## Approved: Charter plan accepted (Planning → Approved)
- milestones: 3 (M1–M3); e2e: `charter-covers-goal`
- conventions: pending
- next: conventions answer, then `start-building`

## Building: Charter rewrite started (Approved → Active)
- first: M1 writes Purpose through Navigation in `.dev-notes/definition.md`
- pipeline: milestone; one worker because the file is a single write path
- next: collate M1 when the job report is ready

## Milestone: Purpose through navigation (M1)
- result: pass; seven cases, heading check exit 0
- path: `.dev-notes/definition.md`
- next: M2 catch-up and revision record

## Milestone: Catch-up and revision record (M2)
- result: pass; three cases, heading check exit 0
- path: `.dev-notes/definition.md`
- next: M3 end-to-end charter check

## Milestone: Charter matches the goal (M3)
- result: pass; e2e charter-covers-goal, seven headings present
- path: `.dev-notes/definition.md`
- next: `mark-completed`

## Pause: Charter written, close not run (Active → Paused)
- why: user asked to pause
- done: M1–M3 checked; charter at `.dev-notes/definition.md`
- next: `resume-work`
