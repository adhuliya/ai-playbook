# Muse Glimmer runtime comparison

## Local measurements

Machine: Apple M4 Pro, 48 GB unified memory, macOS 27.2.1. The target remains one or two 64K sessions.

| Runtime | Local status | Configuration / result |
|---|---|---|
| llama.cpp | Installed and working | `llama-server` 1.2.0 (build 13368), Muse Q4_K GGUF (~15 GB) plus DFlash2 drafter (~1.8 GB), no vision projector, q8_0 KV, one 64K slot. The completed code request took 21.76 s for 169 prompt and 367 completion tokens (16.86 completion tokens/s); post-load server RSS was 17.2 GiB. Two simultaneous 64K requests were previously verified. |
| Ollama | Client 0.40.22 installed; user chose not to use it for Muse | A temporary server inventory found only two Gemma models. A local GGUF import into an isolated temporary store succeeded, but the first OpenAI-compatible measurement request returned HTTP 400; the temporary store/server were removed. No Ollama result is used for the recommendation. The registry lists a separate Muse Glimmer 1.5 tag at about 19 GB with tool calling and 1M context. |
| Meta Muse Inference | Not installed | Current docs support Apple silicon on macOS 26.2 or later; this Mac qualifies. It serves an OpenAI-compatible API and supports context/concurrency options. No model export was downloaded, so there is no local timing or memory measurement. |

The repeatable request is in `measure-muse-runtime.py`. With a server running, use `python3 playbook/scripts/measure-muse-runtime.py --base-url http://127.0.0.1:8080/v1 --model muse-glimmer-1.5`. Use `--reasoning-effort none` for servers that reject that OpenAI-compatible field. The measured result is a single run, not a throughput benchmark; RSS is a post-load snapshot, not a peak.

## Recommendation

Keep llama.cpp as the current runtime. It is installed, text-only settings omit the vision projector, DFlash2 is configured, the local Goose/Codex path is verified, and two 64K requests have succeeded concurrently. Muse Inference is a documented alternative if the user later wants to try a fresh platform-specific install; its upstream docs describe it as the fastest start on Mac and support DFlash2 when the export includes a drafter.

Sources: [Ollama Muse Glimmer 1.5](https://ollama.com/library/muse-glimmer-1.5), [Meta run inference](https://dev.meta.ai/docs/muse-glimmer/deploy), [Meta Muse Inference](https://dev.meta.ai/docs/muse-glimmer/muse-inference), [Meta GGUF getting started](https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B/blob/main/GETTING_STARTED.md).
