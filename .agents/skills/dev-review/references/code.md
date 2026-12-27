# Code review

Resolve change (PR/MR, commit, range or branch) versus whole repository from
context; ask when ambiguous. For a change, resolve an explicit target first,
then an open PR/MR or branch versus upstream/base; ask if still unclear. Use
git for diffs; hosting tools are optional metadata. For a repository use the
specified root or workspace root; ask if multiple roots are plausible.

Map entrypoints, important paths, boundaries and risk before deep reading.
Review observable behavior, invariants, information flow, APIs and integration;
check correctness, failure modes and relevant security/concurrency/durability.
Inspect existing tests, gaps, stale tests and useful missing cases. Ground every
finding in a real location, describe its impact and suggest a direction; rank
Blocker, Major, Minor or Nit where useful. Compare meaningful alternatives and
their tradeoffs when they aid the decision. Don't invent layers or demand a
rewrite without a substantiated reason.

Run checks when appropriate and authorized; report what ran and what did not.
For a requested paper, document evaluation prerequisites, commands, expected
results and a negative check or the closest offline alternative. Follow an
explicit request not to run tests.
