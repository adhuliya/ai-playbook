# Collate M6
- result: pass
- evidence: `rg -F -- '-Xlld' docs/report.md`: no matches (exit 1). `rg` `-Wl,` / `-Xlinker` / Per-stage major operations / spine H1s: present. `cd docs && ./scripts/build.sh report`: exit 0; `docs/report.pdf` 262480 bytes, mtime refreshed. `preview/report-browser.md` synced to `report.md`. `./scripts/serve-preview.sh` smoke: HTTP 200 on `/preview/index.html`, `/preview/report-browser.md`, `/report.pdf`
- joins: none
- next: none
