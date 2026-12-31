# `add-rule`

1. Resolve a short kebab-case filename with the `dev-` prefix. Refuse an existing destination or a name without the prefix.
2. Create `.agents/rules/<name>.md` with focused instructions that apply across supported agents. Keep tool-specific behavior in that tool's native path.
3. Confirm `.dev-notes/dev-guides/.agents/dev-guide.md` still says to read every `.agents/rules/*.md` file. Update it only if that shared entry behavior is missing or inaccurate.
4. Run `check-assets` and report the created path. Do not copy the rule into `.codex/`, `.claude/`, or `.cursor/`.

