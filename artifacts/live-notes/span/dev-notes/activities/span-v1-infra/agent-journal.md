# Journal

## Created: Clean SPAN repo, single environment, test infrastructure, and dev suite (→ Planning)
- goal: repo cleanup, one container environment, test tiers, driver structure, dev suite
- from: derived-from `span-v1` (sibling A)
- next: file review, then `approve-plan`

## Approved: infra plan (Planning → Approved)
- 9 milestones (M1-M9); RD1-RD12, DD1-DD11; e2e `container-make-test` (M8, rerun at M9)
- next: `conventions-ok`, then `start-building`

## Building: start M1 (Approved → Active)
- gates passed: `kind` full, `conventions` ok; M1-M9 unchecked
- next: M1 repo audit via the milestone pipeline

## Milestone: M1 repo audited, cleaned, inventoried
- deleted confirmed groups (binary, misc scratch, build output, swap file, main_copy.cpp); fixed `.gitignore`; legacy audit confirmed (DC15); commit `527f28a`
- evidence: `scripts/check_repo_hygiene.sh` ok (also fails on a wrong inventory count); `docs/test-inventory.md`

## Milestone: M2 container targets work
- `docker-build`/`docker-run` use `.devcontainer/`; `scripts/run_in_docker.sh` builds when missing, handles pipes and no TTY; image `span-dev` rebuilt (Go 1.25.5, clang 19.1.1)
- evidence: `make docker-build`; hygiene check now covers the docker targets

## Milestone: M3 shared test programs and common lit config
- `test/programs/` holds 143 pure C programs; `slang/test` has 143 thin `.test` wrappers, `span/test/load` 140; `test/lit.common.py` and `test/tools/gen_spir.sh` added; `manifest.txt` gone
- legacy `slang/test/src` removed: 13 dropped, 22 ported to 17 programs (worker `m3-port-legacy`, mutation-checked); `.results.py` files moved to the misc archive; stale `dump_and_load_spir.test` (fixed path, undefined substitution) replaced by the 17 load wrappers and, in M4, `ir/dump/dump_txt.test`
- design change: wrappers use `%t`, not `%T` (shared dir raced under parallel lit; it caused the 2 baseline failures)
- evidence: `make test-slang test-span` 143/143 and 148/148, 5 runs stable; `scripts/check_repo_hygiene.sh` ok, negative-tested for a missing and an orphan corpus program; no collator launched (one worker, evidence run inline)

## Milestone: M4 test layout, tier commands, and documented commands
- `span/test` has suites `ir/{load,link}`, `analyze`, `transform` (empty home with a README; no transformation exists); removed the legacy `llvm-lit-tests/` shell and `test.c` (user confirmed)
- `make test-unit` (`go test ./...`), `test-slang`, `test-span`; `make test` runs the three, `test-e2e` joins in M7. `test-span` no longer runs `vet`, `tidy`, `fmt` (they rewrite files; the baseline run reformatted 3 source files, reverted); `Makefile.test` recipes now `cd span`; dropped the `!slow` tag misuse and the `test-all`/`test-fast`/`vtest` duplicates
- fixed 4 stale lattice tests (`factid_test.go`: 2 reserved bits, 35-bit unique layout, overflow panic) after user confirmation; they were hidden because `test-span` ran only `TestIDGenerator*`
- `docs/dev-usage.md` lists every goto command; hygiene check gained tier-home, no-C-in-`slang/test`, and usage-doc-target checks (negative-tested)
- evidence: `make test` in container: Go 4 packages ok, slang 143/143, span 147/147

