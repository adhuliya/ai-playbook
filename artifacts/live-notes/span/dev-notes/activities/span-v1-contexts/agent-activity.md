# Finish call strings and value contexts

| Key | Value |
|---|---|
| status | Paused |
| kind | full |
| stage | design |
| conventions | ok |
| review-comments | on |
| continue | auto |
| slug | span-v1-contexts |
| branch | none |
| base-branch | main |
| ticket | none |
| notes | prior: Active |

# Goal

Add k-limiting call strings and the value-context method on the Spec runner, using the intended call exit, and run both methods on Liveness, Reaching Definitions, Interval, and Points-to. `span analyze --mode=inter` selects the method. The sibling ends with a green suite at the coverage gates and a dev-suite check of both methods.

# Scope

In: audit of the existing call-string IPA; a Spec inter runner; the intended call exit; k-limiting call strings; value contexts with reuse and SCC summary; driver flags; tests, docs, and the coverage gates. Out: SPAN, Lerner, and cascading; the full benchmark comparison; `span link`; `slang`; languages other than C; resolving indirect call targets.

This sibling is layer E of SPAN v1. The engine sibling is Complete. The next sibling implements the three approaches.

# Background and Special Notes

- Source tasks: `docs/TODO.md` items 5 and 6.
- Existing `--mode=inter` uses legacy call-string IPA, `--k` in 1..4, default 2. `reachingdefs` and `interval` have no inter path yet.
- User choices: forward value context is the callee entry fact; backward uses the exit seed; a bidirectional analysis uses both; SCC detection uses a call stack; after detection, use the recursion summary; Spec runner and the intended call exit; `--context=callstring|value`; indirect calls use the sound stub; coverage gates 90/80; e2e both methods and four analyses at k=2; reuse equal value contexts across call sites in a caller until the fixed point.
- Benchmarks stay in `not-for-git/`. Unrelated edits `docs/xtu.md` and `misc/notes.txt` stay untouched.

# Current Design

See `spec-design.md`.

# Current Plan

Audit the existing call-string path first (M1). Build the Spec inter runner and the intended call exit (M2). Add k-limiting call strings on the four analyses (M3), then value contexts with reuse and SCC summary (M4). Finish the driver flag, docs, coverage gates, and the dev-suite check (M5). Each milestone writes its failing tests first. The legacy IPA path stays until the user approves a retirement.

# Milestones

- [x] M1: Audit the existing context code
  Review `callstrings.go`, `run_ipa.go`, the inter path of `span analyze`, and the Spec call protocol. Write `artifacts/context-review.md` with each finding and its decision. Record whether the current inter lit test still runs. Touches `span/pkg/analysis`, `span/pkg/cmdline`, and `artifacts/` (read only, plus the review file).
  - reads: RD1, DD1, DD4
  - tests:
    - integration: `context-audit-baseline`: the review file exists, and the current inter smoke still runs or the failure is recorded
  - evidence:
    - `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/..."`
- [x] M2: Spec inter runner and the intended call exit
  Build the inter runner on Spec. Implement the intended call exit for forward and backward direct calls. Keep the sound stub for indirect calls and callees with no body. Touches `span/pkg/analysis` and its tests.
  - reads: RD2, RD3, DD2, DD3
  - tests:
    - unit: `intended-call-exit-forward`: per-return Meet happens before callee locals are dropped
    - unit: `intended-call-exit-backward`: a live call result makes each return operand live
    - integration: `spec-inter-direct-call`: a direct call enters the callee on the Spec runner
  - evidence:
    - `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/..."`
- [x] M3: k-limiting call strings on the four analyses
  Run Liveness, Reaching Definitions, Interval, and Points-to under call strings. Reuse `CallString`. Keep `--k` 1..4. Touches `span/pkg/analysis`, `span/pkg/clients`, and `span/test/analyze`.
  - reads: RD2, DD4, DD6
  - tests:
    - unit: `kcs-extend-merge`: extend drops the oldest site past k, and contexts past k merge
    - unit: `kcs-four-analyses`: each analysis gives the expected facts under call strings on a small program
    - integration: `kcs-programs`: expected facts through the inter driver
  - evidence:
    - `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."`
- [x] M4: Value contexts on the four analyses
  Key a forward context by the callee entry fact and a backward context by the exit seed. Reuse equal contexts across call sites in a caller until the fixed point. Detect an SCC from the call stack and use the recursion summary. Touches `span/pkg/analysis`, `span/pkg/clients`, and `span/test/analyze`.
  - reads: RD3, DD5, DD6
  - tests:
    - unit: `valuectx-key`: equal entry facts share a context; a different fact starts a new one
    - unit: `valuectx-reuse`: two call sites with the same key reuse one callee context
    - unit: `valuectx-scc`: a callee already on the stack uses the recursion summary
    - unit: `valuectx-four-analyses`: each analysis gives the expected facts under value-context
    - integration: `valuectx-programs`: expected facts through the inter driver
  - evidence:
    - `scripts/run_in_docker.sh bash -lc "cd span && go test ./pkg/analysis/... ./pkg/clients/..."`
- [ ] M5: Driver, docs, gates, and the dev-suite check
  Add `--context=callstring|value`, default `callstring`. Update the human doc and the quirks catalog. Meet the coverage gates. Run both methods on the three dev benchmarks. Touches `span/pkg/cmdline`, `scripts/`, `Makefile`, `docs/`, and `README.md` (index row only).
  - reads: RD4, RD5, DD6
  - tests:
    - unit: `analyze-context-flag`: the flag parses, the default is callstring, and a bad value errors
    - integration: `coverage-target-met`: suite green at new files 90% and other existing files 80%
    - e2e: `contexts-dev-suite`: both methods and all four analyses on the three dev benchmarks, k=2 for call strings, fixed point, two equal dumps
  - evidence:
    - `scripts/run_in_docker.sh make test go-cov GO_COV_GATE=1`
    - `scripts/run_in_docker.sh make contexts-dev-suite`
    - `scripts/check_repo_hygiene.sh`

# Next Steps

1. Paused during M5 scale repair. Stopped while one reaching-definitions measurement was still running and the repair report was not written. Remaining: finish the repair, re-collate M5, then checkpoint.
   In progress: milestone M5
   kind: full
   stage: design
   conventions: ok
   next: resume-work
2. Continue mode is `auto`. Later milestones start after each passed checkpoint.
3. Prompt `mark-completed` only after M5 and the e2e check.
