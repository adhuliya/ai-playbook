# Requirement Definition

## Problem: A reviewed, verifiable, scriptable SPIR

SPIR is the spine of SPAN v1 (layer C of `.dev-notes/definition.md`): `slang` writes it, `span` loads it, and the engine, contexts, and approaches read it. Today the IR can be loaded and serialized, but it cannot be checked as a whole, read back from text, edited safely, or shown as a diagram on demand. The wire proto and the packed in-memory forms were never reviewed against what the later layers need. The only dumps are human-oriented Markdown and DOT files that cannot be parsed back. `span/pkg/transform` is empty. Every later layer builds on this one, so it must be reviewed, hardened, and tested thoroughly before the engine is finished on top of it.

## RD1: The SPIR proto is reviewed and versioned
- kind: software-interface
- The review of `span/pkg/spir/spir.proto` is written down (`artifacts/ir-review.md`) with every finding and its decision.
- Accepted changes are additive or clarifying: new optional fields, comments, deprecations, and a proto version that the writer sets and the loader checks. The wire numbers of existing fields do not change.
- A `.spir.pb` written before the change still loads. A file with a newer major version is rejected with a clear message.
- A breaking change is made only with a recorded decision; `slang`, the goldens, and the Python tool then change in the same milestone.

## RD2: The memory representation is documented and hardened
- kind: internal-behavior
- The packed layout of `EntityId`, `Expr`, `Insn`, and call-site ids is documented in one place with its limits.
- Running out of any packed field (entity sequence ids, 29-bit operands, call-site ids) gives an explicit error, never a silent wrap.
- Layout-invariant tests pin the pack and unpack of every field at its bounds.
- A baseline of load time and heap use on the dev benchmarks is recorded before and after. A layout change is made only for a measured defect or a verifier need.

## RD3: A whole-IR verifier and `span verify`
- kind: end-user-interface
- `spir.Verify` checks a TU against named rules, each with a stable id, a severity, and a location (function, instruction index). Families: entity ids and name maps; types; instruction and expression shape; labels and jumps; CFG (entry, exit, edge symmetry, reachability); call sites (callee, argument count against the prototype, call-site table); functions and global init.
- `span verify FILE...` prints one diagnostic per line and exits non-zero when any error is found. `--werror` makes warnings errors.
- The verifier runs after `span as`, after every pass of `span opt`, and replaces the check behind `--check`.
- Every shipped corpus program and every dev benchmark output verifies clean, or the finding is recorded and the rule is a warning.

## RD4: A lossless, regex-parseable textual form and `span dis`
- kind: end-user-interface
- `docs/spir-text.md` specifies the text form: a version header, line-oriented records, one regular expression per line kind, and stable ordering.
- The form is lossless: types, entities, qualifiers, literals, labels, call sites, instructions, source locations, and source files all appear. Entities are named, not numbered.
- Each function carries compact CFG lines as comments, so structure is visible at a glance.
- `span dis FILE [-o OUT]` writes the text of a `.spir.pb`. The output is deterministic (two runs, byte equal) and every line matches the published regular expressions.

## RD5: `span as` and the round trip
- kind: end-user-interface
- `span as FILE.spirt -o OUT.spir.pb` assembles the text form to a TU and writes it. Errors name file, line, and column. The result is verified before it is written.
- `spir.Equivalent` compares two TUs up to entity renumbering and reports the first difference.
- For every corpus program and every dev benchmark output, load, then `dis`, then `as` gives an equivalent TU, and `dis` of that TU is byte-equal to the first `dis`.
- A fuzz target feeds arbitrary text to the assembler; it never panics.

## RD6: A safe mutation API
- kind: software-interface
- Go code can edit a function through one editor: insert, replace, and delete an instruction; split and merge blocks; create entities, temporaries, and labels; rebuild the CFG. The editor keeps call-site tables, labels, and the CFG consistent.
- An invalid edit returns an error and leaves the TU unchanged. A committed edit verifies clean.

## RD7: A pass pipeline and `span opt`
- kind: end-user-interface
- `span/pkg/transform` holds a `Pass` interface, a registry, and a pipeline that can verify after each pass.
- Reference passes: `nop-removal`, `unreachable-removal`, `label-cleanup`. Each is idempotent and keeps the TU verifying clean.
- `span opt -passes=a,b FILE -o OUT` runs a pipeline over a `.spir.pb` or a `.spirt` file. A broken pass is caught by name when `--verify-each` is on.

## RD8: `span viz` draws the CFG and the call graph
- kind: end-user-interface
- `span viz --cfg [--func F] FILE` writes a DOT digraph of each function's CFG: stable node names, true and false edges labeled, entry and exit marked, instruction text in each node.
- `span viz --callgraph FILE` writes a DOT call graph. Each edge carries its call-site id and source line; indirect calls go to one `<indirect>` node; external callees are drawn dashed.
- DOT output is deterministic and golden-tested. `--render svg` runs Graphviz when `dot` exists and only warns when it is missing.
- Both work on a TU that was just edited or optimized, not only on a freshly loaded one.

## RD9: The old dumps are retired
- kind: internal-behavior
- After `span dis` and `span viz` cover their content, the Markdown and DOT dump flags (`--dump-*`, `--verify-report*`, `--cfg-all`, `--render` on `load` and `link`, `--dump-txt`) and the code behind them are removed. The user confirms the list before anything is deleted.
- Existing tests, docs, and prompts that use them move to `span dis`, `span viz`, or `span verify`.

## RD10: Strong tests, coverage, and the container
- kind: internal-behavior
- Unit tests per part, integration tests per boundary (slang to load, dis to as, verify, opt, viz), and one e2e that runs `slang`, `dis`, `as`, `verify`, `opt`, and `analyze` in a row.
- `make go-cov` (in the container) reports coverage per package with generated `spir.pb.go` and the untouched `linker.go` filtered out. Gate: at least 90% statement coverage for new files and packages, and at least 80% for the existing `span/pkg/spir` code that remains.
- Build, test, and coverage run in the `span-dev` container; each has one `make` command. `make test` and `make dev-suite` stay green.

## RD11: The linker stays as it is
- kind: internal-behavior
- `span link` and `span/pkg/spir/linker.go` are not changed (the user fixes the linker later). The verifier and `span dis` may be used to diagnose it, and their tests may include linked output.
