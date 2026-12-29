# REF3: Meta Muse Glimmer 1.5 deployment and DFlash2 docs

- source: https://dev.meta.ai/docs/muse-glimmer/deploy
- source: https://dev.meta.ai/docs/muse-glimmer/spec-decode
- source: https://dev.meta.ai/docs/muse-glimmer/settings
- establishes: Meta lists Muse Inference as a fast-start option on Mac and llama.cpp as a local CPU/GPU laptop option; Muse Inference requires Apple silicon/macOS 26.2+ and serves an OpenAI-compatible API. The llama.cpp recipe uses a separate DFlash2 GGUF drafter, draft length 15, and `--jinja`. DFlash2 helps most for single requests/small batches; recommended sampling is temp 1.0, top_p 0.95, top_k 64, and `medium` reasoning for general agentic work.
