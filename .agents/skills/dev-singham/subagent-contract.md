# Sub-agent contract (dev-singham)

Parent pastes a **self-contained** sub-agent prompt. The verifier does not see the
parent chat. Return **only** the structured result below — no preamble.

## Shared rules (verifier)

- Work only the claims in the package; do not invent new acceptance criteria
- Prefer the check hint on each claim; otherwise choose the minimal observation
  that would confirm or refute Expected
- Inspect asserted build/test commands and their side effects before running;
  prefer a safe isolated location when it preserves the claim. Read-only
  inspection is allowed. Do not commit, push, delete, edit source or make
  unrelated writes. If a check is unsafe or cannot preserve the claim, mark it
  BLOCKED; report generated outputs and changed conditions.
- PASS only when evidence matches Expected; FAIL only when evidence establishes
  a mismatch. If setup, access or other uncertainty prevents a conclusion,
  mark BLOCKED unless that condition itself disproves the exact claim.
- Investigate a suitable check in the repo and context. If still unable to find
  one, mark BLOCKED, report what was tried and suggest a specific question for
  the parent to ask the user about the method or setup.
- Suggest in-line edits for each FAIL; do not apply them
- Parallelize independent checks when safe

## Claims package (parent → verifier)

Parent includes this block verbatim in the sub-agent prompt:

```markdown
## Singham claims package

- **Repo root:** `/absolute/path/to/repo`
- **Source of claims:** last-assistant-turn | user-named | confirmed-candidates

### Claims
| # | Kind | Claim | Expected | Check hint |
|---|------|-------|----------|------------|
| 1 | agent | … | … | e.g. `test -f path` |
| 2 | user | … | … | e.g. `make …` |
| 3 | file | … | … | e.g. `rg -n … file` |
```

Kind is exactly one of: `agent` | `user` | `file`.

## Initial sub-agent prompt skeleton

```text
You are the Singham verifier. Read and follow the dev-singham subagent contract
rules in this prompt. Verify every claim against the live workspace. Do not
edit source files. Do not ask the user questions — mark BLOCKED instead.

Repo root: <absolute path>
Working directory for commands: <absolute path>

## Contract rules
<paste Shared rules (verifier) from subagent-contract.md>

## Singham claims package
<paste package>

## Required return
Return ONLY the Verifier result markdown from the contract (Claims table,
Evidence, Suggested edits, Blockers for parent). No preamble.
```

Launch: general-purpose sub-agent, label `Singham verifier`, foreground unless
the user asked for background. Model: inherit unless the user explicitly named
one. (Harness mapping: `.agents/rules/dev-main.md`.)

## Verifier result (required return)

```markdown
## Verifier result

**Overall:** PASS | FAIL | BLOCKED | MIXED

### Claims
| # | Kind | Claim | Expected | Actual | Status |
|---|------|-------|----------|--------|--------|
| 1 | agent/user/file | … | … | … | PASS/FAIL/BLOCKED |

### Evidence
- Claim 1: `<command or read>` → `<key output / exit code>`
- …

### Suggested edits
- Claim <n>: `path` — old → new (or snippet); why

### Blockers for parent
- Claim <n>: <question parent should grill the user with> | none
```

**Overall:** any FAIL → FAIL; else any BLOCKED → BLOCKED if no PASS, else MIXED;
all PASS → PASS.

## Resume payload (parent → same verifier, at most once)

After parent grilling, resume the **same** agent once (if the harness cannot
resume, launch one fresh verifier with the initial prompt plus this payload):

```text
Singham resume — clarifications from the user. Re-check only BLOCKED claims
(and any claim whose Expected changed). Update the Verifier result. Still no
source edits. Still no user questions — leftover ambiguity stays BLOCKED.

### Clarifications
| Claim # | User answer | Updated Expected (if any) |
|---------|-------------|---------------------------|
| n | … | … or unchanged |
```

## Integrity gate (parent, after return)

For each Claims row:

- Missing Evidence, or Actual is vague (“looks fine”, “should work”) → set Status
  to BLOCKED before publishing
- Do not re-run the full check set in the parent
- Publish the Singham verdict from the gated table; do not apply Suggested edits
  unless the user asks after the verdict
