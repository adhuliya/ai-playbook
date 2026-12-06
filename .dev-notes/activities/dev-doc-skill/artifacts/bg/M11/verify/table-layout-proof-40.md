---
title: Table layout proof 40
author: m11-table-fixture
papersize: a4
fontsize: 8pt
mainfont: Fira Sans
codefont: Fira Mono
margin:
  x: 2cm
  y: 2cm
---

# Layout stress 40

Mixed short and long columns with C-like identifiers (40+ chars) that must wrap or break in-cell. Sparse Role/Id columns must stay narrow.

| Role | Callback | Path |
|---|---|---|
| Boot | `riscv_platform_init_early_boot_stage_handler` | Short |
| IRQ | `plic_claim_complete_and_rearm_hart0_helper` | `drivers/irq/plic_claim_complete_helpers_path.c` |
| DMA | path_join | `very_long_c_identifier_token_over_forty_chars` |
| MMU | `sv39_map_page_with_asid_flags_and_prot_bits` | `arch/riscv/mm/sv39_page_table_walk_helper_fns.c` |
| Net | ok | `netdev_register_queue_napi_poll_callback_fn` |

: Stress table for 40+ wrap and column allocation

```{=typst}
#table(
  columns: (auto, 1.2fr, 2fr),
  stroke: 0.45pt + luma(180),
  inset: 6pt,
  [*Id*], [*Symbol*], [*Notes*],
  [A], [`kernel_entry_trampoline_riscv64_smode_init`], [short],
  [B], [x], [`filesystem_path_with_very_long_component_name.c`],
  [C], [`interrupt_vector_table_install_hook_entry`], [`ok`],
)
```

# Peer section

Second H1 peer keeps outline hierarchy intact for this fixture.
