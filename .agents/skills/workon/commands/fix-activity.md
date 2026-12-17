# `fix-activity`

Status: any. Explicit keyword only. Usage: `fix-activity [<target> | tidy]`. Preserve status and product code. Query mode blocks migration and audit writes. During an inflight audit, only its own continuation may run.

1. Check the focused activity version. On a match use `policy/split-audit.md`. On return, continue its pending audit step.
2. On a mismatch read `repair.md` and use its version entry and scripted split. Only this branch interprets older records.
3. After migration, stop and name the keyword to retry. A current-version audit starts with a fresh `fix-activity`.
