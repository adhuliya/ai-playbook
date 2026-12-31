# RU2: Parent command ownership

status: closed
scope: checked M5–M7 | parent and child command ownership

state: M5–M7 remain checked. M8 moved parent/child management command ownership and repair guidance fully into `dev-parent`, while keeping activity-home selection in `dev-workon` (RU2.1).

- RU2.1 (user): Keep parent and child management commands, including `fix-parent`, exclusively in `dev-parent`; remove parent/child management commands and repair prompting from `dev-workon` — applied → M8
