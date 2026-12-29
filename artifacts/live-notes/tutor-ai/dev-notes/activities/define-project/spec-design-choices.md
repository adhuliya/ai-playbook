# Design Decisions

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

## DC05: Pin plus one shared catch-up guideline
- level: design-choice
- chosen: The report is pinned to one `llvm-project` submodule commit. The charter holds one shared catch-up guideline. A feature activity does not invent its own full-tree refresh. The procedure inside the guideline is still open.
- why: User accepted the pin, and asked for a practical long-run catch-up scheme. Per-activity full refresh does not scale when each activity covers only part of LLVM.
- alternatives:
  - Each section names its own commit and may stay stale: still open as a procedure choice, not the project rule.
  - Charter says only "keep current" and leaves the rule to the first writing activity: rejected; the user wants one shared guideline.

## DC06: Explicit catch-up over cited diffs
- level: design-choice
- chosen: Each intended LLVM sync is an explicitly created catch-up activity. It is not automatic. That activity diffs cited paths from the current pin to the chosen commit, updates only the sections whose cited files changed, then moves the pin. It splits the report into aspects and uses sub-agents so each aspect stays within context. Feature activities do not refresh unrelated sections. How high-level concept drift is detected is still open.
- why: User accepted option (a), asked for sub-agents per aspect, and stated that each sync is an explicit activity.
- alternatives:
  - Feature activity refreshes only the paths it edits, leaving mixed pins: rejected.
  - Catch-up re-reads the whole report: rejected.
  - Automatic catch-up on every LLVM commit: rejected; the user creates one activity per intended sync.

## DC07: Upward drift from a changed sub-section
- level: design-choice
- chosen: Catch-up reviews a section whose cited files changed, and it also reviews higher-level text that refers to that section, including a parent section and an introduction. A sub-section change can shift that higher-level concept by a small or a large degree. Both degrees are in scope. Small shifts are the common case, on the order of some part of LLVM every six months. Large shifts are rarer. How much of the parent text is rewritten for each degree is still open.
- why: User accepted option (a) and added indirect references. A file diff alone misses a parent claim that only points at the sub-section.
- alternatives:
  - Review only the section whose files changed: rejected; parent and introduction references can go stale.
  - Add a release-notes pass for uncited features: rejected with option (a).
  - Refresh high-level chapters only on a separate slower activity: rejected with option (a).

## DC08: Small and large edits, plus a Revision chapter
- level: design-choice
- chosen: Label each upward effect small or large. A small effect updates only the affected sentences, block diagram, dependency, or operation type. A large effect rewrites the high-level claim, including the diagram, dependency, or operation type that carries that claim. The report keeps a Revision chapter. Each catch-up appends one entry. The entry names the LLVM commits and tags for that sync and states what changed.
- why: User accepted a small-versus-large split and added diagrams, dependencies, operation types, and a Revision chapter that records commits and tags.
- alternatives:
  - Always rewrite the parent summary: rejected.
  - Touch the parent only on a large effect: rejected; a small effect can still change a sentence, a diagram, a dependency, or an operation type.
  - No revision log: rejected; the user wants each sync recorded.

## DC09: Cite a path and a symbol
- level: design-choice
- chosen: A citation names a repo path and a symbol. The symbol is a function, a class, a TableGen definition, or a heading. The report quotes the source lines in the prose. The citation does not use a line number. Catch-up diffs the path and re-reads the symbol.
- why: User chose (a). Quoted lines stay in the prose. The locator does not rot when nearby lines move.
- alternatives:
  - Path and line number: rejected; a line shift is not a concept change.
  - Path only: rejected; a whole-file re-read is wider than the claim.

## DC10: Charter section order
- level: design-choice
- chosen: `.dev-notes/definition.md` uses one H1 and these H2 sections, in order: Purpose, Audience, Subject, Scale and homes, Navigation, Catch-up, Revision record.
- why: Each section is the home of one requirements cluster. A later activity can open one section.
- alternatives:
  - Keep the dump headings Qualities, Whats, and Resources: rejected; that shape mixes policy with a question list.
  - Put the catch-up guideline in a second file: rejected; the charter stays one file.
