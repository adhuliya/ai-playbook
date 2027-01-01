# RD3: Convenient unambiguous repository selection

Always-on root `AGENTS.md` instructions accept convenient natural phrases for a repository at any depth below the current aggregate, then resolve the phrase to one canonical repository path and role. The same identity is used by `dev-parent` commands. For example, “the `api` project under `billing-parent`” distinguishes the project repo from the exclusive-parent repo and from similarly named children elsewhere. The vanilla playbook keeps these instructions minimal; parent initialization seeds a parent-specific section with room for local guidance.

## Acceptance checks

- A natural phrase resolves to one repository and shows its full path from the aggregate root and its role in the parent hierarchy.
- The common unique-name rule is available from root `AGENTS.md` even when `dev-parent` is not invoked.
- Parent initialization adds the parent-specific section without replacing existing root instructions. It preserves the vanilla guidance lines and tells owners to retain them for context.
- The parent guidance is seeded once and then owner-maintained; normal skill updates do not rewrite it. Separate exclusive and aggregate templates concisely explain the local hierarchy and ownership of notes, guides, and activities (RU1.2).
- Duplicate child names at different nesting levels trigger disambiguation rather than a guessed target.
- Commands show the resolved repository before operating in it; words such as “pull” are clarified when they could mean fetch, integrate a branch, or advance a gitlink.

DD: DD1
TC: TC1 (M1)
