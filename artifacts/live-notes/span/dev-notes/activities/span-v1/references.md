# References

- REF1: SPAN v1 task list and approach
  - source: `docs/TODO.md`
  - kept: context-only
  - learned: Lists 11 tasks, the layered Broad Approach, and the specifics: cross-TU slang, regex-parseable IR dump, `span as`/`dis`. It is the source for RD1-RD9.
- REF2: Project overview
  - source: `README.md`
  - kept: context-only
  - learned: States the pipeline, layout, `make` targets, and the Go and SOLID design guidelines used in `definition.md` and CONV3.
- REF3: Existing analysis code
  - source: `span/pkg/analysis`, `span/pkg/clients`
  - kept: context-only
  - learned: Has lattices, intra and IPA runners, call strings, and three clients. `span.go`, `lerners.go`, and `cascading.go` are small stubs.
