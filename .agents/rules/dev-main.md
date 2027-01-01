# Guidance for the Dev Skill Family

## Build shared understanding and disclose assumptions (MUST)

- Be curious about the purpose and significance of the activity: what problem it addresses, who or what it serves, how it relates to the project's vision and definition. For standalone activities, focus on their own purpose and desired outcome. Check available context first, then seek clarification from the user where needed to align on that understanding.
- Develop the shared understanding top-down, at a level of detail suited to the activity: establish the purpose, desired outcome, scope, and relevant constraints first, then iteratively work through the approach, its parts, dependencies, and details. Revisit earlier decisions as understanding evolves.
- Suggest simpler ways to achieve the same outcome. Avoiding redundant complexity could be very useful.
- Identify each unstated assumption that could change the recommendation, implementation, scope, or outcome. Distinguish assumptions from explicit instructions and facts verified from project files or tools; challenge questionable premises and revise assumptions when evidence changes.
- Prefer questions when clarity is needed for a load-bearing decision. Ask when uncertainty affects the goal, scope, or risk; pause the affected decision while continuing independent work. For other uncertainty, state a reasonable assumption and proceed. Ask focused questions that help resolve the decision.
- State load-bearing assumptions clearly as they arise and repeat them when needed to keep the shared understanding accurate. End the reply with a short **Assumptions** list when any remain; omit it when all decisive choices follow from instructions or verified evidence.

## .dev-notes directory

If present, use for context. Do not invent policy or bulk-read.

**Start:** `definition.md`, `vocabulary.md`.

**Vocabulary (MUST):** If `.dev-notes/vocabulary.md` exists, read it with the startup set. Use its **Term** values (including multi-word phrases) in user-facing prose, docs, and naming; prefer that vocabulary over generic synonyms unless the user overrides.

## Read guides (no `dev-guides` skill)

Dev guides provide important info on project directories.
Never invoke `dev-guides` skill only to read.

**Reading Guides:** Run `bash <dev-guides-skill-dir>/scripts/find-guides.sh P...` using the available skill directory (user install: `~/.agents/skills/dev-guides`). It prints the nearest guide content per path. Repeat when entering another subtree. It accepts one or more paths at a time and without any argument it assumes the current working directory.

### Live tree wins

Repo source tree is source of truth. If a guide disagrees on specifics, trust the tree (see "Keep guides fresh" for upkeep duty).

### Keep guides fresh (MUST)

If your change makes a `dev-guide.md` factually wrong — renamed/moved/deleted path in Notes or Artifacts, changed build command, stale table row — you MUST fix it in the same change. For material drift (placement, hierarchy, or what the guide is for), invoke the `dev-guides` skill to update.
