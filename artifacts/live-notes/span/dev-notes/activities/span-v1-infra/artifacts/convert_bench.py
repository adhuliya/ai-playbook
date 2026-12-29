#!/usr/bin/env python3
"""One-time conversion of a SPEC 2006 benchmark folder to the v1 layout (DD10).

Usage: convert_bench.py <bench-name> [--apply]
  Without --apply it only prints the plan.

Layout after the run (under not-for-git/spec-2006-c-lang/<bench>/):
  src/                    sources and headers only (subfolders kept)
  compile_commands.json   one entry per translation unit, all inside src/
  out/                    generated files (empty)
Everything else moves to not-for-git/misc/legacy-spec-2006/<bench>/:
  top-level entries as they were; generated/non-source files of the old src
  in src-extra/; other folders of the old not-for-git/ in not-for-git-extra/.

Paths in compile_commands.json use the container mount (/span), because the
container is the supported environment (DD1).

Translation units (TU):
  "files": the old files.txt (each entry plus .c); checked against the tree.
  "all":   every .c under src/, minus files that another .c includes by name
           (`#include "x.c"`) and the per-benchmark `exclude` prefixes.
"""
import json, os, re, shutil, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), *[".."] * 4))
BENCH_ROOT = os.path.join(ROOT, "not-for-git", "spec-2006-c-lang")
LEGACY_ROOT = os.path.join(ROOT, "not-for-git", "misc", "legacy-spec-2006")
CONTAINER_ROOT = "/span"

# SPEC's own flags (from the 464.h264ref build log), used where they compile.
SPEC = ["-DSPEC_CPU", "-DNDEBUG", "-DSPEC_CPU_LP64"]

# name -> (tu mode, flags, excluded src-relative prefixes)
BENCH = {
    # bzip2.c breaks under -DSPEC_CPU with clang 19 (int/pointer conversion), so no SPEC flags.
    "401.bzip2": ("files", ["-Isrc"], []),
    "400.perlbench": ("all", ["-Isrc", *SPEC, "-DPERL_CORE", "-DSPEC_CPU_LINUX_X64"],
                      ["win32/"]),  # Windows-only sources; hparser.c, parser-util.c are #included by Parser.c
    "403.gcc": ("all", ["-Isrc", *SPEC], []),
    "429.mcf": ("files", ["-Isrc", *SPEC], []),
    "433.milc": ("files", ["-Isrc", *SPEC, "-DFN", "-DFAST", "-DCONGRAD_TMP_VECTORS", "-DDSLASH_TMP_LINKS"], []),
    "445.gobmk": ("all", ["-Isrc", "-Isrc/include", "-Isrc/interface", "-Isrc/engine", "-Isrc/sgf",
                          "-Isrc/utils", "-Isrc/patterns", "-DHAVE_CONFIG_H", *SPEC], []),
    # old C code calls specqsort without a declaration; clang 19 rejects that by default
    "456.hmmer": ("files", ["-Isrc", "-DSPEC_CPU", "-Wno-implicit-function-declaration"], []),
    "458.sjeng": ("all", ["-Isrc", *SPEC], []),
    "462.libquantum": ("files", ["-Isrc", *SPEC, "-DSPEC_CPU_LINUX"], []),
    "464.h264ref": ("all", ["-Isrc", *SPEC], []),
    # files.txt names main_new.c, the user's experiment (src_copy); the SPEC sources are lbm.c and main.c
    "470.lbm": ("all", ["-Isrc", *SPEC], []),
}

GENERATED_SUFFIX = (".c.c", ".spanreport", ".spanir", ".o", ".plist", ".dot")


def is_generated(name):
    return name.endswith(GENERATED_SUFFIX) or ".spanir" in name or name == "Makefile"


def walk_files(root):
    for dp, _, fs in os.walk(root):
        for f in sorted(fs):
            yield os.path.relpath(os.path.join(dp, f), root)


