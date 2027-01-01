# Agent notes

- Design must specify reconciliation across profile switches and account for overlapping directory and entry-file mappings.
- Verify each CLI's current read-only invocation and output handling; availability does not establish authentication.

- M3 blocked on real provider and interactive Vim/zsh verification. Codex and Cursor could not initialize services in sandbox; Claude reported not logged in. Fake provider end-to-end passes. Resume with user evidence and address failures before checking M3.
- User confirmed real Codex and Cursor runner responses; real Claude verification is deferred at user request. Check interactive Vim and zsh workflows after resume; review Codex diagnostic noise.

- On resume, use isolated real interactive user results for Vim ask/rewrite and zsh ask/command; real Claude remains deferred by user. User must choose when to sync into their home.
