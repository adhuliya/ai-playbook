# RD4: Delegate bounded tasks from Codex to Goose/Muse

## Requirement
Configure a simple Codex custom agent/helper path that delegates bounded work to Goose using the local Muse server.

## Acceptance
- Delegate self-contained search, research, long-running-tool, and summarization tasks and return a concise result.
- Use the agent-box and Goose auto mode without a separate MCP service.
- Keep Codex on `workspace-write` with `on-request` approvals so commands allowed by the box, including common read-only shell commands, do not require repeated approval.
- Respect the configured local server limit of two 64K sessions.

DD: DD3
TC: TC4 (M6)
Revision: replan
