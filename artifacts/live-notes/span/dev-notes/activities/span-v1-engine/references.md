# References

- REF1: SPAN v1 task list
  - source: `docs/TODO.md`
  - kept: context-only
  - learned: Item 4 asks for the intra engine on Points-to, Liveness, Interval, and Reaching Definitions; the engine and SPIR are the spine of the project.
- REF2: SPIR quirks and defects catalog
  - source: `docs/spir-quirks.md`, `span/pkg/spir/dev-guide.md`
  - kept: context-only
  - learned: OD25 is the engine assertion on a two-successor block; graph-only bodies are skipped (OD23); IR-layer facts the engine depends on.
- REF3: Existing analysis code
  - source: `span/pkg/analysis`, `span/pkg/analysis/lattice`, `span/pkg/clients`
  - kept: context-only
  - learned: `IntraPAN`, `RunIntraTU`, lattices, and the clients `botbot`, `livevars`, `pointsto` exist; `reachingdefs` and `interval` return "not implemented".
- `derived-from: span-v1`
