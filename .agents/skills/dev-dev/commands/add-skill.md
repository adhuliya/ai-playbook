# `add-skill`

1. Resolve a short kebab-case name with the `dev-` prefix. Refuse an existing destination or a name without the prefix.
2. Create `.agents/skills/<name>/SKILL.md` with matching `name` frontmatter and a useful non-empty `description` that says when to use the skill. A plain string or YAML block description is fine.
3. Add only the templates, references, or scripts needed by the skill. Keep paths relative to its directory and link to every supporting file from `SKILL.md` or a command card.
4. Run `check-assets` and report the created paths. Keep the common skill in this one location.

