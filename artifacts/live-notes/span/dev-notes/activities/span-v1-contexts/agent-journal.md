# Journal

## Created: Finish call strings and value contexts (→ Planning)
- goal: k-limiting call strings and the value-context method on all four analyses
- from: derived-from `span-v1` (parent M5)
- next: finish the planning grill, then file review and `approve-plan`

## Approved: Finish call strings and value contexts (Planning → Approved)
- plan accepted: RD1–RD5, DD1–DD6, milestones M1–M5, e2e `contexts-dev-suite`
- conventions accepted in the same turn
- next: `start-building`

## Building: Finish call strings and value contexts (Approved → Active)
- engineering starts at M1, the context-code audit
- next: M1 pipeline, then ask for `continue`

## Milestone: M1 context-code audit
- collate pass: `artifacts/bg/M1/collate.md`. Evidence and `waveA_inter` smoke passed. RD1 done by M1.
- review: `artifacts/context-review.md`. Baseline: `artifacts/context-baseline.md`. No product edit, so no commit.
- next: `continue` for M2

## Milestone: M2 Spec inter runner and intended call exit
- collate pass: `artifacts/bg/M2/collate.md`. Cases `intended-call-exit-forward`, `intended-call-exit-backward`, and `spec-inter-direct-call` passed. Evidence command exited 0.
- paths: `span/pkg/analysis/call_protocol.go`, `spec_inter.go`, and their tests. `spec_inter.go` is on the new-file coverage list.
- next: M3 call strings. Continue mode is auto.

## Milestone: M3 call strings on the four analyses
- first collate failed on livevars. Repair kept the hand fact. Second collate pass: `artifacts/bg/M3/collate.md`.
- cases `kcs-extend-merge`, `kcs-four-analyses`, and `kcs-programs` passed. `--mode=inter` runs the four analyses on the Spec call-string runner.
- next: M4 value contexts. Continue mode is auto.

## Milestone: M4 value contexts on the four analyses
- collate pass: `artifacts/bg/M4/collate.md`. Key, reuse, SCC, four-analysis, and `valuectx-programs` cases passed.
- `--context=value` selects value contexts. A missing `--context` stays on call strings.
- next: M5 driver gates and `contexts-dev-suite`. Continue mode is auto.

## Pause: M5 scale repair still open (Active → Paused)
- why: user asked to pause.
- done: M1 through M4 checked. M5 first collate failed. Scale repair restarted at lower cost.
- next: resume-work
- watch: milestone M5, final file artifacts/bg/M5/collate.md. Repair report not written. Measurement may still be running.
