#!/usr/bin/env python3
"""Convert one 32-bit-word hex file to a Vivado COE initialization file."""

import argparse
from pathlib import Path


def read_words(path: Path) -> list[str]:
    words: list[str] = []
    for line_no, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        text = raw.split("#", 1)[0].split("//", 1)[0].strip()
        if not text:
            continue
        text = text.rstrip(",;").strip()
        if text.lower().startswith("0x"):
            text = text[2:]
        if len(text) > 8:
            raise SystemExit(f"{path}:{line_no}: word is wider than 32 bits: {raw}")
        try:
            value = int(text, 16)
        except ValueError as exc:
            raise SystemExit(f"{path}:{line_no}: invalid hex word: {raw}") from exc
        words.append(f"{value:08x}")
    return words


def write_coe(path: Path, words: list[str]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="\n") as fp:
        fp.write("memory_initialization_radix=16;\n")
        fp.write("memory_initialization_vector=\n")
        for index, word in enumerate(words):
            fp.write(word)
            fp.write(";\n" if index == len(words) - 1 else ",\n")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--depth", type=int, required=True)
    parser.add_argument("--width", type=int, default=32)
    parser.add_argument("--pad", default="00000000")
    args = parser.parse_args()

    if args.width != 32:
        raise SystemExit("Only 32-bit word COE output is supported")
    if args.depth <= 0:
        raise SystemExit("--depth must be positive")

    words = read_words(args.input)
    if len(words) > args.depth:
        raise SystemExit(
            f"{args.input} has {len(words)} words, exceeds COE depth {args.depth}"
        )

    pad = args.pad.lower().removeprefix("0x")
    if len(pad) > 8:
        raise SystemExit("--pad is wider than 32 bits")
    pad = f"{int(pad, 16):08x}"

    padded_words = words + [pad] * (args.depth - len(words))
    write_coe(args.output, padded_words)
    print(f"{args.output}: wrote {len(padded_words)} words, used {len(words)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
