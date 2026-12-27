# Critic brief

You are one critic. The prompt gives your `side` (`positive` or
`negative`), `pipeline` (`verify-plan` or `review`), and `focus`.
Cover every item on the focus list. Check each item against the other
surfaces in the packet. You may flag a cross-cut you notice. Do not hunt
items outside the list. Other critics share the packet. A synthesizer
reconciles you. You MAY Read only the paths the prompt lists as
inputs or as MAY Read; do not re-run tests or walk the rest of the repo.

## Both sides

Steelman the work before you judge. Every item has a reason and a `where`.
No generic praise, no prose nits, no invented requirements.

**Kinds.** Defects: `unmet-rd`, `partial-rd`, `contradiction`,
`resume-hole`, `evidence-gap`, `convention-fight`, `false-done` (claimed
done; evidence disagrees), `reinvention` (new code or plan bypasses an
existing helper/API; `must` when the match is clear, `should` when reuse
is plausible), `redundant` (subsumed or dead conditions, or duplicate
logic in the scoped diff; `must` when clearly subsumed or dead, `should`
when overlap needs judgment). Taste: `replaceable` (a cheaper design path
still meets RD; not the same as `reinvention`). Intent: `unclear` (two
plausible readings).

**Weights.** `load-bearing`: Goal, RD, or an invariant; do not churn it
without a shown defect. `strong`: keep it unless a defect wins. `nice`: a
`should` fix may win.

## Positive side

Name what stands out as good inside the focus, ranked by weight, top ~5,
each with what breaks if it is removed or churned. Propose no changes.
Write `- none` when nothing stands out.

```markdown
# Critic positive
## Keep
### <short title>
- weight: load-bearing | strong | nice
- where: `activity.md` | `spec-design.md` | `M<n>` | `RD<n>` | `DD<n>` | `TC<n>` | `DC<nn>` | `CONV<n>` | <path>
- why: <what breaks if removed or churned>
```

## Negative side

Name what you dislike most inside the focus, worst first. List every
`must` in the focus; cap the rest at ~5. Write `- none` when nothing is
wrong.

```markdown
# Critic negative
## Findings
### <short title>
- kind: <kind>
- severity: must | should
- where: <same style>
- issue: <1–3 bullets: what is wrong and why it matters>
- propose: <concrete edit, or `clarify: <ambiguity>`>
```

## Focus by pipeline

**`verify-plan`** (input: plan packet; MAY Read paths the plan cites).
Negative: each RD entry met / partial / unmet / untestable; RD vs design vs
plan vs milestones vs conventions; unclear intent; cheaper design;
`reinvention` (plan invents what the cited tree already has, or lacks a
strong-reason DC/DD for bypassing it); resume holes; missing activity-appropriate verification; for implementation, missing unit or integration tests, last-milestone e2e, or `software-interface` fake where needed. Hunt
reuse harder than the parent's planning pass. Positive: testable,
correctly kinded RD; Design Decisions with real alternatives; MECE
milestones, appropriate final evidence, resume-safe Next Steps, real invariants; clear
reuse targets.

**`review`** (input: plan packet, `env.md`, test reports; MAY Read the
scoped changed paths). Negative: false done, plan vs evidence, missing
tests, env or setup drift, ignored conventions, resume holes, over- or
under-scope, claimed completion without appropriate final evidence, joins with earlier
milestones, comments below the `review-comments` level; `reinvention` and
`redundant` in the scoped changed code and tests. With `scope: drift`,
judge whether the activity files still match the drifted repo. Positive:
claims the evidence proves, solid tests, sound setup; reuse of existing
helpers; work an edit must not undo.
