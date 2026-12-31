# REF1: Tool-native agent asset paths

## Source

- Codex repo-local skills and `AGENTS.md`: https://developers.openai.com/blog/skills-agents-sdk
- Codex custom project agents: https://learn.chatgpt.com/docs/agent-configuration/subagents
- Claude Code project skills, rules, and agents: https://code.claude.com/docs/en/skills and https://code.claude.com/docs/en/sub-agents

## What it establishes

Codex supports repo-local `.agents/skills/` and project agents in `.codex/agents/`. Claude Code documents project skills, rules, and agents under `.claude/skills/`, `.claude/rules/`, and `.claude/agents/`. The Agent Skills file format is portable, but the project discovery paths are not identical. This supports a single shared source where discovery works and tool-native paths where required.