## Milestone: M5 driver structure and coverage
- `span/cmd/span/main.go` is now a thin `main`; `span/pkg/cmdline` holds the table `Subcommands` (`analyze`, `load`, `link`, `slang`), one config struct per subcommand (`AnalyzeConfig`, `LoadConfig`, `LinkConfig`, `DumpConfig`, `SlangConfig`), and an injectable `Env` (streams, `Getenv`, `Run`) for tests; removed `cmdline.go` and `util.go` from `cmd/span`
- `span slang <args>` runs `slang` (found by `--slang`, `$SLANG_BIN`, `<exe>/../../slang/built/slang`, then `slang/built/slang`); `span analyze <file.c>` runs it first (`-p`, `--out-dir` flags) and removes the temp output unless `--out-dir` is set
- baseline coverage: the old driver had no tests (0%); now `cmd/span` 100.0%, `pkg/cmdline` 86.1%
- the first `--check` unit tests failed: `ValidateLoadedTU` rejects the hand-built smoke TU (entity id not in `EntityInfo`/`DataTypes`). Not a driver bug; removed `--check` from those unit tests. The lit tests `ir/load` and `ir/link` run `--check` on real slang output
- added `span/test/ir/dump/dump_txt.test` (`--dump-txt`, `CHECK-DAG` because map order varies; 10/10 stable)
- evidence: `go test -cover ./cmd/span/... ./pkg/cmdline/...` ok; `scripts/run_in_docker.sh make test` Go all ok, slang 143/143, span 148/148; hygiene ok

## Milestone: M6 (part 1) benchmark layout on 401.bzip2
- `not-for-git/spec-2006-c-lang/401.bzip2` now has `src/` (12 files: 9 `.c`, 3 `.h`), `compile_commands.json` (9 entries from `files.txt`, flag `-Isrc`, directory `/span/not-for-git/spec-2006-c-lang/401.bzip2`, the container mount), and an empty `out/`
- moved to `not-for-git/misc/legacy-spec-2006/401.bzip2/`: the 15 old top-level entries (scripts, logs, `spanir_files/`, `reports_*`, `files.txt`, `includes.txt`, `tmp.out`) and `src-extra/` (11 files: `*.c.c`, `bzip2.c.spanreport`, SPEC `Makefile`); the old `not-for-git/` folder inside the benchmark is gone
- conversion script: `artifacts/convert_bench.py` (plan by default, `--apply` to move; it accepts only `401.bzip2` until the user confirms)
- `scripts/check_repo_hygiene.sh --bench [name...]` added; negative-tested (stray `*.c.c`, stray `.sh`, entry for a missing file)
- evidence: `scripts/run_in_docker.sh scripts/check_repo_hygiene.sh --bench 401.bzip2` ok, 9/9 `clang -fsyntax-only`; normal hygiene ok
- user asked to convert the other ten one by one with the same pattern

