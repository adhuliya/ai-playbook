# Conventions

## CONV1: Outline fidelity
- revised-by: RU2.14
- Keep starter-outline beats as first-class sections or clearly titled frames
- Do not drop SV obligations, policy need, or Lerner/cascading contrast
- Prefer shortening text over deleting a required beat
- Main talk is 15 minutes of speaking; questions are extra; backup slides stay after thank-you with a stated reason

## CONV2: Paper grounding
- Prefer examples, tables, and definitions that already appear under the `main.tex` input tree
- If inventing a teaching micro-example (e.g. `if (*t < 1)`), keep it consistent with PTA + interval view-generation rules in `sv.tex`
- Cite paper figures/tables by their source labels in speaker notes or frame footnotes when space allows

## CONV3: Visual pairing
- Show the TF arrow diagram before the full equation
- Show the same diagram again after policy is introduced
- Keep producer → view → policy → consumer flow visually consistent across slides
- On the example animations, points-to is blue, interval analysis is orange, and live variables is green

## Setup, build, test and install notes
- setup: MacTeX/TeX Live with Beamer + TikZ; `latexmk` and `pdflatex` on PATH
- build: `cd rhpl2026-ppt && make` → `latexmk -pdf` (fast iterative PDF; not defence latex→dvips path)
- test: `cd rhpl2026-ppt && make` exits 0 and yields `main.pdf`; walk the reviewed slide order; confirm the main talk through thank-you is written for 15 minutes of speaking
- install: none (PDF artifact only)
- clean: `cd rhpl2026-ppt && make clean`
