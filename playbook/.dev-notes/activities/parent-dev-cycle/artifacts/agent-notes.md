# Agent notes

- resolved: Resumed aggregate work reuses the old feature branch while it exists. A replacement is created only after the old branch is confirmed merged and deleted; otherwise stop for recovery (RD15).
- resolved: Use a readable branch slug plus a stable hash for workset filenames; store exact branch/worktree identity inside. `dev-workon` does not own the filename lookup (DC01).
