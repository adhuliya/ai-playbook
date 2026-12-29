# Collate M3
- result: pass
- evidence: `rg -q '^## Purpose$' .dev-notes/definition.md && rg -q '^## Audience$' .dev-notes/definition.md && rg -q '^## Subject$' .dev-notes/definition.md && rg -q '^## Scale and homes$' .dev-notes/definition.md && rg -q '^## Navigation$' .dev-notes/definition.md && rg -q '^## Catch-up$' .dev-notes/definition.md && rg -q '^## Revision record$' .dev-notes/definition.md`: exit 0, all seven H2 titles present
- joins: none
- next: none
