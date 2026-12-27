# Tool runs and usage

- Main agents and sub-agents: keep tool results to 40 lines by default. Batch independent reads. Use command flags, `rg`, `grep`, `head`, or `tail` to find specific messages and relevant excerpts. Expand deliberately beyond 40 lines when the complete context is needed to understand or verify the work; do not discard relevant evidence. Start large diffs with `git status --short` or `git diff --stat`.
- Batch edits that belong to one step using edit tools. Combine dependent reads or build steps where practical. Keep destructive actions separate from reads and within the confirmed set.
- When developing a feature, reuse the project's logger and levels. Use existing logs first. Add targeted messages at key decisions, state changes, or failures when they help confirm behavior. Include the context needed to diagnose the event. Omit secrets and full payloads.
- Use flags, log levels, or event filters to isolate the behavior under investigation. Capture noisy commands in a fresh temporary log, including both output streams. Print the saved exit status and initially at most 39 log lines. Search by event or error marker and expand the context only when needed.
- Before handoff, remove temporary diagnostics. Keep messages useful in normal operation at the project's customary levels.
