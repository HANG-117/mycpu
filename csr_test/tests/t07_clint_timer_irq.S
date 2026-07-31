.option norvc
.option norelax
.section .text
.globl _start

.equ CLINT_MTIMECMP, 0x02004000
.equ CLINT_MTIME,    0x0200BFF8

_start:
    la   t0, trap_entry
    csrw mtvec, t0

    # Clear mtime to 0. This test assumes clint_timer allows writing mtime.
    li   t0, CLINT_MTIME
    sw   zero, 0(t0)
    sw   zero, 4(t0)

    # Program mtimecmp = 20.
    # RV32 safe sequence: high=-1, low=value, high=0.
    li   t0, CLINT_MTIMECMP
    li   t1, -1
    sw   t1, 4(t0)
    li   t1, 20
    sw   t1, 0(t0)
    sw   zero, 4(t0)

    # Enable machine timer interrupt: mie.MTIE = bit 7.
    li   t0, 0x80
    csrw mie, t0

    # Enable global machine interrupt: mstatus.MIE = bit 3.
    li   t0, 0x8
    csrw mstatus, t0

wait_irq:
    # x31 is reserved as the structured test signature register.
    li   t5, 2000
wait_loop:
    bnez s0, pass
    addi t5, t5, -1
    bnez t5, wait_loop
    j fail1

trap_entry:
    csrr t0, mcause
    li   t1, 0x80000007       # machine timer interrupt
    bne  t0, t1, fail2

    # Clear timer interrupt by setting mtimecmp far in the future.
    li   t0, CLINT_MTIMECMP
    li   t1, -1
    sw   t1, 4(t0)
    sw   t1, 0(t0)

    # Also disable MTIE to avoid repeated timer traps in this simple test.
    li   t0, 0x80
    csrc mie, t0

    li   s0, 1
    mret

pass:
    li x31, 1
1:
    j 1b

fail1:
    li x31, 0xE1
1:
    j 1b

fail2:
    li x31, 0xE2
1:
    j 1b
