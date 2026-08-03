# RT-Thread Nano Porting Notes

This note records the current MyCPU RT-Thread Nano v3.1.5 bring-up contract.

## Baseline

- Target: single-core RV32IM_Zicsr, machine mode only.
- BSP: `rtthread-nano-3.1.5/rt-thread/bsp/mycpu`.
- IROM: `0x8000_0000` to `0x8000_ffff`, 64 KiB.
- DRAM: `0x8010_0000` to `0x8013_ffff`, 256 KiB.
- CLINT: MSIP `0x0200_0000`, MTIMECMP `0x0200_4000`, MTIME `0x0200_bff8`.
- Board smoke MMIO: SEG `0x8020_0020`, LED `0x8020_0040`.
- UART console MMIO for the CoreMark shell image: TXDATA `0x8020_0060`,
  RXDATA `0x8020_0064`, STATUS `0x8020_0068`.

## Current BSP Shape

- `startup.S` initializes `sp`, `gp`, `.data`, `.bss`, `mtvec`, then calls `rtthread_startup()`.
- `trap_entry.S` saves the RT-Thread RISC-V common 32-register stack frame and reuses `rt_hw_context_switch_exit`.
- `tick.c` programs machine timer interrupts and calls `rt_tick_increase()` from the timer trap.
- `main.c` creates two heap-backed threads and exercises tick, context switch, semaphore and mailbox paths.
- The default `smoke` image keeps console, device framework, FinSH, SMP, MMU and S-mode disabled.
- The optional `coremark` image enables only minimal FinSH MSH plus a BSP UART
  console. It does not enable the device framework, full FinSH commands,
  filesystem, SMP, MMU or S-mode.

## Dual-Issue Interface Contract

The OS port and dual-issue/OOO work can proceed in parallel only while these architecture-visible rules remain stable:

- CSR behavior for `mstatus`, `mie`, `mip`, `mtvec`, `mepc`, `mcause`, `mtval`, `mcycle`, `minstret` must stay RV32 machine-mode compatible.
- `mret`, exceptions, interrupts, CSR writes, stores and MMIO accesses must retire precisely in program order.
- CLINT and board MMIO addresses must not move without updating the BSP and tests in the same change.
- IROM data-side reads must continue to return IROM contents, because RT-Thread places `.rodata` in IROM.
- The official dataset JAL patch is opt-in through `+dataset_patch_jal`; RTOS and normal bare-metal images must run without it.
- Before merging dual-issue changes, run the RT-Thread smoke image in addition to bare-metal CSR and RV32UI tests.

## Commands

```sh
make rtthread_nano_build
make rtthread_nano_run
make rtthread_nano_clean
```

`rtthread_nano_run` writes a timestamped log and summary under
`regression/reports/rtthread/`.  The target passes only when it sees the board
startup LED marker, at least four producer/consumer smoke writes, and timer
trap activity in the simulator stats.

The default CPU frequency is now `300000000` Hz to match the FPGA PLL CPU
clock.  The smoke simulation therefore defaults to a larger
`RTTHREAD_MAX_CYCLES` than the earlier 50 MHz bring-up.

## CoreMark Shell Image

The CoreMark BSP mode keeps the official CoreMark sources under
`rtthread-nano-3.1.5/rt-thread/applications/coremark` untouched.  BSP-local
files provide the RT-Thread port, command wrapper, UART console and libc
compatibility routines.

```sh
make rtthread_coremark_build
make rtthread_coremark_run RTTHREAD_COREMARK_ITERATIONS=10
make rtthread_coremark_coe
make rtthread_coremark_clean
```

- `rtthread_coremark_build` creates the FPGA image.  It boots RT-Thread,
  starts MSH, and waits for the user to type `coremark` on UART.
- `rtthread_coremark_run` builds an autorun simulation image and executes
  `coremark smoke 10` without waiting for UART input.
- `rtthread_coremark_coe` emits padded fixed-depth Vivado COE files for
  IROM depth 16384 words and DRAM depth 65536 words.  Overflow is a hard
  failure.

FPGA shell mode must compile the board top with `CPU_UART_CONSOLE` so the
single board UART is assigned to the CPU console instead of the original
`twin_controller` protocol.  The terminal setting is `9600 8N1`.

## Smoke Result

The current smoke image reaches RT-Thread startup and repeatedly writes:

- LED `0x52540001`: board initialization marker.
- LED `0xa5000001`, `0xa5000002`, ... from the producer thread.
- SEG `0x00000001`, `0x00000002`, ... from the consumer thread.

This covers heap-backed thread creation, timer tick, context switching, semaphore and mailbox paths.
