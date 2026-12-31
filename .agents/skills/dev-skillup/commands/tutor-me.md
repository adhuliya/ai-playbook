# `tutor-me`

Mode: any (switch / confirm).

Reads: modes/tutor-me.md, policy/planning-quality-bar.md, policy/contracts.md, policy/project-lab.md (if lab bound), templates.md

Enter tutor-me mode. Explicit confirmation required before loading the pack
(ask-mode); this keyword counts as confirm.

1. Set `learning.md` `mode` to `tutor-me`.
2. If `tutor.md` is missing, seed it from `templates.md` (`status: Planning`).
3. Read `modes/tutor-me.md` (skip if already loaded this focus).
4. If curriculum is missing or thin:
   - Run the Planning quality bar (motivation refresh, foundations check,
     incremental curriculum with practice + evidence) into `tutor.md`.
   - Project Lab guide spine if bound.
   - File review of `# Curriculum`.
   - Require `approve-plan` before the first `learn-session`.
