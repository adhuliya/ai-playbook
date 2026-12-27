---
name: dev-seed
description: >-
  Create or refresh .dev-notes/seed-prompt.md as a self-contained handoff for
  recreating a project from scratch. Use when asked for a seed prompt, rebuild
  DNA, recreate-from-scratch instructions, or dev-seed.
disable-model-invocation: true
---

# dev-seed

Create or refresh `.dev-notes/seed-prompt.md` in the target git repo root. The
user can paste that file alone into a fresh agent session; the rebuilder has no
original repo, links, files or conversation. Inline every fact and contract
needed for the agreed rebuild scope. Source paths may name files to create, but
must not substitute for their contents. Define any required external setup from
zero; do not assume access to the old remote, sync or playbook.

Only create or update the seed (and its parent directory if missing), unless
the user asks for more. Do not edit playbook hub copies when working in a target
repo. Do not automatically refresh after routine commits.

## Explore

1. Establish what recreation means and its scope. If unclear, ask whether the
   goal is a minimal bootstrappable skeleton, full feature parity, or another
   scope. Do not silently omit distinguishing behavior to meet a size target.
2. Inspect the live tree, entrypoints, implementation, tests and build/run
   commands. Read README, agent assets, `.dev-notes/definition.md` and relevant
   dev-guides when present; they are optional inputs, not dependencies. Resolve
   discrepancies against the live tree and do not invent policies or features.
3. **Discover what makes this system distinctive.** Trace its purpose and
   distinguishing user-visible features to the core components, invariants,
   interfaces and flows that enable them. Use implementation and tests as
   evidence; distinguish verified behavior from intent or uncertainty. Capture
   the features and enabling core in the seed at the level needed to rebuild
   them, with observable examples and checks. If the requested scope excludes a
   distinguishing feature, say so explicitly; ask when intent is unclear.
4. For complex systems, encourage focused subagents where available and
   permitted: assign bounded areas such as distinctive features, enabling core,
   integrations, or build and tests. Request concise evidence with paths,
   behavior, dependencies and uncertainties; verify and synthesize their
   findings. Otherwise perform the same exploration inline.

## Write

Follow [template.md](template.md), retaining each applicable section and marking
N/A sections briefly. The seed should state the goal and audience, scope and
non-goals, stack, meaningful layout and path roles, distinctive features and
core, testable behavior and integration contracts, build/test/run commands,
ordered bootstrap deliverables, and verification with expected results. Include
agent asset directories and overlay precedence when relevant. Mark generated
paths and real environment assumptions. Use precise failure and conflict
behavior; avoid invented capabilities, narrative history and unnecessary pins.

Aim for 80–200 lines, using concise trees and contracts. Completeness for the
agreed scope takes precedence: exceed the target when necessary and report why.
If available evidence cannot support a complete self-contained specification,
identify the missing information and ask the user rather than imply completeness.
Do not put dates in the seed.

## Verify and report

Perform a **thought review**: imagine the seed is the only message in an empty
workspace. Check that its scope, distinctive features, enabling core, contracts,
bootstrap order and verification are self-contained and consistent. Fix missing
content; do not add a dependency on the old project. Check that the documented
commands and expected results are supported by evidence; flag anything unverified.

A thought review is not a clean-room rebuild. Run an actual clean-room rebuild
only when requested or otherwise appropriate and authorized; report whether it
was performed and its result. Summarize changes, scope, size exceptions and any
remaining uncertainty. After material bootstrap changes, suggest a refresh when
appropriate; do not auto-run this skill.
