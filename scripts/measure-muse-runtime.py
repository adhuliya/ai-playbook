#!/usr/bin/env python3
"""Measure one repeatable short code-generation request to a local OpenAI API."""
import argparse
import json
import os
import time
import urllib.error
import urllib.request


PROMPT = "Write a Python function count_lines(text) and one assert example. Return only code."


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base-url", default="http://127.0.0.1:8080/v1", help="OpenAI-compatible API base URL")
    parser.add_argument("--model", default="muse-glimmer-1.5", help="model name accepted by the server")
    parser.add_argument("--max-tokens", type=int, default=768)
    parser.add_argument("--timeout", type=float, default=180)
    parser.add_argument("--reasoning-effort", choices=("low", "medium", "high", "xhigh", "none"), default="medium")
    args = parser.parse_args()

    endpoint = args.base_url.rstrip("/") + "/chat/completions"
    payload = {
        "model": args.model,
        "messages": [{"role": "user", "content": PROMPT}],
        "max_tokens": args.max_tokens,
        "temperature": 1.0,
        "top_p": 0.95,
    }
    if args.reasoning_effort != "none":
        payload["reasoning_effort"] = args.reasoning_effort
    headers = {"Content-Type": "application/json"}
    api_key = os.environ.get("OPENAI_API_KEY")
    if api_key:
        headers["Authorization"] = f"Bearer {api_key}"
    request = urllib.request.Request(endpoint, data=json.dumps(payload).encode(), headers=headers)

    started = time.perf_counter()
    try:
        with urllib.request.urlopen(request, timeout=args.timeout) as response:
            result = json.load(response)
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode(errors="replace")[:500]
        parser.error(f"HTTP {exc.code}: {detail}")
    except (urllib.error.URLError, TimeoutError) as exc:
        parser.error(f"request failed: {exc}")
    elapsed = time.perf_counter() - started

    choice = result["choices"][0]
    usage = result.get("usage", {})
    completion_tokens = usage.get("completion_tokens")
    output_rate = completion_tokens / elapsed if completion_tokens is not None and elapsed else None
    print(json.dumps({
        "endpoint": endpoint,
        "model": args.model,
        "prompt": PROMPT,
        "elapsed_seconds": round(elapsed, 2),
        "prompt_tokens": usage.get("prompt_tokens"),
        "completion_tokens": completion_tokens,
        "completion_tokens_per_second": round(output_rate, 2) if output_rate else None,
        "finish_reason": choice.get("finish_reason"),
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
