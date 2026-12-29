### Ollama settings

## Restart the Ollama app (or brew services restart ollama) after running these.

# OLLAMA_FLASH_ATTENTION=1 & OLLAMA_KV_CACHE_TYPE=q8_0: Mandatory for fitting a 100K context window cleanly alongside the 16 GB weights without swapping. If q8_0 ever approaches 28 GB under heavy tool payloads, drop it to q4_0.
launchctl setenv OLLAMA_FLASH_ATTENTION 1
launchctl setenv OLLAMA_KV_CACHE_TYPE q8_0

# OLLAMA_NUM_PARALLEL=1: Prevents Ollama from multiplying the KV cache buffer for concurrent slots (which would immediately double your context memory footprint).
launchctl setenv OLLAMA_MAX_LOADED_MODELS 1
launchctl setenv OLLAMA_NUM_PARALLEL 1

# OLLAMA_KEEP_ALIVE=20m: Keeps the 16 GB model warm in RAM between Goose tasks so you don't pay reload latency.
launchctl setenv OLLAMA_KEEP_ALIVE 20m
