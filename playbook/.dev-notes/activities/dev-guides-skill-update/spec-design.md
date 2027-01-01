# Design

A skill-owned Bash script accepts one or more paths, resolves the guide applicable to each using guide homes found along its ancestor chain, groups identical guide files, and emits filenames, covered paths, and full content. Search reaches the filesystem root and skips unreadable ancestors. Resolve competing homes by the deepest described directory; when tied, use the closer guide home. The lookup does not rely on Git membership. It treats existing directories as directories and other paths as files, and reports paths without a match.

Each guide home mirrors paths relative to its owning directory, with `dev-guide.md` at its root for the owner. The authoring skill describes this layout. The always-on rule gives short lookup instructions and when to use them, without loading the authoring skill. Shared installation copies the script with the skill. Existing affected guidance and examples should be reconciled with the new layout without losing content.

With no path, lookup uses `.`. Normal output names each guide relative to its guide home; `-v` also shows its absolute path. Recoverable access failures are silent in normal output; `--trace` shows attempts and access issues, and `--help` lists options. Handled outcomes return zero.
