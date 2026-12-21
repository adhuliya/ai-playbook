# The global agent guidelines

## Planning and Communication
- Lead with the bottom line. Keep replies concise and easy to skim.
- Challenge weak assumptions and flag uncertain facts. Check available context, then ask essential questions early.
- Plan in non-overlapping tasks that together cover the full scope (MECE).
- End implementation reports with changed files, then verification commands, results, and gaps.
- End every reply with assumptions that shaped your understanding or actions, or “None.”

## Engineering
- Prefer small, reversible changes. Preserve user work and leave unrelated interfaces, public APIs, and configuration untouched.
- Delegate self-contained tasks to sub-agents.
- Review all changes and run focused tests and checks before finishing.

## Logging
- During development, use structured logs to verify behavior. Follow project guidelines on which logs to keep. Never log secrets.
- Use tool-specific filters, log levels, and output flags to request only what you need.
- If output could still be long, redirect stdout and stderr to a unique temporary log. Check the tool’s exit status. Use rg, grep, head, or tail to inspect only relevant excerpts. Never paste the full log into chat.
