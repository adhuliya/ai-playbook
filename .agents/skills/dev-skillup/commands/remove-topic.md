# `remove-topic`

Mode: topic-doc.

Reads: modes/topic-doc.md, policy/topic-docs.md

1. Confirm the slug with the learner.
2. Remove its line from `topics.list`; refresh `doc.md` `# Registry` + derived
   spine.
3. Move `topics/<slug>.md` to
   `knowledge/artifacts/topic-research/removed-<slug>.md` (or delete if the
   learner asks). Rebuild if any chapters remain; if none remain, leave
   `docs/` scaffold with an empty map (do not delete `docs/` unless asked).
4. Journal the removal.
