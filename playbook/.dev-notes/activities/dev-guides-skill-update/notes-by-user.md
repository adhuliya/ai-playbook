# Notes by user

- Store all dev-guide files under `.dev-notes/dev-guides/`, including the root guide.
- A script accepts one or more paths and returns the nearest applicable guide contents with the paths each covers; report shared results together.
- Parent and module guide homes may both exist. Search upward without Git checks up to the filesystem root, silently ignoring errors reading parent directories.
- Use a simple Bash script compatible with Linux and macOS.
- Agents retrieving guides should not read the full authoring skill. Keep the guide-reading instructions in `dev-main.md` much shorter than 200 words.
