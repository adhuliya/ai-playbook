# Launch

For each role, choose the least costly available agent capable of the job, including iterative tool and investigation work, without sacrificing quality. Honor explicit user agent or model choices and host restrictions; work inline when delegation is not useful or permitted. Apply the same choice to worker children. Launch independent jobs together in the background. Keep writes disjoint. After local work ends, yield. One optional host check may wait for each assigned ready marker without reading the body. Do not poll or run a watcher agent. A worker may use foreground children one level deep. Give each launch a unique name and log start and stop in `artifacts/sub-agents-log.txt`. Truncate that log only on the first launch and show the user its `tail -f` command once.

## Prompt shape

```text
Read .agents/skills/dev-workon/briefs/common.md then the assigned role brief.
name: <unique name>
role: <role>   side: positive | negative   pipeline: verify-plan | review   focus: <items>
assigned file: <path>   slice dir: <path>
log: <activity>/artifacts/sub-agents-log.txt
conventions: <path>
notes: <path>
inputs: <paths this role may read>
```

Use side, pipeline and focus only for critics and synthesizers as applicable. Give the optional activity worker-guidance path to workers when present. Give conventions when needed and always to a worker or collator; only those two get notes. Pass explicit write paths, commands, and artifact/source inputs for non-command checks where needed. Milestone worker inputs are the milestone's allowed files. Paste evidence or scoped excerpts only when a particular role calls for them. Avoid journal, memory and transcripts.

## Plan packet

Before critics launch, assemble the relevant summaries and selected units into the pipeline's `packet.md` with redirected output. Include DC history only when in scope. Pass the packet path to critics and the synthesizer. A rerun overwrites its own packet and stale assigned outputs. Keep other pipeline artifacts until explicit cleanup.
