# `workon-list`

Status: any; no focused activity needed; read-only unless the user asks to save output.

Resolve the activity home using the `Activity home` rules in `SKILL.md`, then enumerate activity directories under `<home>/activities/`, including Complete. For each, inspect only the version row in the first 16 lines of `activity.md`. If compatible, show the slug and full `spec-def.md`; report a missing summary by slug. For a missing, malformed, duplicate, or incompatible version, show the slug and issue only and prompt `fix-activity`; do not read its other records. Use straightforward shell commands and bounded output. If requested, save the same output to the user's chosen file. Offer a targeted search when useful, for example `rg -n -i 'search terms' <home>/activities/*/spec-def.md`; explain that direct shell search does not check versions.

**Details** (no resume): check the version before showing the full path plus the first ~20 lines of `activity.md`, then stop.
