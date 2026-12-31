#!/usr/bin/env python3
"""Count words and estimate the workon instruction load."""

import argparse
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2] / ".agents/skills/dev-workon"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "files", nargs="*",
        help="one command route's files, relative to the skill (kernel included automatically)",
    )
    parser.add_argument("--all", action="store_true", help="total all skill Markdown and scripts")
    args = parser.parse_args()
    if args.all and args.files:
        parser.error("--all cannot be combined with a command route")
    kernel = "SKILL.md"

    def measure(name):
        path = ROOT / name
        if not path.is_file():
            parser.error(f"file not found: {name}")
        content = path.read_bytes()
        return len(content.decode("utf-8").split()), (len(content) + 3) // 4

    kernel_words, kernel_tokens = measure(kernel)
    print(f"{kernel_words:5} words  {kernel_tokens:5} est. tokens  {kernel}")
    if args.all:
        paths = sorted(
            path for path in ROOT.rglob("*")
            if path.is_file() and path.suffix in {".md", ".py", ".sh"}
        )
        sizes = [measure(path.relative_to(ROOT)) for path in paths]
        print(f"{sum(words for words, _ in sizes):5} words  "
              f"{sum(tokens for _, tokens in sizes):5} est. tokens  "
              f"whole skill ({len(paths)} files, kernel included)")
    elif args.files:
        total = kernel_tokens
        for name in dict.fromkeys(args.files):
            if name == kernel:
                continue
            words, tokens = measure(name)
            total += tokens
            print(f"{words:5} words  {tokens:5} est. tokens  {name}")
        print(f"{total:18} est. tokens  route total")
    else:
        for path in sorted((ROOT / "commands").glob("*.md")):
            name = path.relative_to(ROOT).as_posix()
            words, tokens = measure(name)
            print(f"{words:5} words  {tokens:5} est. tokens  {name}  (with kernel: {tokens + kernel_tokens})")

    print("Estimates use UTF-8 bytes ÷ 4, rounded up per file.")


if __name__ == "__main__":
    main()
