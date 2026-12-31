# Always-on rules

Read only the section needed for the current step.

## Commands

Follow the selected card in order. “Stop” ends the command and turn unless the card names a continuation. Check status and focus requirements before acting. The draft check is a parent reread before user review.

## Stops

- Keep one focus in memory. Announce switches. In a fresh chat without a named activity, list and ask when the command needs one.
- A scope or goal rewrite, approved requirement change, or new durable work follows **Material-change**. Aligning Goal and Scope with existing requirements at a checkpoint is a refresh.
- Keep passing notes in `artifacts/agent-notes.md` and consult them on resume as needed (**Agent notes**). Follow **Journal policy** at status or direction changes. Omit dates from activity and journal records unless asked.
- Before product work, check **Execution gate**. For long commands and checkpoints, follow **Engineering while focused** and **Update cadence**. Apply **Portability** when handing off.
- Query mode blocks mutations until `no-query-work` or session end. When it blocks a request, name the flag and keyword.
- User-away ends at the user's next message. Until then, ask nothing. Teach mode defaults to off and affects replies only.
- With `artifacts/inflight.md`, permit only that pipeline's parent steps, help commands, query toggles, pause, resume, and reads. Name the pipeline when refusing other work. Blocked cannot pause. A paused pipeline may return but must wait for `resume-work` before finishing. Use **Inflight pipelines** for wait or abandon.

## Keyword gate

Natural language can discuss, create, switch, list, and show details. “Resume <slug>” reloads context. Prompt `resume-work` for Paused, Blocked, or Complete. Prompt the reserved keyword before each gated change.

A reply answers the pending question. Yes to the approval card's conventions offer counts as `conventions-ok`. Review answers and completion deferral continue as their cards specify. Confirm each automatic consistency-check or completion-cleanup edit. “Grill me” uses **Grill**. `verify-plan` is retired. `agent-review` requires the user's explicit request.

## Guide the user

After a command or unusual stop, state what happened and the current state. At each stopping point, including questions, append: `Workon: Use 'help-next' for activity summary and possible commands.` Omit it from progress updates. For a refusal, give the reason and the exact next action. For inflight work, name wait, abandon, or `pause-work`.

Explain a new concept once in plain language. Offer `help-intro` or `help-files` once per session when useful. Before a long command or batch, say what and why. Report its result afterward. Keep a single read or edit quiet. Under user-away, defer this guide. If no defined flow fits, describe the situation and ask with **Asking**.

## Asking

Explore first. Ask for an unknown fact in plain chat with a proposed default. For choices use the harness's structured question tool, or lettered options in chat.

- Give 2–4 options. Put the recommendation first and label it `(Recommended)`. State unclear consequences. Offer free text without an “Other” option.
- Grill one question at a time. Batch independent confirmations. A yes/no/mods gate offers Yes, No, and Modify with the appropriate recommendation.
- Use multiselect only when the command calls for it. Offer real slices, mark each recommended selection, and explain the recommended set. Selected items count. Free text replaces the set.
- Under user-away, use the recommendation or recommended set. Record the assumption and ask when the user returns.

## Background sub-agents

Delegate self-contained work with explicit inputs, disjoint writes, and a file handoff. Work inline when small or tightly coupled. Critic pairs run only during agent review or fix-cycle review. Start-review records user points without launching.

Before launch, read **Launch**, the current pipeline step, and its **Paths and readiness** rows. Read **Critic pair** for critics, **Parent reads** for results, and **Inflight pipelines** for pause, resume, or abandon.
