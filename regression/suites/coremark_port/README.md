# MyCPU CoreMark bare-metal port

This directory is the MyCPU adapter; CoreMark itself remains at
`cpu_tests/03_coremark/coremark-main` and is not copied or edited.

The port has three required pieces:

- `core_portme.h`: RV32 types, static memory, no OS/stdio/malloc, fixed validation seeds.
- `core_portme.c`: `mcycle` logical-tick timing and CoreMark's own validation-message latch.
- `start.S`: BSS/stack initialization and conversion of that latch to the existing `gp/a7=93`
  ECALL PASS/FAIL protocol. This is separate from `tests/start.s` because CoreMark's `main()`
  always returns zero, including error cases.

`coremark.ld` uses the existing address map (`0x80000000` IROM and `0x80100000` DRAM). Its
16 KiB/256 KiB capacities reflect `rtl/ram/IROM.sv` and `rtl/ram/BRAM.sv`; they do not change
the CPU memory map.

The default is a fixed, single-context 2 KiB validation run. `mcycle` is recorded as a logical
simulation tick with `COREMARK_TICKS_PER_SECOND=1` so CoreMark's internal minimum-duration
guard can exercise its validation path. It is not a real-time source and this adapter never
reports a CoreMark score.
