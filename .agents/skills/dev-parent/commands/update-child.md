# `update-child`

Pass the parent version gate. Resolve the requested child names from `.gitmodules`; do not infer membership from folders. Initialize or update only the named child with `git submodule update --init -- <path>`. If the user asks to advance to the configured remote branch, use `git submodule update --init --remote --checkout -- <path>` and report the resulting commit for review. Do not update every child unless requested. Do not commit the changed gitlink.
