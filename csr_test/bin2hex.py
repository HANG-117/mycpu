#!/usr/bin/env python3
import sys
from pathlib import Path

if len(sys.argv) != 3:
    print("usage: python3 bin2hex.py input.bin output.hex")
    sys.exit(1)

src = Path(sys.argv[1])
dst = Path(sys.argv[2])
data = bytearray(src.read_bytes())
while len(data) % 4:
    data.append(0)

with dst.open("w", newline="\n") as f:
    for i in range(0, len(data), 4):
        word = int.from_bytes(data[i:i+4], "little")
        f.write(f"{word:08x}\n")
