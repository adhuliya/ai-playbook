# Activities

High-level catalog. Details live in each activity folder.

## span-v1: Finish SPAN v1

Coordinates seven sibling activities that finish the first version of SPAN: repo and test infrastructure, cross-TU frontend, reviewed IR with a textual dump, core analyses, context methods, three interprocedural approaches, and the benchmark comparison.

## span-v1-infra: Clean repo, single environment, test infra, and dev suite

Builds the base the other SPAN v1 layers need: a cleaned and inventoried repo, one dev-container environment, clear test tiers with documented `make` commands, a tested `span` driver structure, and a dev suite of medium SPEC programs plus unit tests.

## span-v1-slang-xtu: Cross-TU slang for whole projects

Teaches the `slang` front end to read a whole C project through Clang cross-TU support and write one SPIR translation unit, so the slow multi-file linker is off the large-program path. Developed, tested, and run on the lit tests and the dev benchmarks inside the dev container.

## span-v1-ir: Reviewed SPIR: verify, text, assemble, edit, and draw

Reviews and hardens the SPIR proto and memory layout, then adds the tools that manage the IR: a whole-IR verifier, a lossless regex-parseable text form with `span dis` and `span as`, an editing API with a pass pipeline and `span opt`, and CFG and call-graph drawings with `span viz`. The old Markdown dumps are retired.

## span-v1-engine: Complete the analysis engine and four analyses

Gives SPAN one general, fast analysis interface that single analyses and the compound approaches can share, an intra engine with compact data-flow values, and a clean call-site scheme for the coming interprocedural engine. Delivers four analyses on it, one finished at a time (Liveness, Reaching Definitions, Interval, Points-to with heap objects and function pointers), the analysis names in the driver, dev-suite runs on real programs, and docs.

## span-v1-contexts: Finish call strings and value contexts

Adds k-limiting call strings and the value-context method on the intra engine, and runs both methods on Liveness, Reaching Definitions, Interval, and Points-to. Planning is still open.