def tu_list(bench, bd, old_src, mode, exclude):
    cs = sorted(f for f in walk_files(old_src) if f.endswith(".c") and not is_generated(os.path.basename(f)))
    if mode == "files":
        names = [l.strip() for l in open(os.path.join(bd, "files.txt")) if l.strip()]
        tus = []
        for n in names:
            rel = re.sub(r"^\./", "", n)
            rel = re.sub(r"^not-for-git/src/", "", rel) + ".c"
            tus.append(rel)
        missing = [t for t in tus if t not in cs]
        assert not missing, f"files.txt entries missing in src: {missing}"
        unlisted = [c for c in cs if c not in tus]
        if unlisted:
            print(f"note: .c files not in files.txt: {unlisted}")
        return sorted(tus)
    included = set()
    for c in cs:
        for m in re.finditer(r'#\s*include\s+"([^"]+\.c)"', open(os.path.join(old_src, c), errors="replace").read()):
            included.add(os.path.normpath(os.path.join(os.path.dirname(c), m.group(1))))
    skipped = [c for c in cs if c in included or any(c.startswith(p) for p in exclude)]
    if skipped:
        print(f"note: excluded from the compile database: {skipped}")
    return [c for c in cs if c not in skipped]


def main():
    bench = sys.argv[1]
    apply = "--apply" in sys.argv
    mode, flags, exclude = BENCH[bench]
    bd = os.path.join(BENCH_ROOT, bench)
    old_nfg = os.path.join(bd, "not-for-git")
    old_src = os.path.join(old_nfg, "src")
    legacy = os.path.join(LEGACY_ROOT, bench)
    new_src = os.path.join(bd, "src")
    assert not os.path.exists(new_src), "already converted"

    tus = tu_list(bench, bd, old_src, mode, exclude)
    keep = [f for f in walk_files(old_src) if not is_generated(os.path.basename(f))]
    extra = [f for f in walk_files(old_src) if is_generated(os.path.basename(f))]
    other_nfg = sorted(f for f in os.listdir(old_nfg) if f != "src")
    top = sorted(f for f in os.listdir(bd) if f != "not-for-git")
    odd = sorted({os.path.splitext(f)[1] for f in keep} - {".c", ".h"})
    print(f"{bench}: src/ <- {len(keep)} files; extensions beyond .c/.h: {odd}")
    print(f"  TUs: {len(tus)}; flags: {' '.join(flags)}")
    print(f"  legacy/src-extra <- {len(extra)} files; legacy/not-for-git-extra <- {other_nfg}")
    print(f"  legacy <- top-level: {top}")

    if not apply:
        return
    os.makedirs(legacy, exist_ok=False)
    os.makedirs(os.path.join(bd, "out"))
    for f in keep:
        dst = os.path.join(new_src, f)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.move(os.path.join(old_src, f), dst)
    for f in extra:
        dst = os.path.join(legacy, "src-extra", f)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.move(os.path.join(old_src, f), dst)
    for f in other_nfg:
        os.makedirs(os.path.join(legacy, "not-for-git-extra"), exist_ok=True)
        shutil.move(os.path.join(old_nfg, f), os.path.join(legacy, "not-for-git-extra", f))
    for f in top:
        shutil.move(os.path.join(bd, f), os.path.join(legacy, f))
    for d, _, _ in os.walk(old_nfg, topdown=False):
        os.rmdir(d)  # fails loudly if something non-empty remains
    directory = f"{CONTAINER_ROOT}/not-for-git/spec-2006-c-lang/{bench}"
    db = [{"directory": directory, "file": f"src/{t}",
           "arguments": ["clang", *flags, "-c", f"src/{t}"]} for t in tus]
    with open(os.path.join(bd, "compile_commands.json"), "w") as fh:
        json.dump(db, fh, indent=2)
        fh.write("\n")
    print("done")


main()
