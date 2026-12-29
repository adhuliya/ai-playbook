# Conventions

## CONV1: Formats report and html only
- `learning/llvm/docs/` uses `dev-doc` formats `report` and `html` only.
- Do not scaffold or ship deck, poster, cheatsheet, docx, or latex for this activity.

## CONV2: Citations
- Cite with repo path and symbol (function, class, TableGen def, or heading).
- Quote source lines in prose when locking a claim.
- Do not cite by line number.
- Keep citations sparse: a few anchors per major section.

## CONV3: Research authority
- Prefer the pinned `llvm-project` tree and official LLVM documentation.
- Do not treat random blogs as authority for shipped claims.

## CONV4: Personal working voice
- Write as working notes to you alone while changing LLVM.
- Do not add teaching voice for peers, students, or new contributors.

## CONV5: Body font 8pt
- revised-by: RU3.4
- The combined report uses a body font of 8pt (`fontsize: 8pt` on the seed report).
- The included pass-manager chapter inherits that size. Do not give it a separate body size.
- Keep Fira Sans for prose and Fira Mono for code.

## CONV6: Table inline code stays in its line
- revised-by: RU3.4
- Inline code in a table cell must not paint over the line above.
- Do not use a vertical outset that draws outside the line box.
- The shared report style applies this to every chapter in the PDF, including the pass-manager chapter.

## Setup, build, test and install notes

- Repo root: `/Users/anshumandhuliya/mydata/book-on-llvm`
- Pin: `learning/llvm/llvm-project` @ `7a3b1d5c172a53b8d4167407290f1634b520c060`
- Scaffold (once):  
  `.agents/skills/dev-doc/scripts/scaffold.sh /Users/anshumandhuliya/mydata/book-on-llvm/docs --formats=report,html`
- After scaffold, follow `learning/llvm/docs/BUILD.md` for build and preview.
- Expected smoke: from `learning/llvm/docs/`, run the report build and HTML preview entry named in `BUILD.md`.
- Activity research packs: `.dev-notes/activities/seed-draft/artifacts/`
- Do not install toolchain into the system unless you ask; use local/PATH overrides per `dev-doc` install notes when needed.
