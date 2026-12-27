# `teach-off` / `teach-brief` / `teach-deep`

Status: any; no focused activity needed. Session flag (**Teach mode**); no
status change, no journal, no file edit. Default `off`.

Controls how much the agent teaches the domain and engineering content of
the current task in its replies: design rationale, implementation
concepts, and tradeoffs. It does not change the one-time workon-concept
gloss in **Guide the user**, and it never adds teaching prose to records
(`activity.md`, `spec-design.md`, code comments follow **Comments** and
**Writing style** regardless of level).

When teaching, lead with the bottom line and an end-to-end picture. Start
at the highest useful level, then iteratively explain each relevant level
and how its parts connect. Maintain a shared picture instead of repeating
the overview; refresh it when the topic changes or context is needed.
For large text or code projects, balance the general concept with the
system design and components that realize it by default. Follow the user's
queries to shift the emphasis and depth; the user can ask for more detail.

- **`teach-off`** (default): state design and implementation facts
  tersely, as the records already require. Add nothing extra.
- **`teach-brief`:** at natural checkpoints (a new Design Decision, a
  milestone done, a non-obvious construct) add a compact picture of the
  concept, its realization, and the relevant component's role. Usually use
  1-3 sentences inline; expand when asked. Do not turn a reply into a lesson.
- **`teach-deep`:** proactively explain reasoning, alternatives
  considered, and relevant concepts as they come up. Begin with the shared
  picture, then progressively detail relevant components, connections,
  decisions, and code during planning and implementation. Walk through
  non-trivial code with short inline commentary as you write it. Still
  bounded by **Fewer prompts** and **Writing style**; follow the user's
  questions when choosing where to go deeper.

Switching levels says which one is now active, in one line.
