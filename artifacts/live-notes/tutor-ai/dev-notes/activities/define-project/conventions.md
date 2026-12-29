# Conventions

## CONV1: Document and support paths
- The living report lives in `learning/llvm/docs/` and is created and maintained with the `dev-doc` skill.
- `learning/llvm/docs/` uses `dev-doc` formats `report` and `html` only.
- Local references, programs, patches, and other files that support that report live in repo-root `artifacts/`.
- Do not put that material in `.dev-notes/activities/<slug>/artifacts/` or `.dev-notes/artifacts/`. Those folders are notes and activity scratch space.
- This activity does not scaffold `learning/llvm/docs/`. The first writing activity does that.

## CONV2: Catch-up stays a separate explicit activity
- Create one catch-up activity per intended LLVM sync. Do not sync automatically.
- Diff cited paths from the current pin to the chosen commit. Update sections whose cited files changed.
- Also review parent sections and introductions that refer to a changed sub-section.
- Give each report aspect to a sub-agent.
- A feature activity does not refresh unrelated sections.

## CONV3: What a sync records
- replaces: CONV2
- Account for both small and large high-level drift. The six-month note is an expected rate, not a calendar trigger.
- A small effect updates only the affected sentences, block diagram, dependency, or operation type. A large effect rewrites the high-level claim those items carry.
- Append one Revision chapter entry per sync. Name the LLVM commits and tags, and state what changed.
- Cite a repo path and a symbol. Quote the source lines in the prose. Do not cite a line number.

## Setup, build, test and install notes
- cwd: repo root
- toolchain: a shell with `rg`. Do not install packages. Do not build `llvm-project`. Do not scaffold `learning/llvm/docs/`.
- setup: none
- build: none
- test: `rg -n '^## (Purpose|Audience|Subject|Scale and homes|Navigation)$' .dev-notes/definition.md`
- test: `rg -n '^## (Catch-up|Revision record)$' .dev-notes/definition.md`
- test: `rg -q '^## Purpose$' .dev-notes/definition.md && rg -q '^## Audience$' .dev-notes/definition.md && rg -q '^## Subject$' .dev-notes/definition.md && rg -q '^## Scale and homes$' .dev-notes/definition.md && rg -q '^## Navigation$' .dev-notes/definition.md && rg -q '^## Catch-up$' .dev-notes/definition.md && rg -q '^## Revision record$' .dev-notes/definition.md`
- install: none
