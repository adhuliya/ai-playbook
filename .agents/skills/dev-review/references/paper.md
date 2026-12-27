# Requested review paper

Write a local Markdown paper only when requested, at the user's path or
`design-review.md` in the workspace. Do not overwrite an existing file without
checking with the user, and do not stage or commit it unless asked. Lead with a
BLUF assessment, verdict and most important evidence, then use this structure,
skipping irrelevant sections and scaling depth to scope:

1. **Abstract** (about 150 words max): target, audience, verdict and key reasons.
2. **Introduction**: motivation, scope and contribution.
3. **Background**: concepts and context needed by the reader.
4. **Feature Design** (change) or **System Design** (repository): observable
   behavior, conceptual model, internal flow, key types/APIs and boundaries.
   Cite real locations; show load-bearing public types/APIs in full, eliding
   unrelated glue. Do not invent layers.
5. **Alternate Designs**: 1–2 meaningful alternatives with advantages and
   disadvantages, or state that no meaningful fork was found.
6. **Coverage**: existing tests and behaviors, gaps, stale/weak areas and
   prioritized missing cases.
7. **Evaluation**: prerequisites, commands, minimal input, expected outcome and
   optional negative check, or blocker and closest offline check. Document only;
   run evaluation only if requested.
8. **Comments**: broad then file-specific, ordered Blocker, Major, Minor, Nit;
   include location, impact and suggested direction.
9. **Conclusion and open questions**: verdict and concise rationale. Change
   verdicts: Approve, Approve with nits, Request changes, Block. Repository
   verdicts: Sound, Sound with nits, Needs redesign, Unsound.

Use labeled, captioned Mermaid diagrams with source citations only where they
clarify flow, layers or before/after behavior. Prefer sequence/flowchart for
runtime and class/ER when relationships matter. Scale their number to need.
For a writeup-only paper adapt these sections to its purpose and evidence.
