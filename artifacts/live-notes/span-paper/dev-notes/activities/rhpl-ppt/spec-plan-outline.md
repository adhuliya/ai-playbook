# Plan Outline

Build a RHPL 2026 Beamer PDF on SPAN that Raghavan Komondoor can speak in 15 minutes, with questions extra. Keep the starter beats and the reviewed order: results at the end, cascading and Lerner just before novelty, and three backup slides after thank-you. Ground claims in the journal paper. Done when the PDF builds, the reviewed beats are present, and the main talk is written for 15 minutes of speaking.

- Deck delivery (details: `agent-activity.md` M1–M4)
  - M1: Full outline Beamer PDF — checked; parts: `rhpl2026-ppt/`; tests: e2e PDF build + outline-check
  - M2: Apply the first review — motivating figure, accepted-SCP wording, result tables; tests: build-pdf + content-check
  - M3: Apply the guide-feedback review — payoff, separate views, overlays, policy, end results, backup slides; tests: build-pdf + content-check
  - M4: Fit the main talk to 15 minutes of speaking — checked; parts: `rhpl2026-ppt/`; tests: build-pdf + speak-fit
  - M5: Apply the CFG-animation review — checked; parts: `rhpl2026-ppt/`; tests: build-pdf + content-check + speak-fit
- Decisions: Beamer under `rhpl2026-ppt/`, not PowerPoint and not an edit of the defence deck. Reviewed slide order replaces the starter middle placement of results. Speaking length is 15 minutes; questions are extra. Journal accepted at SCP.
- More: `agent-activity.md` `# Current Plan`
