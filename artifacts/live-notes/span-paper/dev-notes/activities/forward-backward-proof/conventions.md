# Conventions

## CONV1: LaTeX macros and environments
- Prefix new LaTeX macros with `fb`.
- Environments `fblemma`, `fbcor`, `fbremark` live in `resources/myarticle.sty`.

## Setup, build, test and install notes

- Build: `make` in repo root (a hook compiles `main.pdf` on `.tex` edits); `touch main.tex` if stale; log `main.log`.
