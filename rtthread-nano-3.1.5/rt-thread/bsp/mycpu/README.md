# MyCPU RT-Thread Nano BSP

This BSP targets the current MyCPU RV32IM_Zicsr core in machine mode.

- IROM: `0x80000000` to `0x8000ffff`, 64 KiB.
- DRAM: `0x80100000` to `0x8013ffff`, 256 KiB.
- CLINT: MSIP `0x02000000`, MTIMECMP `0x02004000`, MTIME `0x0200bff8`.
- Board MMIO smoke outputs: SEG `0x80200020`, LED `0x80200040`.
- CoreMark shell UART MMIO: TXDATA `0x80200060`, RXDATA `0x80200064`,
  STATUS `0x80200068`.

The default `RTTHREAD_APP=smoke` port keeps UART, console, device framework,
FinSH, MMU and SMP off.  The smoke app creates two dynamic threads and
exercises timer tick, context switching, heap allocation, semaphore and
mailbox paths.

`RTTHREAD_APP=coremark` enables a minimal UART console and MSH command table.
It builds the official CoreMark sources from `../../applications/coremark`
through BSP-local port files, without editing the upstream CoreMark files.

Useful root targets:

```sh
make rtthread_nano_run
make rtthread_coremark_build
make rtthread_coremark_shell_run
make rtthread_coremark_shell_inject_run
make rtthread_coremark_run RTTHREAD_COREMARK_ITERATIONS=10
make rtthread_coremark_coe
make rtthread_coremark_fpga_setup
make rtthread_coremark_fpga_setup_alientek
```

Run `make rtthread_coremark_shell_run` from a WSL terminal, not PowerShell.
It starts the Verilator MSH console and bridges WSL stdin to the simulated
UART; after `msh >`, type `coremark`.  The
`rtthread_coremark_shell_inject_run` target is the non-interactive regression
variant that injects the same command automatically.

The FPGA CoreMark image waits at `msh >`.  The board top connects the physical
UART directly to the CPU through the `CPU_UART_BAUD_RATE` and
`CPU_CLK_FREQ_HZ` Verilog defines.  Use `rtthread_coremark_fpga_setup` for the
official board default `9600 8N1`, or `rtthread_coremark_fpga_setup_alientek`
for the ALIENTEK K7 default `115200 8N1`, then type `coremark`.
CoreMark CRC validation passes only when the console shows both
`Correct operation validated` and `[mycpu-coremark] crc_valid=1 crc_error=0`.
The Verilator summary reports the same result as `CRC OK       : 1`.

For Spike difftest experiments with this BSP, build with
`RTTHREAD_SIM_DIFFTEST=1`.  That define compiles in a simulation-only guard
that avoids CLINT timer MMIO and asynchronous timer traps, which Spike does not
model the same way as the FPGA system.  Keep it at the default `0` for normal
simulation and all FPGA images.
