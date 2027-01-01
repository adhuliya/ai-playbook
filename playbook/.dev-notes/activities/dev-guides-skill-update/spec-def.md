# Problem and scope

Guides are currently placed throughout the source tree and agents must find them by walking directory paths. Centralize guide storage and provide a concise, portable lookup for agents, including nested modules and parent workspaces.

## Scope and constraints

- Store guides beneath each owning `.dev-notes/dev-guides/`, mirroring the described directory tree; the owner's root guide lives directly in that directory.
- Provide an agent-facing Bash lookup with one or more paths, selecting the nearest applicable guide per path, grouping repeated results, and printing each guide's content and covered paths.
- Search applicable parent and nested guide homes up to the filesystem root, without Git boundaries; silently skip parent directories that cannot be read.
- Support macOS and Linux without requiring agents to read the full guide-authoring skill. Keep the always-on reading instructions much shorter than 200 words.
- Default to the current directory, handle recoverable errors quietly, and offer concise guide locations with an optional verbose absolute location.
- Update the skill and affected shared guidance and relevant playbook-owned guide examples or templates. Preserve guide content during any migration.

## Success

Agents can retrieve the correct nearest readable guide for each path across nested homes, including a shared guide only once, using an installed skill script; guide authors have consistent storage instructions.
