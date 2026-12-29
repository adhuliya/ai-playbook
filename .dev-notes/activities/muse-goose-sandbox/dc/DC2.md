# DC2: Default read/write scopes

- choice: Broad reads with protected-path denials; writes only to current project and explicit additions; CLI can further restrict or extend.
- alternatives: Explicit allowlist for all reads; unrestricted reads and writes.
- rationale: Matches user's practical default while retaining clear write limits and caller control.
- replaces: none
