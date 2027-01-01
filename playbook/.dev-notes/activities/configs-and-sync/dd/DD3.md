# DD3: Agent requests

Both frontends call a shared runner with prompt and mode. Select `AGENT_PROVIDER` when specified; otherwise choose first available Codex, Claude, Cursor. Report failures without silent fallback. Use provider defaults absent an explicit compatible model, normalize output to plain text, and prevent direct edits for ask and rewrite requests. Vim and zsh keep their existing review workflows. Verify CLI flags against installed versions. (DC03)
