---
name: dev-review
description: >-
  Review code changes, repositories, technical writeups, or code and writeup
  together. Give an interactive, findings-first review; write a design review
  paper only on request. Use for code, design, documentation or paper reviews.
---

# dev-review

Infer scope and mode from the request and material: code, writeup, or both.
Ask only when the target or intended scope is unclear. Read the relevant
reference(s); for both, also read `references/combined.md`. For a requested
paper read `references/paper.md`. Resolve instructions and constraints before
reviewing; do not edit reviewed material unless the user asks for fixes.

## Review workflow

1. Establish target, audience, purpose, and scope from context. For a large
   target, map and prioritize it before bounded, progressively deeper reads.
2. Conduct at least one **positive critique** (strengths to preserve) and one
   **negative critique** (weaknesses, risks and gaps). Use separate agents when
   available and permitted; otherwise perform distinct passes inline. Add
   specialists for domain facts general reviewers might miss when complexity or
   risk warrants it. See `references/specialists.md`.
3. Verify claims against the material; reconcile disagreements and mark
   uncertainty. Cite locations for actionable findings. Distinguish evidence,
   inference and questions; do not invent defects or praise.
4. Review interactively using BLUF: lead with the assessment and most important
   findings, their impact and suggested direction. Then discuss evidence,
   strengths, tradeoffs and open questions. Ask about ambiguous intent rather
   than silently changing meaning; continue independent review while waiting.
   Scale detail to the task and avoid overwhelming the user with minor issues.
5. Produce a paper only when requested. Do not commit review artifacts unless
   asked. Report scope, unreviewed areas and checks actually performed.

| Task | Read |
|------|------|
| Code change or repository | `references/code.md` |
| Technical writeup | `references/writeup.md` |
| Code and writeup together | both above + `references/combined.md` |
| Critique and specialist assignments | `references/specialists.md` |
| Requested paper | `references/paper.md` |
