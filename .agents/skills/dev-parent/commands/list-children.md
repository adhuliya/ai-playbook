# `list-children`

Pass the parent version gate. Read child names and paths only from `.gitmodules` using `git config -f .gitmodules --get-regexp '^submodule\..*\.path$'`; if `.gitmodules` is absent, report that the parent has no children. Show each path, its initialized state, and the commit from `git submodule status`. In an aggregate, identify each initialized child as an exclusive parent only after reading its valid v1 `playbook/parent/PARENT.md`.
