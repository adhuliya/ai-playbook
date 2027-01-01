# RD4: Agent provider selection

Make Vim and zsh agent helpers work with Codex, Claude, or Cursor by user choice. When no provider is chosen, select the first available in that order. Support provider-specific invocation and model settings, and report unavailable or failed providers clearly. Preserve Vim's review-before-apply workflow and zsh's command review workflow. Define and verify the invocation and permissions for each provider.

DD: DD3
TC: TC4 (M3), TC5 (M3), TC6 (M3)
