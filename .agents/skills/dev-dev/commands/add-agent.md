# `add-agent`

1. For this version, accept Codex project agents only. If another tool is requested, explain that its directory is a placeholder and stop before writing.
2. Resolve a short kebab-case name with the `dev-` prefix. Refuse an existing destination or a name without the prefix.
3. Create `.codex/agents/<name>.toml` with a matching `name`, a concise `description`, and task-specific `developer_instructions`. Add optional model settings only when the user requests them or an existing project convention requires them.
4. Run `check-assets`, then use a disposable Codex session to confirm discovery and invoke the agent when end-to-end verification is requested.
5. Keep the repository file as the canonical source. Do not copy it manually; user-level installation is available only through the explicit `playbook/scripts/sync-playbook.sh --user-assets` mode.

