# Job m10-authoring-card
- result: done
- changed: `.agents/skills/dev-doc/SKILL.md`, `.agents/skills/dev-doc/scripts/verify.sh`
- tests: `cd .agents/skills/dev-doc && ./scripts/verify.sh all`: VERIFY OK (all)
- case: skill-authoring-card: pass
- notes:
  - SKILL.md: Authoring rules card after First invoke (heading levels, peer/nest hierarchy, no prose/bold outline parents, ASCII bookmarks; transferable report/deck/poster/HTML). Softened stop-loading line — keep Authoring rules after scaffold; side files optional until reinvoke.
  - verify.sh: `check_skill_authoring_card` / `m10` target; wired into `all`. m9 cases still pass.
