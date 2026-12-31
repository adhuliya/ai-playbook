# source this file
export GOOSE_PROVIDER="ollama"
export GOOSE_MODEL="gemma4-26b-100k"

# GOOSE_CONTEXT_LIMIT=102400: Tells Goose when to trigger auto-compaction/summarization before Ollama silently truncates the oldest system prompt or tool definitions (which breaks tool-calling reliability).
export GOOSE_CONTEXT_LIMIT=102400
export GOOSE_MAX_TURNS=40
