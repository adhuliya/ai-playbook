---
name: dev-guides
description: >-
  Create, update, or audit hierarchical dev-guide.md files in a project.
  Use when the user requests a dev guide or a guide audit.
disable-model-invocation: true
---

# Dev guides

Create and maintain lean orientation guides for developers and agents. Run from
the target repository root. The live project is the source of truth; inspect it
and relevant existing guides before making changes. Do not invent policy.

Store guides under the owning root's `.dev-notes/dev-guides/`. Put the root
guide at `.dev-notes/dev-guides/dev-guide.md`; mirror descendant paths, e.g.
`src/api/` uses `.dev-notes/dev-guides/src/api/dev-guide.md`. Parent and module
guide homes can coexist. Use `scripts/find-guides.sh [PATH...]` from this skill
to find the nearest applicable guide; it searches ancestor homes to filesystem
root and prints each guide once with its covered paths. With no path it uses
the current directory. Use `-v` for absolute guide locations, `--trace` for
lookup attempts and access issues, and `--help` for options. Existing directories
are searched as directories; other paths are treated as files, including paths
that do not yet exist. Guides are sparse: create one when a meaningful work-entry
directory has enough important, specific context to justify it. Otherwise rely
on the nearest ancestor guide. Skip generated output, caches, empty and trivial
leaf directories unless a meaningful exception warrants a guide.

Each guide gives its directory's purpose and the essential context needed to
work there: important invariants, commands, gotchas, or non-obvious entry points.
Keep child-directory details in their own guides; mention a child here only when
its role matters at this level. The Artifacts table is selective, not a directory
listing. Avoid duplication of ancestor guides, project vision, tutorials, API
references, guide policy, dates, and parent/child navigation lists.

Aim for fewer than 500 tokens per guide. Exceed this soft target only when the
extra information is essential and cannot reasonably live in a more specific
guide. Use free text, bullets, or short headings as useful. Omit Artifacts when
there are no useful entries. Template:

```markdown
# <directory> -- Dev-Guide

<Brief purpose and essential working context.>

## Artifacts

| Name | Description |
|------|-------------|
| `<entry point>` | <Why it matters? Summarise some of the items it may contain> |
| `term` | <What it is? Where is it needed?> |
```

For an initial set, inspect the project and create the root and useful subtree
guides. For ordinary changes, update affected guides and any obviously stale
ancestor details. For an audit, review all existing guides, correct stale facts,
remove redundant content, and add, merge, or remove guides where warranted;
preserve useful information in the appropriate guide. Ask the user only when a
consequential decision cannot be resolved from the project or instructions.
Existing README files are outside this skill's scope, except for repairing links
broken by guide moves.
