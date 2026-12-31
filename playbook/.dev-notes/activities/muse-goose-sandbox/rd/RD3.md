# RD3: Run agents in a configurable host box

## Requirement
Adapt the existing agent-box sample for direct use in any project folder with Goose or Codex and configurable read-only/read-write locations.

## Acceptance
- Run Goose from the caller's project directory so relative instruction files such as `goose run -i test32K.txt` resolve there.
- Default to broad reads except protected sensitive paths, and limit writes to the current project plus explicitly configured read-write paths. Provide CLI read denials and write grants/denials; allow nested read-only overrides.
- Keep common inspection commands such as `ls`, `cat`, `head`, and `tail` prompt-free while preserving the selected box boundaries.
- Keep sensitive locations excluded, document the practical limits of macOS `sandbox-exec`, and provide a reversible SandVault removal/cleanup path.

DD: DD1, DD2
TC: TC3 (M3)
Revision: replan
