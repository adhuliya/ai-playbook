# Design Decisions

## DC01: Beamer PDF deck location
- level: design-choice
- chosen: New Beamer project at `rhpl2026-ppt/`, PDF via latex build
- why: User requires PDF; repo already has a working Beamer toolchain in `20260223-defence/ppt/`; keeps RHPL talk separate from the defence narrative
- alternatives:
  - Edit defence deck in place: mixes audiences and lengths; harder to keep RHPL outline clean
  - PowerPoint/pptx export: poorer fit with existing LaTeX macros and paper math

## DC02: Starter outline as structure source of record
- level: design-choice
- chosen: Slide order and required beats follow `misc/rhpl-ppt.md`; paper supplies technical substance
- why: User already fixed the talk shape; reduces inventing a second outline
- alternatives:
  - Mirror full defence part structure: too long for 20 minutes; different emphasis

## DC03: Reuse defence style, selective content
- level: major-implementation-detail
- chosen: Reuse Beamer style/macros and selected single-statement / results slides as starting material; rewrite for RHPL outline and journal wording
- why: Saves diagram and macro work; defence already has PTA–LV statement illustrations and results frames
- alternatives:
  - Rebuild every diagram from scratch: slower, no gain for a short talk

## DC04: Fast PDF via latexmk Makefile
- level: implementation-detail
- chosen: New lean Beamer + TikZ under `rhpl2026-ppt/` built with `make` → `latexmk -pdf`
- why: User asked for quick PDF builds; defence `latex`→`dvips`→`ps2pdf` path is slow and ties to PSTricks
- alternatives:
  - Copy defence Makefile toolchain: works but slow iteration for RHPL drafting

## DC05: Reviewed talk order
- level: design-choice
- replaces: DC02
- revised-by: RU2.11, RU2.12
- chosen: Keep every starter beat, but place all result tables at the end, introduce cascading and Lerner on one slide just before novelty, and put the journal walk plus the two how-they-work slides after thank-you.
- why: Guide feedback and the user notes ask for results together, fewer baseline comparisons in the main talk, and public backup slides only with a stated reason.
- alternatives:
  - Keep the starter order with the journal results table in the middle: the later result slides then repeat the same story.
  - Compare cascading and Lerner on every example slide: the audience hears the names before the methods are explained.

## DC06: Fifteen-minute speaking length
- level: design-choice
- revised-by: RU2.14
- chosen: Main talk is 15 minutes of speaking. Questions are extra. Backup slides stay after thank-you, each with a stated reason.
- why: Guide feedback changed the slot from 20 minutes including questions. The PDF is public, so extra slides need a reason.
- alternatives:
  - Keep 20 minutes including questions: that length no longer matches the guide.
  - Put unused material in the main talk: the speaking slot cannot hold it.

## DC07: CFG animation and analysis colors
- level: design-choice
- revised-by: RU3.1, RU3.2, RU3.3, RU3.4
- chosen: The interval example, the live-variables example, and the journal walk animate a TikZ CFG beside facts, views, and computed facts. Points-to is blue, interval analysis is orange, and live variables is green. A view keeps the producer color. A computed fact uses the consumer color.
- why: The user asked for a diagram walk instead of bullet overlays, and for color so the two analyses stay distinct. TikZ keeps the current pdflatex build.
- alternatives:
  - Keep bullet overlays: the sequence of facts and views is harder to follow.
  - Switch the deck to PSTricks: the current Makefile builds with pdflatex.
