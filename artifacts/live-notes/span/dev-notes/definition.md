# SPAN (Synergistic Program Analyzer)

SPAN is a research platform for program analysis, with its foundation in Abstract Interpretation and Data Flow Analysis. It is written in Go and uses Clang/LLVM through `slang`. Pipeline: `C sources --(slang)--> SPIR protobuf --(span)--> analysis results`. SPIR (SPAN IR) is a simple three-address code IR built for analysis experiments. `span/pkg/spir/spir.proto` is the shared contract between `slang` (C++) and `span` (Go).

The main users are the author and other researchers. They implement interprocedural analysis approaches and compare them on SPEC-style C benchmarks. Version 1 delivers the SPIR pipeline, a core intra and inter analysis engine, four analyses (Points-to, Liveness, Interval, Reaching Definitions), and three approaches to compare: SPAN, Lerner, and cascading. One `span` command drives all pipelines.

Design guidelines: each component is a reusable library with a simple interface. The code follows standard Go practice and SOLID principles, and hides details behind interfaces except where efficiency needs otherwise.

Out of scope for v1: languages other than C, and bug-detection checkers or reports. IDE integration and end-user polish are not goals. SPEC and other benchmark data stay in `not-for-git/` and never enter the repo.
