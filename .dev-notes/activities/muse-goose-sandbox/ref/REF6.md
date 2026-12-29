# REF6: Codex custom agents and subagents

- source: https://learn.chatgpt.com/docs/agent-configuration/subagents?site_locale=en&surface=app
- kept: context-only
- fetched: 2026-12-22
- learned: Codex custom agents are standalone TOML files in `~/.codex/agents/` or project `.codex/agents/`. They inherit the parent provider, MCP servers, permissions, and tool context; their instructions can route bounded tasks through a shell helper. This supports the simple custom-agent-plus-Goose-runner design without a separate MCP service.
