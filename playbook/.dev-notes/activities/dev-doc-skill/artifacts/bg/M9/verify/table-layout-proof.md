---
title: Table layout proof
author: m9-verify
papersize: a4
fontsize: 8pt
mainfont: Fira Sans
codefont: Fira Mono
margin:
  x: 2cm
  y: 2cm
---

# Layout stress

Mixed short and long columns with C-like identifiers (20+ chars) that must wrap or break in-cell.

| Role | Callback | Path |
|---|---|---|
| Boot | `riscv_platform_init_early_boot_stage` | Short |
| IRQ | `plic_claim_complete_hart0_helper` | `drivers/irq/plic_claim_complete_helpers.c` |
| DMA | path_join | `very_long_c_identifier_token_over_twenty` |
| MMU | `sv39_map_page_with_asid_and_flags` | `arch/riscv/mm/sv39_page_table_walk_helpers.c` |
| Net | ok | `netdev_register_queue_napi_poll_callback` |

: Stress table for wrap and column allocation

```{=typst}
#table(
  columns: (auto, 1.2fr, 2fr),
  stroke: 0.45pt + luma(180),
  inset: 6pt,
  [*Id*], [*Symbol*], [*Notes*],
  [A], [`kernel_entry_trampoline_riscv64`], [short],
  [B], [x], [`filesystem_path_with_very_long_component_name.c`],
  [C], [`interrupt_vector_table_install_hook`], [`ok`],
)
```

# Peer section

Second H1 peer keeps outline hierarchy intact for this fixture.
