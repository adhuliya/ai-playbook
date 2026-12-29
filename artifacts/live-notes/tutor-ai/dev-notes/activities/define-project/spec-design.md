# Design

## Current Design

The only product file is `.dev-notes/definition.md`. Do not scaffold `learning/llvm/docs/` and do not write the report. The H1 names the project. The H2 order is Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record (DD8). Purpose, audience, subject, scale, homes, and navigation are one writing pass. Catch-up and the revision record are the next pass. Catch-up text follows the pin, the explicit sync, upward review, the small-versus-large rule, and path-and-symbol citations (DD5, DD6, DD7). It does not add a refresh script. Heading checks are the runnable evidence. Each case also requires a read of that section for the named phrase.

## Decisions

### DD1: Charter-only deliverable
- cites: DC01
- This activity rewrites `.dev-notes/definition.md` and stops there. It does not add a future-activity roadmap or a first-report content spine. Later activities plan their own work from that charter.

### DD2: Personal audience
- cites: DC02
- The charter speaks to you as the only reader. It does not explain LLVM for a peer, a student, or a new contributor.

### DD3: Report home and support files
- cites: DC03
- The living report lives in `learning/llvm/docs/` and grows in place from about 7 pages into the book. Later writing activities create and maintain it with the `dev-doc` skill. Local references, programs, patches, and other support files live in repo-root `artifacts/`. This activity does not scaffold `learning/llvm/docs/`.

### DD4: Report and HTML formats
- cites: DC04
- The charter commits `learning/llvm/docs/` to `dev-doc` formats `report` and `html` only. It does not commit to `deck`, `poster`, `cheatsheet`, `docx`, or `latex`.

### DD5: Pin and shared catch-up guideline
- cites: DC05, DC06
- The charter states that the report describes one `llvm-project` submodule commit, and it contains the one catch-up guideline for that pin. Each intended sync is a new catch-up activity. That activity diffs cited paths, updates the sections those paths affect, and reviews parent and introduction text that refers to a changed sub-section. Sub-agents take separate aspects. The pin moves after that work. Feature activities do not refresh unrelated sections.

### DD6: Small and large edits, plus a Revision chapter
- cites: DC07, DC08
- A small effect updates only the affected sentences, block diagram, dependency, or operation type. A large effect rewrites the high-level claim, including the diagram, dependency, or operation type that carries it. The report keeps a Revision chapter. Each catch-up appends one entry that names the LLVM commits and tags for that sync and states what changed.

### DD7: Cite a path and a symbol
- cites: DC09
- A citation names a repo path and a symbol. The symbol is a function, a class, a TableGen definition, or a heading. The prose quotes the source lines. The citation does not use a line number. Catch-up diffs the path and re-reads the symbol.

### DD8: Charter section order
- cites: DC10
- `.dev-notes/definition.md` uses one H1 and these H2 sections, in order: Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record.

## Test Plan

- TC1 (RD1, charter file): unit charter-file: charter-file-exists; e2e: charter-covers-goal
- TC2 (RD2, scale): unit scale: names-seven-pages-and-growth
- TC3 (RD3, navigation): unit navigation: names-levels-and-source
- TC4 (RD4, audience): unit audience: reader-is-you
- TC5 (RD5, homes): unit homes: names-docs-and-artifacts; integration homes-boundary: docs-uses-dev-doc-report-html
- TC6 (RD6, subject): unit subject: names-c11-ir-riscv
- TC7 (RD7, catch-up): unit catch-up: names-pin-citation-and-explicit-sync; integration catch-up-boundary: parents-and-small-large
- TC8 (RD8, revision): unit revision: names-revision-chapter

## Traceability

| RD | TC | Test cases | Paths |
|---|---|---|---|
| RD1 | TC1 | unit: charter-file-exists (done by M1); e2e: charter-covers-goal (done by M3) | `.dev-notes/definition.md` |
| RD2 | TC2 | unit: names-seven-pages-and-growth (done by M1) | `.dev-notes/definition.md` |
| RD3 | TC3 | unit: names-levels-and-source (done by M1) | `.dev-notes/definition.md` |
| RD4 | TC4 | unit: reader-is-you (done by M1) | `.dev-notes/definition.md` |
| RD5 | TC5 | unit: names-docs-and-artifacts (done by M1); integration: docs-uses-dev-doc-report-html (done by M1) | `.dev-notes/definition.md` |
| RD6 | TC6 | unit: names-c11-ir-riscv (done by M1) | `.dev-notes/definition.md` |
| RD7 | TC7 | unit: names-pin-citation-and-explicit-sync (done by M2); integration: parents-and-small-large (done by M2) | `.dev-notes/definition.md` |
| RD8 | TC8 | unit: names-revision-chapter (done by M2) | `.dev-notes/definition.md` |
