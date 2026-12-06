---
title: Sample report
author: Doc pipeline
bibliography: refs.bib
link-citations: true
reference-section-title: References
section-numbering: "1.1"
numbersections: true
papersize: a4
fontsize: 8pt
mainfont: Fira Sans
codefont: Fira Mono
linkcolor: "#1D3A63"
margin:
  x: 2cm
  y: 2cm
---

# Introduction {#sec:introduction}

This starter is Pandoc Markdown compiled through Typst.
The Typst documentation covers raw-block styling [@typstDocs].
Pandoc stays in the export path [@pandocManual].

See {fig:swatch} for the brand swatch and {tbl:tools} for the tool matrix.
See {tbl:layout} for mixed short/long columns and 40+ character names.

![Navy and saffron swatch](assets/swatch.png){#fig:swatch}

```{=typst}
#figure(
  fit-image("assets/swatch.png", width: 55%, max-height: 20%, upscale: false),
  caption: [Navy and saffron swatch (Typst figure)],
) <swatch>
```

# Data {#sec:data}

| Stage | Tool | What it keeps |
|---|---|---|
| Report | Pandoc to Typst | Page layout |
| Deck | Typst slides | Slide layout |
| Office | Pandoc | Structure |

: Tools and what they keep {#tbl:tools}

| Role | Callback | Path |
|---|---|---|
| Boot | `riscv_platform_init_early_boot_stage_handler` | Short |
| IRQ | `plic_claim_complete_and_rearm_hart0_helper` | `drivers/irq/plic_claim_complete_helpers_path.c` |
| DMA | path_join | `very_long_c_identifier_token_over_forty_chars` |
| MMU | `sv39_map_page_with_asid_flags_and_prot_bits` | `arch/riscv/mm/sv39_page_table_walk_helper_fns.c` |
| Net | ok | `netdev_register_queue_napi_poll_callback_fn` |

: Callback and path stress layout (40+ char tokens) {#tbl:layout}

```{=typst}
#figure(
  table(
    columns: (auto, 1.2fr, 2fr),
    table.header([Id], [Symbol], [Notes]),
    [A], [`kernel_entry_trampoline_riscv64_smode_init`], [short],
    [B], [x], [`filesystem_path_with_very_long_component_name.c`],
    [C], [`interrupt_vector_table_install_hook_entry`], [`ok`],
  ),
  caption: [Typst fractions: sparse Id auto; dense Symbol/Notes share fr],
) <tbl-layout-fr>
```

Unordered list (bullets):

- Report keeps page layout.
- Deck keeps slide layout.
- Office keeps structure.

Ordered list (numbers must survive in DOCX):

1. Author Markdown.
2. Compile PDF with Typst.
3. Export DOCX when asked.

## Subpoints {#sec:subpoints}

Nested detail under Data - should show as a numbered subsection.

# Code {#sec:code}

```python
def greet(name: str) -> str:
    # keep indentation in the box
    if not name:
        raise ValueError("empty name")
    return f"Hello, {name}"
```

# Diagrams {#sec:diagrams}

Office and HTML previews use PNG twins of the Typst vector diagrams (Fletcher / Chronos).

![Markdown to Typst pipeline flow](assets/flow.png){#fig:flow}

![Author edit, compile, view sequence](assets/sequence.png){#fig:sequence}

Cross-check: {fig:flow} and {fig:sequence} belong in {sec:diagrams}.

# Cross-references {#sec:xrefs}

Bibliography cites use `@key` in Markdown (see Introduction).
Office cross-refs use `{fig:…}`, `{tbl:…}`, and `{sec:…}` and resolve at DOCX export.
