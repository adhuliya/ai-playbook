# `spec-design-choices.md`

H1: `# Design Decisions`. Entries: `## DC<nn>: <title>`. Parent-only and
append-only (except `fix-activity`): append when a real choice is made,
never delete or rewrite history, and supersede with a new entry that says
`replaces: DC<nn>`. Skip micro-choices recoverable from code. Choosing new
code over a clear existing helper is a real choice: record a strong reason.
Supersede a prior reinvention choice only when necessary, not as a casual
norm. Hard max ~200 words per entry. `level` is exactly one of:

- `design-choice`: a UI or software-facing contract (same coverage as RD
  `end-user-interface` / `software-interface`). Feeds `spec-design.md`
  (**Design document**) in full.
- `major-implementation-detail`: internal, but individually mentioned in
  `spec-design.md`. Test: costly if unknown, or reversal ripples across
  components.
- `implementation-detail`: internal; summarized (not copied) in
  `spec-design.md`.

When unsure between adjacent levels, pick the higher; the user may
downgrade. A `DD<n>` in `spec-design.md` cites the current entry. The
`alternatives` list is the work a milestone must not do, and why.
