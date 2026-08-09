#!/usr/bin/env python3
"""Probe the board_uart_probe RTL through a raw TCP-to-UART endpoint."""

from __future__ import annotations

import argparse
import re
import socket
import sys
import time


STATUS_BITS = (
    (7, "CPU has written the UART"),
    (6, "CPU has written 0x8020_xxxx MMIO"),
    (5, "CPU has issued a peripheral write"),
    (4, "DRAM response has returned"),
    (3, "DRAM request has been accepted"),
    (2, "CPU has issued a DRAM request"),
    (1, "PC has moved away from 0x80000000"),
    (0, "CPU reset has been released"),
)


def receive_until_timeout(sock: socket.socket, timeout: float) -> bytes:
    deadline = time.monotonic() + timeout
    chunks: list[bytes] = []
    while time.monotonic() < deadline:
        sock.settimeout(max(0.01, deadline - time.monotonic()))
        try:
            chunk = sock.recv(4096)
        except TimeoutError:
            break
        if not chunk:
            break
        chunks.append(chunk)
        if b"[MYCPU-FPGA STATUS=" in b"".join(chunks) and b"]" in chunk:
            break
    return b"".join(chunks)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Verify a raw remote UART connection to the myCPU FPGA"
    )
    parser.add_argument("host", help="remote TCP-to-UART host")
    parser.add_argument("port", type=int, help="remote TCP-to-UART port")
    parser.add_argument("--timeout", type=float, default=2.0)
    args = parser.parse_args()

    try:
        with socket.create_connection((args.host, args.port), args.timeout) as sock:
            # ASCII ENQ is reserved by board_uart_probe and never reaches the OS.
            sock.sendall(b"\x05")
            reply = receive_until_timeout(sock, args.timeout)
    except OSError as exc:
        print(f"FAIL: cannot connect to {args.host}:{args.port}: {exc}", file=sys.stderr)
        return 2

    sys.stdout.buffer.write(reply)
    if reply and not reply.endswith(b"\n"):
        print()

    match = re.search(rb"\[MYCPU-FPGA STATUS=([0-9A-Fa-f]{2})\]", reply)
    if not match:
        print("FAIL: TCP connected, but no FPGA probe signature was received.")
        print("Check the selected remote UART port, top.xdc pin mapping, and UART settings.")
        return 1

    status = int(match.group(1), 16)
    print(f"PASS: FPGA round-trip probe succeeded; status=0x{status:02X}")
    for bit, meaning in STATUS_BITS:
        print(f"  bit{bit}={(status >> bit) & 1}: {meaning}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