## Milestone: M6 (part 2) other ten benchmarks
- all 11 benchmarks now have `src/`, `compile_commands.json`, `out/`; old content is in `not-for-git/misc/legacy-spec-2006/<bench>/` (`src-extra/` for generated files of the old src, `not-for-git-extra/` for `470.lbm`'s `files.txt` and `src_copy`)
- script `artifacts/convert_bench.py` is now table-driven (TU mode, flags, exclusions); `artifacts/probe_bench.sh` found the flags by compiling every file
- differences handled:
  - TU list from `files.txt`: 429, 433, 456, 462 (401 earlier). For 400, 403, 445, 458, 464, 470 the list is every `.c` in `src/`. The old `build/` object lists were partial (`400` 2 files, `445` 59 of 67), so they do not confirm the lists; `464`'s build log lists all 42 files and its flags
  - `400.perlbench`: `hparser.c` and `parser-util.c` are included by `Parser.c`, and 6 `win32/*.c` files are Windows-only; none is a TU (51 TUs). Flags add `-DPERL_CORE -DSPEC_CPU_LINUX_X64`. `src/` keeps `.inc` files
  - `403.gcc`: 155 TUs, `.def` headers kept; no old scripts
  - `433.milc`: needs `-DFN -DFAST -DCONGRAD_TMP_VECTORS -DDSLASH_TMP_LINKS`; 4 `*.callgraph.dot` files were generated, moved out
  - `445.gobmk`: needs `-DHAVE_CONFIG_H` and an `-I` per source folder; 139 `.dot` and one `.processed` file were generated, moved out; hidden `.spanir` file went to the archive
  - `456.hmmer`: `-Wno-implicit-function-declaration` (undeclared `specqsort`)
  - `462.libquantum`: `-DSPEC_CPU -DSPEC_CPU_LINUX` (`config.h` defines `COMPLEX_FLOAT` only then)
  - `470.lbm`: `files.txt` named `main_new.c`, the user's experiment in `src_copy`; that experiment is archived and the TUs are `lbm.c` and `main.c`
  - `401.bzip2` keeps `-Isrc` only: `bzip2.c` fails under `-DSPEC_CPU` with clang 19
- hygiene `--bench` also rejects `.dot` and `*.spanir*` files in `src/`; `docs/test-inventory.md` section 5 rewritten
- evidence: `scripts/run_in_docker.sh scripts/check_repo_hygiene.sh --bench` ok for all 11 (`400` 51, `401` 9, `403` 155, `429` 11, `433` 68, `445` 67, `456` 57, `458` 19, `462` 16, `464` 42, `470` 2 TUs); normal hygiene ok

## Milestone: M7 e2e tier and benchmark manifest
- `test/e2e` (lit, `lit.cfg.py`, `run-tests.py`, 7 `.test` cases) and `make test-e2e`; `make test` now runs four tiers. `%span` runs `span`; `span analyze file.c` finds slang through `SLANG_BIN`, which the config sets. New substitution `%spir_by_span` runs `test/tools/gen_spir.sh` with `SPAN_SLANG_CMD="span slang"`, so the multi-file cases call only `span` (a `%span_...` or `%gen_spir_...` name would be eaten by the shorter `%span`/`%gen_spir` substitution)
- cases: `botbot_intra`, `livevars_intra`, `pointsto_intra`, `interprocedural`, `multi_file_link`, `unimplemented_analysis`, and `multi_file_cross_call` (XFAIL)
- design deviation: the plan said "one case per analysis (four)", but only three analyses exist (`reachingdefs` and `interval` return "not implemented yet"). The fourth case checks that message and a non-zero exit
- **defect found, not fixed (out of scope: no analysis or linker code in this activity)**: `span link` of `foo.c`, `bar.c`, `main_calls.c` (and of `bar.c` + `main_calls.c`) yields a unit with only the global-init function and one other; `main` is gone, so `analyze --mode=inter --entry=main` fails with `entry "main" not found or has no body`. Linking `foo.c` + `bar.c` (no cross-file declarations) works. `span link --check` and `load --check` still pass, so the `ir/link` lit tests do not see it. `multi_file_cross_call.test` is `XFAIL` with that description; fix the linker, then remove the XFAIL
- `bench/manifest.tsv`: 3 `dev` rows (`401.bzip2`, `456.hmmer`, `458.sjeng`), build hint `compile_commands.json`, no `full` rows
- hygiene script: check 7 (manifest header, dev rows, class names, paths and build hints when `not-for-git/spec-2006-c-lang` exists); `test/e2e` home and no C in it; e2e count in the inventory. Negative-tested (wrong dev name, missing path)
- docs: `docs/dev-usage.md` (`make test-e2e`), `docs/test-inventory.md` (e2e row and section 3b), `test/README.md`
- evidence: `scripts/run_in_docker.sh make test`: Go ok, slang 143/143, span 148/148, e2e 6 pass + 1 XFAIL (3 runs stable); mutation (`Live{` to `Dead{`) failed the e2e case; hygiene ok

## Milestone: M8 dev suite and e2e in the container
- `make dev-suite` calls `scripts/dev-suite.sh`: `make slang span test-unit`, then for each `dev` row of `bench/manifest.tsv`: `span slang` on every TU of its `compile_commands.json` into `<bench>/out/`, `span load --check` on each result, `span link --check` on all. Prints PASS/FAIL per benchmark; exit 1 on any failure. Logs append to `out/slang.log` and `out/load.log` with a `### file` header per entry (a first version overwrote the log, hiding the failing file)
- first full run: `401.bzip2` 9/9 TUs, `456.hmmer` 57/57, `458.sjeng` 19/19: slang, `load --check`, and `link --check` all pass. About 36 s with a built tree
- negative test: a syntax error in `458.sjeng/src/book.c` gives `FAIL 458.sjeng: slang 1/19 failed`, exit 1, and the error in `out/slang.log`; file restored
- the suite runs only `slang` and `span load/link`, not analyses on benchmarks; the multi-TU link defect (M7) does not show here because `--check` does not see it
- evidence: `scripts/run_in_docker.sh make test`: Go ok, slang 143/143, span 148/148, e2e 6 + 1 XFAIL; `scripts/run_in_docker.sh make dev-suite` PASS x3; hygiene ok
- not done: a Go module cache volume for `run_in_docker.sh` (each run re-downloads modules; about 5 s); left as is

## Milestone: M9 dev-guides and README documentation index
- user confirmed M1-M8 ("continue"); the user also decided the linker defect is fixed later
- six agent dev-guides, force-added (`git add -f`): `dev-guide.md` (replaces the hub-seed stub), `span/`, `slang/`, `scripts/`, `docs/`, `tools/`. `.agents/dev-guide.md` and the `.dev-notes/` guides are untouched (no stale facts found)
- README: `## Documentation index` inserted before the design-guidelines section, 4 groups (usage and testing; design and plans; working prompts). Staged by building the index-only blob from `HEAD:README.md` (`git update-index --cacheinfo`), because `git add -p` would have merged the user's adjacent guideline edit into the same hunk; the user's README edits stay unstaged
- decision: the 8 `prompts/*.md` files and `docs/*.drawio` are listed in the index, so the check (every tracked `.md` and `docs/` file) holds without exceptions; `AGENTS.md` (the user's, untracked) is excluded
- hygiene script checks 8 and 9: dev-guide paths and `make` targets exist (tokens with a path separator; build outputs and `not-for-git` allowed to be absent); README index links resolve, none points to an agent doc, and every human doc is listed. Negative-tested (missing path, missing target, dead link, missing entry)
- `docs/dev-usage.md` hygiene row updated
- evidence: `scripts/check_repo_hygiene.sh` ok (host and container); `scripts/run_in_docker.sh make test` Go ok, slang 143/143, span 148/148, e2e 6 + 1 XFAIL
- commits: `222b54a` M5, `f75d621` and `b73c663` M6, `82ce80b` M7, `bea32f7` M8, `a7c4d0c` M9

## Complete: SPAN repo base, container, test tiers, dev suite (Active → Complete)

Shipped (commits `222b54a`, `f75d621`, `b73c663`, `82ce80b`, `bea32f7`, `a7c4d0c`, `a82f6ea`, `ff3a29b`, plus the earlier M1-M4 commits): a clean repo with one container (`span-dev`, `scripts/run_in_docker.sh`); four test tiers with one `make` command each (`test-unit`, `test-slang`, `test-span`, `test-e2e`; `make test` runs all); a shared corpus `test/programs` (143 programs) with thin wrappers; the driver in `span/pkg/cmdline` with `span slang` and `span analyze file.c` (coverage 100% and 86%); all 11 SPEC benchmarks in the `src/`, `compile_commands.json`, `out/` layout with the old files in `not-for-git/misc/legacy-spec-2006/`; `bench/manifest.tsv` and `make dev-suite` (three benchmarks pass slang, `load --check`, `link --check`); six agent dev-guides and the README documentation index, enforced by `scripts/check_repo_hygiene.sh`.

Decisions: `%t`, not `%T`, in lit; per-benchmark flags found by compiling (SPEC flags where they work; `401.bzip2` keeps `-Isrc`); the unimplemented analyses get an e2e case for their error message; the README index lists prompts and diagrams so the check has no exceptions.

Accepted gaps: `span link` drops function bodies in some multi-TU links (`test/e2e/multi_file_cross_call.test` XFAIL; user: fix later); `reachingdefs`, `interval`, and transformations do not exist; `span analyze file.c` is covered by e2e but not by a Go unit test with the real `slang`. Evidence: `scripts/run_in_docker.sh make test` (Go ok, slang 143/143, span 148/148, e2e 6 + 1 XFAIL), `make dev-suite` PASS x3, `scripts/check_repo_hygiene.sh` ok.

