#!/usr/bin/env python3
"""One-time M3 conversion: slang/test/<cat>/<name>.c -> test/programs/<cat>/<name>.c
plus a thin slang/test/<cat>/<name>.test wrapper. Also rewrites the span load
and link wrappers to use %corpus. Run from the repo root. Writes
artifacts/bg/M3/mapping.tsv (old path, corpus path, wrapper path).

Usage: convert_to_corpus.py [--dry-run]
"""
import os
import re
import subprocess
import sys

ROOT = os.getcwd()
SLANG = "slang/test"
CORPUS = "test/programs"
SKIP_DIRS = {"src", "manual", ".test_output"}
SKIP_FILES = {"slang_on_src.c", "proto_001.c"}  # proto_001: no-op, handled by hand
MAP = ".dev-notes/activities/span-v1-infra/artifacts/bg/M3/mapping.tsv"
CHECK_RE = re.compile(r"^// ?[A-Z][A-Z0-9]*(-[A-Z]+)?:")
RUN_RE = re.compile(r"^// RUN:")
dry = "--dry-run" in sys.argv
problems = []


def category(rel_dir):
    return rel_dir if rel_dir else "smoke"


def cases():
    for d, dirs, files in os.walk(SLANG):
        dirs[:] = [x for x in dirs if x not in SKIP_DIRS]
        for f in sorted(files):
            if f.endswith(".c") and f not in SKIP_FILES:
                yield os.path.join(d, f)


def write(path, text):
    if dry:
        return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as fh:
        fh.write(text)


def split(path):
    lines = open(path).read().split("\n")
    header, runs, checks, body = [], [], [], []
    seen_check = False
    leading = True
    for ln in lines:
        if RUN_RE.match(ln):
            runs.append(ln)
            leading = False
        elif CHECK_RE.match(ln):
            checks.append(ln)
            seen_check = True
            leading = False
        elif leading and ln.startswith("//"):
            header.append(ln)
        elif seen_check:
            if ln.strip():
                problems.append(f"{path}: non-check text after first CHECK: {ln!r}")
            checks.append(ln)
        else:
            if ln.strip():
                leading = False
            body.append(ln)
    while body and not body[0].strip():
        body.pop(0)
    while body and not body[-1].strip():
        body.pop()
    while checks and not checks[-1].strip():
        checks.pop()
    return header, runs, checks, body


def convert(path):
    rel = os.path.relpath(path, SLANG)
    cat = category(os.path.dirname(rel))
    name = os.path.basename(rel)[:-2]
    header, runs, checks, body = split(path)
    corpus_rel = f"{cat}/{name}.c"
    wrapper = os.path.join(SLANG, cat, name + ".test")

    # Normalize RUN lines.
    spir = None
    extra = None
    for r in runs:
        m = re.match(r"^// RUN: %protoc --decode=spir\.BitTU --proto_path \S+ spir\.proto < %T/(\S+) 2>&1 \| %FileCheck %s(.*)$", r)
        if m:
            spir, extra = m.group(1), m.group(2)
    if len(runs) != 3 or spir != name + ".c.spir.pb" or not runs[0].startswith("// RUN: echo") \
            or not re.match(r"^// RUN: %dslang -p %T/compile_commands\.json %s -bit-spir -out-dir %T$", runs[1]):
        problems.append(f"{path}: unexpected RUN lines: {runs}")
        return None

    what = next((h for h in header if h.startswith("// What:")), "// What: " + name)
    new_runs = [
        f"// RUN: %gen_spir %T %corpus/{corpus_rel}",
        f"// RUN: %decode_spir < %T/{name}.c.spir.pb 2>&1 | %FileCheck %s{extra}",
    ]
    checks = [c.replace('/slang/test', '/test/programs') for c in checks]
    wrapper_text = "\n".join(header + [""] + new_runs + [""] + checks) + "\n"
    corpus_text = "\n".join([what, ""] + body) + "\n"
    write(os.path.join(CORPUS, corpus_rel), corpus_text)
    write(wrapper, wrapper_text)
    return path, os.path.join(CORPUS, corpus_rel), wrapper


rows = []
for p in cases():
    if p in ("slang/test/multi/foo.c", "slang/test/multi/bar.c", "slang/test/multi/multi_two_tus.c"):
        continue  # by hand
    r = convert(p)
    if r:
        rows.append(r)
        if not dry:
            subprocess.run(["git", "rm", "-q", "-f", p], check=True)

# span load wrappers: %slang_test_root/<old> -> %corpus/<corpus>
old2corpus = {os.path.relpath(o, SLANG): os.path.relpath(c, CORPUS) for o, c, _ in rows}
LOAD = "span/test/load"
for d, _, files in os.walk(LOAD):
    for f in sorted(files):
        if not f.endswith(".load.c"):
            continue
        p = os.path.join(d, f)
        txt = open(p).read()
        m = re.search(r"%dslang -p %T/compile_commands\.json %slang_test_root/(\S+) -bit-spir", txt)
        if not m or m.group(1) not in old2corpus:
            problems.append(f"{p}: cannot map {m.group(1) if m else '?'}")
            continue
        c = old2corpus[m.group(1)]
        name = os.path.basename(c)[:-2]
        out = [ln for ln in txt.split("\n") if ln.startswith("//") and not RUN_RE.match(ln)]
        out = [ln.replace("slang/test/", "test/programs/").replace("slang corpus", "shared corpus") for ln in out]
        out += ["", f"// RUN: %gen_spir %T %corpus/{c}", f"// RUN: %span load --check %T/{name}.c.spir.pb"]
        newp = p[: -len(".load.c")] + ".test"
        write(newp, "\n".join(out) + "\n")
        if not dry:
            subprocess.run(["git", "rm", "-q", "-f", p], check=True)

if not dry:
    os.makedirs(os.path.dirname(MAP), exist_ok=True)
    with open(MAP, "w") as fh:
        fh.write("old_case\tcorpus_program\twrapper\n")
        for r in rows:
            fh.write("\t".join(r) + "\n")
print(f"converted {len(rows)} cases")
for p in problems:
    print("PROBLEM:", p)
sys.exit(1 if problems else 0)
