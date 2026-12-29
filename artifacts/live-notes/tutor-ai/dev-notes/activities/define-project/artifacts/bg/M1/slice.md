# Slice M1

## Current Design

The only product file is `.dev-notes/definition.md`. Do not scaffold `learning/llvm/docs/` and do not write the report. The H1 names the project. The H2 order is Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record (DD8). Purpose, audience, subject, scale, homes, and navigation are one writing pass. Catch-up and the revision record are the next pass. Catch-up text follows the pin, the explicit sync, upward review, the small-versus-large rule, and path-and-symbol citations (DD5, DD6, DD7). It does not add a refresh script. Heading checks are the runnable evidence. Each case also requires a read of that section for the named phrase.


- [ ] M1: Write purpose through navigation
  Replace the idea dump with the charter's first five sections in `.dev-notes/definition.md`: Purpose, Audience, Subject, Scale and homes, and Navigation.
  - reads: RD1, RD2, RD3, RD4, RD5, RD6, DD1, DD2, DD3, DD4, DD8, REF1
  - tests:
    - unit charter-file: charter-file-exists: the file has the H1 and the first five H2s
    - unit audience: reader-is-you: the Audience section says you are the only reader
    - unit subject: names-c11-ir-riscv: the Subject section names C11, LLVM IR, and the RISCV backend
    - unit scale: names-seven-pages-and-growth: the Scale section names about 7 pages and growth in place
    - unit homes: names-docs-and-artifacts: the Scale section names `learning/llvm/docs/` and `artifacts/`
    - unit navigation: names-levels-and-source: the Navigation section names several levels and real source lines
    - integration homes-boundary: docs-uses-dev-doc-report-html: `learning/llvm/docs/` is tied to `dev-doc` formats `report` and `html`
  - evidence:
    - `rg -n '^## (Purpose|Audience|Subject|Scale and homes|Navigation)$' .dev-notes/definition.md`

## RD1: Durable project charter in definition.md
- kind: end-user-interface
- Rewrite `.dev-notes/definition.md` into a short, stable project charter a fresh agent can trust. Keep the vision, qualities, and "Whats?" intent from the dump. Drop raw brainstorm tone. Make the file the single home for project scope. This activity's only product file is that charter (DC01).


## RD2: Scale ladder without shipping content
- kind: internal-behavior
- Define start-small (about a 7-page report) and expand-on-demand toward a book as project policy. This activity must not create the report, the book, a topic spine, or a named activity roadmap (DC01). The charter states the scale policy and the content home (DC03). Later activities choose topics and steps.


## RD3: High-level ↔ source navigation as the primary need
- kind: end-user-interface
- The charter must center your need: keep a usable high-level picture at several levels, still work against real LLVM source lines, and map feature work across components without drowning in uncorrelated detail.


## RD4: Personal audience
- kind: end-user-interface
- Write the charter for you alone, as a working reference while you change LLVM (DC02). Do not add teaching material for peers, students, or new contributors.


## RD5: Document home and support files
- kind: internal-behavior
- The charter must name `learning/llvm/docs/` as the one living report, maintained with the `dev-doc` skill, and repo-root `artifacts/` as the home for local references, programs, patches, and other files that support that report (DC03). Formats are `report` and `html` only (DC04). Those paths are not `.dev-notes/activities/` scratch space. This activity records the policy. It does not scaffold `learning/llvm/docs/`.


## RD6: Subject bound from the dump
- kind: end-user-interface
- The charter keeps the dump's subject. Cover LLVM and its tools and libraries. Map compiler theory to concrete source. Describe data and operations at several levels, with lower levels as black boxes that have clear inputs and outputs. Include diagrams, a core mental model, and how a feature crosses compiler phases. Focus on C11, with some C++. Cover small subsystems (command line, common data structures, coding conventions, TableGen). Tell you how to try a feature from the command line. Emphasize LLVM IR, lowering to machine instructions, and the RISCV backend. Point local standards and tool docs at repo-root `artifacts/` (C11, ELF, compiler theory, linker scripts, and similar). Word every "try it" line for you, not for a class (DC02).


## Cases
- RD1: unit: charter-file-exists (planned for M1)
- RD2: unit: names-seven-pages-and-growth (planned for M1)
- RD3: unit: names-levels-and-source (planned for M1)
- RD4: unit: reader-is-you (planned for M1)
- RD5: unit: names-docs-and-artifacts (planned for M1)
- RD5: integration: docs-uses-dev-doc-report-html (planned for M1)
- RD6: unit: names-c11-ir-riscv (planned for M1)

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


### DD8: Charter section order
- cites: DC10
- `.dev-notes/definition.md` uses one H1 and these H2 sections, in order: Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record.


## DC01: Charter-only deliverable
- level: design-choice
- chosen: Rewrite `.dev-notes/definition.md` only. No future-activity roadmap and no first-report content spine in this activity.
- why: User chose (a). Future activities invent their own roadmaps. Keeps this activity a charter, not a plan of books.
- alternatives:
  - Definition plus named activity roadmap: rejected; user wants later activities free to plan.
  - Definition plus 7-page topic spine: rejected; topic order belongs to the activity that writes the report.


## DC02: Personal audience
- level: design-choice
- chosen: The charter and later material are a personal working reference for you while you implement LLVM features.
- why: User chose (a). The pain is your own loss of the high-level picture while reading source.
- alternatives:
  - You first, readable by a peer later: rejected; extra teaching voice is out of scope.
  - Broader teaching audience: rejected; background for newcomers is not the goal.


## DC03: One growing report under learning/llvm/docs/
- level: design-choice
- chosen: One living report starts near 7 pages and grows in place into the book. Home is `learning/llvm/docs/`, created and maintained with the `dev-doc` skill. Local references, programs, patches, and other support files live in repo-root `artifacts/`.
- why: User chose option (a) and named both folders and the skill. Later activities build on the same report instead of a note tree or a second book.
- alternatives:
  - `.dev-notes/knowledge/` as the source of truth: rejected; the user wants one report that expands.
  - Charter names no content home: rejected; the user named `learning/llvm/docs/` and `artifacts/`.


## DC04: Report and HTML only
- level: design-choice
- chosen: `learning/llvm/docs/` uses the `dev-doc` formats `report` and `html` only. `report` is Pandoc Markdown to a Typst PDF. `html` is the Markdown preview.
- why: User chose (a). A growing written report needs a PDF and a preview. Other exports are out of the charter.
- alternatives:
  - Add `docx`: rejected.
  - Add `latex`: rejected.
  - `report` only: rejected; the HTML preview stays.


## DC10: Charter section order
- level: design-choice
- chosen: `.dev-notes/definition.md` uses one H1 and these H2 sections, in order: Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record.
- why: Each section is the home of one requirements cluster. A later activity can open one section.
- alternatives:
  - Keep the dump headings Qualities, Whats, and Resources: rejected; that shape mixes policy with a question list.
  - Put the catch-up guideline in a second file: rejected; the charter stays one file.

- REF1: User project-definition dump
  - source: `.dev-notes/definition.md`
  - kept: context-only
  - learned: Book qualities, "Whats?" questions, and local resource list (C11, ELF, compiler theory, tool docs). Raw material for the charter rewrite.

