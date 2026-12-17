# Split milestone turn

Use the header's current milestone. Read the full `milestones/M<n>.md`, its named RD, DD and REF files, `spec-design.md`, `conventions.md`, and `notes-by-user.md`. Read `agent-plan.md` only when choosing or checking the current milestone. A named file is a direct input. A citation inside one is trace, including a DD's DC citations. Skip other milestones, reviews, the definition, and the journal. If an input required for this milestone is missing, name it and prompt `fix-activity`.

Honor the outcome, read list, areas, and conventions. Reuse existing helpers and keep activity labels out of product code. Run the milestone evidence. Work inline when the jobs would overlap or are small.

If delegating, read the launch kit, set `inflight.md`, and give each job disjoint write paths. Give workers the direct record paths and briefs. Keep conventions and notes as explicit prompt fields. Launch jobs in the background. When reports are ready, launch a collator with the milestone evidence and reports, then read its result. No critics run here.

On paused return, prompt `resume-work`. On pass, record the evidence, mark the unit checked, update the header, and clear inflight. Do not rerun passing evidence. On fail or conflict, fix inline for a small repair or start a new job round. Repeated failure that cannot be fixed inline sets `Blocked` with prior Active, records the blocker, and clears inflight. Record a load-bearing new decision with DD and DC at the checkpoint. Update affected RD references when decisions or test cases change. Follow the continue mode when work remains. When all milestones and the final check pass, prompt `mark-completed`.
