# Editing workon

`SKILL.md` is the resident kernel. Keep shared stops, keyword dispatch, the version gate, and the reply contract there. Put branch instructions in their card or in a file opened at that step. Use a **bold name** for an existing policy and resolve its owner through `index.md`. Read the relevant heading rather than an entire supporting document when possible.

Aim for fewer than 500 words per command card and well below 4,000 tokens on a normal turn, counting instructions loaded along that route. Count the kernel with one command and its actual branch dependencies using `python3 scripts/measure-workon.py commands/<keyword>.md [<dependency> ...]` from the repo. Use the word counts to review long cards.

Use `python3 scripts/measure-workon.py --all` for the on-disk total. Keep gate prerequisites in the applicable cards and use `activity.md`'s `Next:` for routine help and resume.

Preserve gates, steps, paths, readiness markers, critic role semantics and report fields, and output fields when compressing. The milestone pipeline has no critics. The plan review uses `pipeline: verify-plan` under `agent-review`. `start-review` launches no critics. Parent and sub-agent read paths stay distinct.

Keep the version in the kernel and activity shape aligned. Update creation, import, and migration paths together when changing the record format. Only the explicit migration branch of `fix-activity` may load migration instructions. Keep unsupported versions intact.

Before finishing, check referenced paths, dispatch aliases, help, and the instruction load for changed routes.

For protected `.agents` writes in Codex, request an approved permission change or use a custom profile extending `:workspace` with an explicit `.agents` write rule; keep `.git` read-only. [Codex permissions](https://developers.openai.com/codex/permissions) describes beta profiles. Scripts inherit sandbox limits; approved escalation changes permissions.
