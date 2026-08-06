#!/usr/bin/env python3
"""Convert one-word-per-line 32-bit hex images to Vivado COE files."""

from __future__ import annotations

import argparse
from pathlib import Path
import re
import sys


HEX_RE = re.compile(r"^[0-9a-fA-F]{1,8}$")


def read_hex_words(path: Path) -> list[str]:
    words: list[str] = []
    for line_no, raw in enumerate(path.read_text(encoding="ascii").splitlines(), 1):
        text = raw.strip()
        if not text or text.startswith("#") or text.startswith("//"):
            continue
        if not HEX_RE.fullmatch(text):
            raise ValueError(f"{path}:{line_no}: expected 1..8 hex digits, got {text!r}")
        words.append(f"{int(text, 16):08x}")
    return words


def write_coe(path: Path, words: list[str]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="ascii", newline="\n") as out:
        out.write("memory_initialization_radix=16;\n")
        out.write("memory_initialization_vector=\n")
        for index, word in enumerate(words):
            suffix = ";" if index == len(words) - 1 else ","
            out.write(f"{word}{suffix}\n")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input_hex", type=Path)
    parser.add_argument("output_coe", type=Path)
    parser.add_argument("--depth", type=int, required=True)
    args = parser.parse_args()

    if args.depth <= 0:
        parser.error("--depth must be positive")

    words = read_hex_words(args.input_hex)
    used = len(words)
    if used > args.depth:
        print(
            f"error: {args.input_hex} uses {used} words, exceeds depth {args.depth}",
            file=sys.stderr,
        )
        return 1

    padded = words + ["00000000"] * (args.depth - used)
    write_coe(args.output_coe, padded)
    print(f"{args.output_coe}: used {used}/{args.depth} words")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
