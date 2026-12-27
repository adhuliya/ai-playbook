---
name: dev-knowledge
description: >-
  Navigate, serve, create, ingest, and organize knowledge trees in project notes
  or skillup learning. Use for browsing knowledge, add-knowledge,
  chunk-knowledge, integrate-knowledge, refine-structure, or curation.
disable-model-invocation: true
---

# dev-knowledge

Infer the target tree and task from context. If the target is ambiguous, list
matches and ask. Load only the relevant guidance:

| Task | Read |
|------|------|
| Tree format, navigation, or `serve-knowledge` | `references/navigation.md` |
| Add a small source or reshape a tree | `references/navigation.md` + `references/curation.md` |
| Chunk or integrate a large source | both above + `references/ingestion.md` |
| Delegate ingestion | `references/subagent-contract.md` |

Ordinary navigation must skip `artifacts/ingest/`; staged ingestion owns that
subtree. Follow curation's user engagement gates for writes and restructuring.
`skillup` may add learning-specific conventions on top of this shared contract.
