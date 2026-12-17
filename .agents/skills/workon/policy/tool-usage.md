# Tool runs and usage

- Keep each tool result to 40 lines. Batch independent reads. Use `rg`, `head`, or `tail` for excerpts. Start large diffs with `git status --short` or `git diff --stat`.
- Batch edits that belong to one step using edit tools. Combine dependent reads or build steps where practical. Keep destructive actions separate from reads and within the confirmed set.
- When developing a feature, reuse the project's logger and levels. Use existing logs first. Add targeted messages at key decisions, state changes, or failures when they help confirm behavior. Include the context needed to diagnose the event. Omit secrets and full payloads.
- Use flags, log levels, or event filters to isolate the behavior under investigation. Capture noisy commands in a fresh temporary log, including both output streams. Print the saved exit status and at most 39 log lines. Search by event or error marker and expand the context only when needed.
- Before handoff, remove temporary diagnostics. Keep messages useful in normal operation at the project's customary levels.
