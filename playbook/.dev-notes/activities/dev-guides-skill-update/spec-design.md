# Design

A skill-owned Bash script accepts one or more paths, resolves the guide applicable to each using guide homes found along its ancestor chain, groups identical guide files, and emits filenames, covered paths, and full content. Search reaches the filesystem root and skips unreadable ancestors. Resolve competing homes by the deepest described directory; when tied, use the closer guide home. The lookup does not rely on Git membership.

Each guide home mirrors paths relative to its owning directory, with `dev-guide.md` at its root for the owner. The authoring skill describes this layout. The always-on rule gives short lookup instructions and when to use them, without loading the authoring skill. Shared installation copies the script with the skill. Existing affected guidance and examples should be reconciled with the new layout without losing content.
