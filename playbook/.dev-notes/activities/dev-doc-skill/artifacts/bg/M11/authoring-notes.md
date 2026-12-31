# Job m11-authoring-notes
- result: done
- changed: `.agents/skills/dev-doc/SKILL.md`, `.agents/skills/dev-doc/references/rendering.md`
- tests: `rg -n -i 'column|wrap|break|overflow|list|40\+|content need|sparse|dense' SKILL.md references/rendering.md`: Authoring rules + Tables mention columns-by-need, wrap/break, 40+, list fallback
- case: skill-layout-notes: pass
- notes: Did not run `./scripts/verify.sh all` (theme/fixture owned by m11-table-fixture). Hierarchy bullets kept; card stays short; element-specific table-header look stays in rendering.md only.
