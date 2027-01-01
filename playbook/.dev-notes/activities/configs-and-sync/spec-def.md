# Definition

## Problem

Tool configs are flat, machine sync retains changed and deleted installed files, and the Vim and zsh agent helpers assume Cursor. The user wants a coherent way to maintain configs, plugins, and agent choices across machine profiles.

## Scope and success

Organize configs by tool, reconcile the sync-owned `~/.playbook` contents with the selected machine profile, retain one sync entry point, and support Codex, Claude, and Cursor in the Vim and zsh helpers. Include vendored vim-gitgutter and blamer.nvim plugins with instructions for refreshing them; enable blamer by default. Verify behavior using focused automated checks and practical checks; when permissions or environment prevent a real check, provide the user commands and expected observations.

Machine config files outside `~/.playbook` retain their local content and use source blocks. Define profile switching and reconciliation details in design.
