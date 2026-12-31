# Split activity records

Write one Markdown file per unit. Use repo-relative paths and exact IDs. A document stands alone as an explanation. An ID is a trace or a selective input to an operation.

| Path | Content | Max words |
|---|---|---:|
| `activity.md` | Title, metadata table, one-line Goal, current milestone ID, next keyword | |
| `spec-def.md` | Problem, scope, constraints, success; no RD list | 400 |
| `spec-design.md` | Parts, boundaries, invariants; no decision catalogue, tests, trace table, or DD/DC/RD pointers | 400 |
| `agent-plan.md` | Approach, final check, and one line per milestone with outcome, areas, and test tiers | 400 |
| `rd/RD<n>.md` | One requirement, acceptance checks, related DD and TC references, and revision references | ~250 |
| `dd/DD<n>.md` | One current decision and its DC citations | ~250 |
| `dc/DC<nn>.md` | One choice, alternatives, rationale, and any replaced DC | ~250 |
| `milestones/M<n>.md` | Outcome, guidance, state, areas, reads, tests, and evidence | ~1,000 |
| `conventions.md` | Rules with CONV IDs and runnable Setup, build, test, and install commands | 400 |
| `notes-by-user.md` | User's own instructions | 400 |
| `ref/REF<n>.md` | Source, what it establishes, and any artifact path | |
| `reviews/RU<n>.md` | One cycle with kind, state, scope, and tagged points with outcomes | |
| `journal.md` | Append-only event history | |

RD, DD, DC and milestone lengths are review thresholds, not caps: favor clarity, remove duplication, and split only when useful. Lead with the main point; use consistent type-specific sections, omitting inapplicable sections. Do not bulk-rewrite existing records merely to adopt these thresholds or structures; continue normal status, evidence, and substantive maintenance.

Use the following header for a new activity. Requirements-stage work can omit `agent-plan.md`; write a plan at the design stage. Create unit directories lazily. `Next:` holds the next exact keyword when a gate applies, or a short instruction when there is no gate.

```markdown
# Human title

| Key | Value |
|---|---|
| workon | 2 |
| status | Planning |
| kind | thin |
| stage | design |
| conventions | pending |
| review-comments | on |
| continue | ask |
| slug | my-activity |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | |

Goal: <one line>
Current milestone: none
Next: start-building
```

In each requirement, list related decisions as `DD: DD1, DD2` and test cases as `TC: TC1 (M1), TC2 (M2)`; use `none` when not yet known. Keep `AC<n>:` and its checks in the requirement when added. TC references point to the milestone containing each case. Existing records without these fields remain valid; add them when the requirement is next updated.

Optional activity-root `worker-guidance.md`: create only when shared guidance benefits multiple jobs or milestones. Keep worker context and MUST/SHOULD/MAY rules concise; reference existing records rather than duplicating them. Include it explicitly in worker inputs.

For new or substantively revised records, lead with the main point and use this order when applicable; omit empty sections. RD: requirement, acceptance checks, DD/TC trace and revision pointers. DD: current decision and interface/invariants, rationale, DC citations and revision pointers. DC: choice, rationale, alternatives and revision pointers. Milestone: outcome, state, inputs/areas, contracts and guidance, checks and evidence. Preserve existing required fields and IDs.

A planning checkpoint milestone has `kind: planning-checkpoint`, its decision, named evidence and provisional follow-on work; ordinary and existing milestones without `kind` remain normal. See `policy/split-milestone.md`.

Milestone example:

```markdown
# M1: Outcome

status: pending
reads: RD1, DD1, REF1
areas: src/export, tests/export

- outcome: <observable result>
- guidance: <MUST/SHOULD/MAY contracts, approach, useful hints, unknowns and logging as applicable>
- tests: <tier, named case, and guidance on what to test>
- evidence: <runnable command and result when known>
```

Use `pending`, `checked`, `removed`, or `superseded`. Preserve checked units and their evidence. Record `Superseded by: M<n> — <aspect>` when an appended milestone replaces part of checked work. Check the milestone only on evidence. Keep test definitions and evidence in the milestone and requirement cross-references in RD. Keep DC out of milestone reads. Split an oversized unit or derive a sibling when that preserves scope. Ask before restructuring a user-authored notes file.
