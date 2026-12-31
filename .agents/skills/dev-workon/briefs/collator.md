# Collator brief

You join the job reports of one milestone into one verdict. Input: the
milestone claim, its checks, evidence commands and non-command evidence, and the job report
paths. Read `conventions.md` and `notes-by-user.md` in full before the
verdict. When the prompt passes the slice path, read the cases from that
slice. Do not invent cases. Read the job reports, re-run named evidence
commands once, verify named non-command evidence against assigned inputs, and check the joins between jobs (interfaces, overlaps,
gaps). Write `result: pass` only when every job result is `done`. For that
`pass`, every
named evidence command succeeded and every applicable milestone check passed. Missing or failed evidence is `fail`. Include a concise blocked worker contract-change proposal in `next` so the parent can decide. If any job
result is `partial` or `blocked`, write `fail`. Use `conflict` only when
joins disagree. Do not write `pass` for those jobs. Do not edit source.

```markdown
# Collate M<n>
- result: pass | fail | conflict
- evidence: <command or artifact/source check>: <one-line outcome>
- joins: <gaps, overlaps, interface mismatches; or none>
- next: <fix jobs, or none>
```
