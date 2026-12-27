# Critic focus

Choose an economical set of specialized positive and negative critics for the selected scope, at least one per side. Give each a clear focus; consult the prompter when a consequential allocation is unclear. Keep related joins in scope. Consider complexity, reuse, conventions, modularity, redundancy, resource use, documentation and alignment; for writing or research consider evidence, clarity, audience and claims. Select only relevant lenses. Every critic gets the full packet.

## Launch

Launch every critic in one message. Set `side` to `positive` or
`negative`. The assigned file is `<dir>critic-<side>-<k>.md`. The slice
dir is `<dir><side>-<k>/`. `<dir>` is the pipeline directory with its
slash. Start `<k>` at 1 for each side. In `focus:`, name milestone
ids, `requirements`, `design choices`, or a combination.

Launch the synthesizer when every critic file is ready. Pass the packet
and every critic path.
