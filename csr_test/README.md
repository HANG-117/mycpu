# csr_test

This directory is self-contained and does not touch the original tests or Makefile.

## Requirements

You do not need Verilator. Use your existing Vivado/xsim or board flow.
You only need a RISC-V GCC toolchain to generate `.hex` files.

Default toolchain prefix:

```bash
riscv64-unknown-elf-
```

## Build

```bash
cd csr_test
make
```

Outputs:

```text
out/t01_mscratch_rw.hex
out/t02_csr_bypass.hex
out/t03_csr_ops.hex
out/t04_ecall_mret.hex
out/t05_illegal_csr.hex
```

Build one test:

```bash
make one TEST=t01_mscratch_rw
```

If your toolchain prefix differs:

```bash
make CROSS=riscv32-unknown-elf-
```

## How to run

Use the same way you already load program hex into IROM.
Do not change the original tests directory.
Copy one generated `out/*.hex` into your existing IROM init path, or point the simulation memory init to that file.

## Pass/fail rule

Each test ends in an infinite loop.
Check register x31:

```text
x31 = 0x00000001  PASS
x31 = 0x000000E1  FAIL1
x31 = 0x000000E2  FAIL2
```

Run order:

```text
1. t01_mscratch_rw
2. t02_csr_bypass
3. t03_csr_ops
4. t04_ecall_mret
5. t05_illegal_csr
```
