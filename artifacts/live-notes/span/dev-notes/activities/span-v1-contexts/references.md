# References

- REF1: SPAN v1 task list
  - source: `docs/TODO.md`
  - kept: context-only
  - learned: Items 5 and 6 ask for k-limiting call strings and the value-context method, each tested on the four analyses.
- REF2: Existing call-string IPA
  - source: `span/pkg/analysis/callstrings.go`, `span/pkg/analysis/run_ipa.go`, `span/pkg/cmdline/analyze.go`
  - kept: context-only
  - learned: `--mode=inter` uses call strings with `--k` in 1..4 and default 2. The runner uses the legacy `Analysis` interface. Spec-only clients are not wired for inter mode.
- REF3: Engine call-site handoff
  - source: `.dev-notes/activities/span-v1-engine/artifacts/engine-interface-scheme.md`
  - kept: context-only
  - learned: The callee entry fact after the prologue is the key for a value-context method. The call-site id is the key for a call string. The intended call exit Meets per-return assignments and then drops callee locals.
- `derived-from: span-v1`
