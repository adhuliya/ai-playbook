# Requirement Definition

## Problem: A general, fast intra engine and four analyses on SPIR, ready for interprocedural use

SPAN's analysis engine is the layer on top of SPIR (layer D of `.dev-notes/definition.md`). The context methods, the three approaches (SPAN, Lerner, cascading), and the benchmark comparison all run on it, and the compound approaches are defined from the specs of single analyses. Today `span/pkg/analysis` has an intra runner whose analysis interface owns its own worklist and uses boxed lattices, the runner stops on a block with two successors (OD25), a call is treated as identity (unsound), and `reachingdefs` and `interval` do not exist. The engine must become one general interface, fast data-flow values, and a clean call-site scheme before the interprocedural work starts on it.

## RD1: The existing engine and clients are audited
- kind: internal-behavior
- `span/pkg/analysis`, `span/pkg/analysis/lattice`, and `span/pkg/clients` are reviewed first. The findings and each decision are written to `artifacts/engine-review.md`.
- Baselines are recorded before changes: coverage of these packages, and the facts, run time, and allocations of the existing analyses on the dev suite.
- Existing work counts toward the scope (CONV6); only gaps are filled.

## RD2: One general analysis interface
- kind: software-interface
- An analysis is a stateless spec: direction, boundary fact, top, meet, equality, and a transfer function over one instruction. The engine owns the graph, the worklist, and the fact maps.
- Optional capabilities add what only some analyses need: per-edge transfer at a branch, widening, whole-block transfer, frame operations for calls, and the statement view and statement graph that SPAN, Lerner, and cascading use.
- The interface fits forward and backward analyses, finite and infinite domains, and entity-keyed and other facts. A compound analysis (a product of component specs) is itself a spec; a test-only compound proves it.
- The interface may replace the current `Analysis` interface. The reasoning is in `artifacts/engine-interface-scheme.md`.

## RD3: The intra engine and botbot
- kind: software-interface
- The runner reaches a fixed point on every function body of any loaded TU, in both directions. It is deterministic, never panics on a valid TU (an error names the function), and skips a graph-only body.
- A block with two successors carries one fact per edge, built by the runner (removes OD25). Loop heads get widening when the spec has it.
- `botbot` (forward and backward) is repaired and kept as the engine's smoke analysis: it propagates Bot, so a run must reach a fixed point on every corpus program.
- Per-instruction facts are computed on demand; a run stores block-boundary facts only.

## RD4: Fast, compact data-flow values
- kind: internal-behavior
- Each analysis stores its values in the smallest form that fits: an interval is two 64-bit numbers plus flags; a points-to set holds up to three pointees inline and spills when larger; liveness is a bit per entity; a definition set uses the small-set form.
- Entity-keyed facts are sparse with a default: an entity that is absent has the default value (Top or Bot, per analysis), so a fact costs in proportion to the entities that differ. Copies share storage until written.
- Speed and memory are measured: Go benchmarks per value type, and the dev-suite run time and allocations per analysis against the M1 baselines. A slower or larger result than the baseline needs a recorded reason.

## RD5: The call-site protocol and sound stubs
- kind: software-interface
- The engine provides the call-site scheme the interprocedural engine will use: split a fact into the part the callee can see (globals, heap objects, escaped locals) and the caller's private frame; bind actual arguments to formal parameters through the analysis's own transfer function; at each return, transfer an in-memory assignment of the return operand onto the call result, Meet those results (more approximate), then overlay the callee's shared result on the caller's frame and drop the callee's locals. The intended scheme does not use a return cell. It works for forward and for backward analyses, for recursion, and leaves the choice of context (call string or value) to the next sibling.
- Without an interprocedural engine, a call uses the sound stub: the callee may change globals, escaped locals and parameters, and heap objects; the call result is unknown (DC02).
- A small toolkit gives every analysis the same answers: the shared-or-private partition, the escaped locations of a function, the functions that match a function type, and the havoc set of a call. It reads only the loaded TU.
- The protocol is tested here by a test-only context-insensitive driver on recursive and non-recursive programs.

## RD6: Liveness
- kind: internal-behavior
- Backward live variables on locals and globals; a use of a field or an array element uses the base variable; an escaped variable is live across a call. The call stub follows RD5.
- It is the first analysis built and finished (DC04): unit tests, lit tests, a full run on the dev suite, and its coverage gate, before the next analysis starts.

## RD7: Reaching definitions
- kind: internal-behavior
- A forward may-analysis. A definition is an instruction that assigns a variable; a call result and a parameter at entry count. A strong update of a simple variable kills its other definitions. A store through a pointer, a field, or an array element is a weak definition (DC09).
- Finished as a full vertical slice, like RD6.

## RD8: Interval
- kind: internal-behavior
- A forward analysis on integer variables, on the compact range value of RD4. Floating-point values are unknown.
- Widening at loop heads makes loops terminate (DC08). A branch condition such as `x < 10` refines the fact on each edge. Arithmetic wraps by the variable's type, or goes to unknown when the result may overflow.
- Finished as a full vertical slice.

## RD9: Points-to
- kind: internal-behavior
- Flow-sensitive, field-aware may points-to on the stack, globals, and fields, with the compact set value of RD4.
- Heap objects: one per allocation site of `malloc`, `calloc`, and `realloc`. An array is one summary location.
- A function pointer is a regular pointer. Its pointee set is the set of functions whose type matches the pointer's function type, until an assignment narrows it (DC01).
- A store through a pointer is a weak update; an assignment to a plain variable is a strong update.
- Finished as a full vertical slice.

## RD10: Driver and docs
- kind: end-user-interface
- `span analyze --analysis=<name>` accepts `botbot`, `livevars`, `pointsto`, `reachingdefs`, and `interval`. An unknown name gives an error that lists the valid names. The fact dump is stable and readable.
- A human doc `docs/analysis-engine.md` (with an entry in the `README.md` documentation index) explains the interface, the call-site scheme, and each analysis. An agent doc `span/pkg/analysis/dev-guide.md` and a catalog of quirks and open defects are kept current.

## RD11: Strong tests and coverage
- kind: internal-behavior
- The sibling ends with unit tests per part, integration tests per boundary, and its e2e, all green, and reports its coverage at completion.
- Coverage is measured by `make go-cov` for the engine packages, without generated code and without the files that belong to the next siblings (DC10). New files reach 90% and the other existing files reach 80%. Each analysis meets its gate in its own milestone.

## RD12: The analyses run on real programs
- kind: internal-behavior
- `make dev-suite` gets an analyze stage. Each analysis, when finished, runs intra on the xtu output of `401.bzip2`, `456.hmmer`, and `458.sjeng`: every function reaches a fixed point, nothing panics, and two runs give equal facts.
- Run time and allocations per analysis and benchmark are recorded in `artifacts/engine-baseline.md`.
