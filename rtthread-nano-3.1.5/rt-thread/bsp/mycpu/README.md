# MyCPU RT-Thread Nano BSP

This BSP targets the current MyCPU RV32IM_Zicsr core in machine mode.

- IROM: `0x80000000` to `0x8000ffff`, 64 KiB.
- DRAM: `0x80100000` to `0x8013ffff`, 256 KiB.
- CLINT: MSIP `0x02000000`, MTIMECMP `0x02004000`, MTIME `0x0200bff8`.
- Board MMIO smoke outputs: SEG `0x80200020`, LED `0x80200040`.

The first port keeps UART, console, device framework, FinSH, MMU and SMP off.
The smoke app creates two dynamic threads and exercises timer tick, context
switching, heap allocation, semaphore and mailbox paths.
