# Notes by User

- Use Ollama with Goose today; existing scripts are in `configs/`.
- Replace the current Gemma model with Muse Glimmer 1.5 30B and tune for text, code, and tooling only, with no image/video/audio tasks.
- Target 64K local context and comfortable use of two or three local agents.
- Compare alternatives to Ollama for the best local Muse setup.
- Create sandboxing recipes and consider installing SandVault 2 on this Mac.
- Start with a quick llama.cpp + Goose + sandbox setup; compare runtimes after it is usable.
- Run Goose with all permissions inside the sandbox.
- Two local agent slots are sufficient for now; defer three-slot validation.
- Add a script to manage llama-server start, restart, basic configuration, and stop.
- Make `sv2`/Goose usable from a host project folder; stage prompt files such as `test32K.txt` into the SandVault workspace so `goose run -i` can read them.
- Let Codex delegate self-contained small tasks to Goose/Muse for searching, running long tools, research, and summarizing.
- Prefer the simple Codex custom-agent plus helper approach; avoid a separate MCP service.
- Stage a temporary project copy in SandVault and clean it up after a run; leave the host project in place.
- Decide which bulky folders to exclude from the staged copy without losing Git history or needed build binaries; consider whether read-only access to the original is practical.
- Keep copy rules simple; avoid size-based Git thresholds and shallow-clone logic.
- Superseding direction: drop SandVault entirely and use the existing `artifacts/agent-box` script as the basis for a simpler configurable box. Allow custom read-only and read-write locations, configure Goose and Codex for common non-system-changing commands without repeated approval, and add a simple Docker Desktop test for projects that need containers. Do not stage project copies; invoke Goose in the current project folder. Preserve this earlier note as history only.
- Access defaults: broad reads with sensitive-path exclusions and project-scoped writes; offer command-line controls to restrict or extend each scope. Start Docker with a somewhat permissive useful baseline and tighten it as needed.
- Runtime choice: do not use Ollama for Muse; use llama.cpp. Leave SandVault removal to the user and provide safe cleanup guidance.
