---
name: dev-singham
description: >-
  Evidence-based verification of agent completion claims, user-claimed tasks, and
  factual statements in files, preferably via a fresh verifier sub-agent.
  Use when the user invokes dev-singham, asks to verify claims/tasks/docs, or wants a
  pass/fail verdict with suggested fixes.
disable-model-invocation: true
---

# dev-singham

Verify claims against reality. Parent extracts a **claims-only** package and
uses one fresh general-purpose verifier sub-agent when available and permitted.
Trust observed commands and reads, not summaries. If delegation is unavailable,
perform a separate verification pass inline and disclose that it is not
independent. Use the same evidence and integrity rules in either case.

Sub-agent prompt shapes, package schema, return schema, resume payload:
[subagent-contract.md](subagent-contract.md).

## Roles

| Role | Owns |
|------|------|
| **Parent** | Claim extraction, claim scoping, verifier launch/resume or inline fallback, user clarification, integrity gate, final verdict |
| **Verifier** | Run checks, fill Expected/Actual/Evidence/Status, suggest in-line edits for FAILs — no user dialogue or source edits |

## Workflow

```
Progress:
- [ ] 1. Resolve claim set (user-named → else last assistant turn → escape hatch)
- [ ] 2. Build claims-only package (no done-narrative)
- [ ] 3. Launch one verifier, or use the disclosed inline fallback
- [ ] 4. Integrity gate on return
- [ ] 5. Resolve BLOCKED rows with investigation or user help, then at most one resume
- [ ] 6. Deliver Singham verdict; do not apply edits
```

### 1. Resolve claim set

Priority:

1. User-named claims, files, or checklist items
2. Else: checkable assertions from the **last assistant turn** only (completion / “done” summary)
3. **Escape hatch:** if that yield is empty or too vague → propose candidate claims and ask the user. For large sets, group related claims and proceed within scope; report any coverage limits.

Skip pure opinions and unstated future work unless the user asks.

Cover all kinds that apply:

| Kind | Source | Question |
|------|--------|----------|
| agent | Assistant results, paths created, commands said to succeed | Did this happen / is it true? |
| user | Explicit checklist, “we have X”, acceptance criteria | True in the workspace? |
| file | Guides, READMEs, skills, comments, scripts | Live tree/build/test matches? |

Extract concrete assertions only (paths, commands, exit codes, contents, counts,
exists, builds, tests pass).

### 2. Claims-only package

Build the package per [subagent-contract.md](subagent-contract.md). Include:

- Absolute **repo root**
- Numbered claims: kind, claim text, expected observation, optional check hint
- **Do not** paste the agent’s done-narrative or prior chat justification

### 3. Launch verifier

When available and permitted, launch exactly one sub-agent:

- general-purpose
- foreground unless the user asked for background
- description / label: `Singham verifier`
- inherit the model unless the user explicitly requested one
- Prompt: self-contained; paste claims package + contract rules (verifier does not see parent chat)

If unavailable, the parent performs a separate inline pass using the verifier
contract and states in the verdict that verification was not independent.

### 4. Integrity gate

Trust PASS/FAIL when each row has Expected, Actual, and Evidence (command or read + key result).

If a row lacks evidence or Actual is hand-wavy (“looks fine”, “should work”):

- Downgrade that row to **BLOCKED** (do not silently keep PASS)
- Do not re-run the full check set in the parent

### 5. Resolve blockers → one resume

When a claim is BLOCKED, including an unclear verification method, vague
expectation, environment failure, or conflicting evidence:

1. Investigate the repository, available checks and relevant context to find a suitable method or resolve the blocker.
2. If still unresolved, ask the user for the intended verification method, setup, expectation or other missing information. State what was tried; use `dev-grill` when appropriate.
3. Recheck affected claims inline in fallback mode; otherwise resume the same verifier at most once with the clarifications (if resume is unavailable, launch one fresh verifier with the original package plus clarifications).
4. Leftover ambiguity stays **BLOCKED** in the final verdict

### 6. Verdict (required)

Publish the structure below. Prefer the verifier’s table after the integrity gate;
parent may adjust Overall and BLOCKED rows only as above.

```markdown
## Singham verdict

**Overall:** PASS | FAIL | BLOCKED | MIXED

### Claims
| # | Kind | Claim | Expected | Actual | Status |
|---|------|-------|----------|--------|--------|
| 1 | agent/user/file | … | … | … | PASS/FAIL/BLOCKED |

### Evidence
- Claim 1: `<command or read>` → `<key output / exit code>`
- …

### Suggested edits
For each FAIL: path, old → new (or concrete snippet), why (which claim).
```

**Overall:** any FAIL → FAIL; else any BLOCKED with no PASS → BLOCKED; else
PASS+BLOCKED → MIXED; all PASS → PASS.

Do **not** apply suggested edits unless the user explicitly asks after the verdict.

## Evidence rules (parent must enforce on the verifier)

1. **Run or inspect** — run commands, read and search files as needed
2. **No credit without evidence**
3. **Status** — PASS only on a match; FAIL only when evidence establishes a mismatch. Use BLOCKED when evidence is inconclusive, including missing setup or environment access, unless that condition itself disproves the exact claim.
4. **Checks** — inspect an asserted build/test command and its side effects before running. Prefer a safe isolated location when it preserves the claim being tested. Do not commit, push, delete, make unrelated writes, or run unsafe checks without authorization; mark BLOCKED if no suitable safe check is available. Report any generated outputs and changed test conditions.
5. **Live tree wins** over docs for structure facts; a demonstrated doc mismatch is FAIL with a suggested edit.

## Anti-patterns

- Parent verifying when an independent verifier is available and permitted
- Dumping chat/done-narrative into the verifier prompt
- Passing because the agent “would have” done it
- Fan-out of multiple verifier agents
- Full parent re-verify of every check
- Silent fixing during verification
- Unbounded grill/resume loops
- Style FAILs with no stated expectation

## Examples

**Agent claim:** “Added `.dev-notes/dev-guides/span/pkg/idgen/dev-guide.md`.”
- Expect: file exists and is non-empty
- Check: `test -f … && wc -l …`
- PASS only if present

**User claim:** “`make slang-dbg` succeeds in this environment.”
- Run: `make slang-dbg` from repo root
- PASS only on exit 0

**File fact:** Guide says `genir.cpp` is built by CMake.
- Read `slang/CMakeLists.txt` `add_executable` list
- FAIL if absent; suggest guide wording fix
