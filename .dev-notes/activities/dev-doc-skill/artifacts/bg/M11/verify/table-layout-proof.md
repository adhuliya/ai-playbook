# table-layout-proof-40

- result: pass
- case: table-layout-proof-40: pass
- pdf: `.dev-notes/activities/dev-doc-skill/artifacts/bg/M11/verify/table-layout-proof-40.pdf`
- source: `table-layout-proof-40.md` (same folder)
- size: 40217
- pages: 1 (A4) — see `pdfinfo.txt`
- extract: `table-layout-proof-40.layout.txt` (`pdftotext -layout`)
- theme: `templates/style-overrides.typ` via `pandoc-before.typ` + `pandoc-page.typ`
- rewrite: Pandoc equal-% column splits → `(auto,) * N` (`_table-equal-split`)
- break: cell + inline `raw` insert `sym.zws` on `[A-Za-z0-9./_-]{20,}` (covers 40+)
- tokens (≥40): `riscv_platform_init_early_boot_stage_handler` (44), `plic_claim_complete_and_rearm_hart0_helper` (42), `very_long_c_identifier_token_over_forty_chars` (45), `sv39_map_page_with_asid_flags_and_prot_bits` (43), `netdev_register_queue_napi_poll_callback_fn` (43), `kernel_entry_trampoline_riscv64_smode_init` (42), paths 46–47
- short cells stay compact: `path_join`, `ok`, `Short`, `x`
- columns: Markdown pipe table (auto after rewrite) + Typst `#table(columns: (auto, 1.2fr, 2fr), …)`
- sample fixture: `templates/report.md` `{tbl:layout}` + `{=typst}` fr table; synced by `compile.sh report`
- harness: `cd .agents/skills/dev-doc && ./scripts/verify.sh m11` (also in `all`)
- checks: `table-column-auto-rewrite`; `table-layout-proof-40-source`; `table-layout-proof-40`
- note: layout extract shows in-cell wrap via ZWSP; Role/Id stay narrower than Callback/Symbol; no page spill
