# `rename-topic`

Mode: topic-doc.

Reads: modes/topic-doc.md, policy/topic-docs.md

1. Confirm old slug → new slug and/or new title.
2. Refuse if the new slug already exists.
3. `git mv` / rename `topics/<old>.md` → `topics/<new>.md`; rewrite that line in
   `topics.list`; update `doc.md` `# Registry` + spine + any in-repo links to the
   old path; rebuild.
