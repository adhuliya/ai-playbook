# `pause-work`

Mode: any.

Reads: policy/contracts.md

Applies to the **current focus track only** (`doc.md` if mode is `topic-doc`,
`tutor.md` if `tutor-me`). The other track stays as-is.

1. Checkpoint the current track file (and `learning.md` if shared fields
   changed).
2. Set that track's `status` to `Paused`.
3. Append a dated journal entry naming the track + Resume Hint.
4. Present a short summary. Switching mode while one track is Paused is allowed.
   Tutor sessions stay blocked on a Paused tutor track until `resume-work`.
