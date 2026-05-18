.option norvc
.option norelax
.section .text
.globl _start

_start:
    la   t0, trap_entry
    csrw mtvec, t0
    li   s0, 0
    ecall
    li   t1, 1
    bne  s0, t1, fail1

pass:
    li   x31, 1
1:  j    1b

trap_entry:
    csrr t0, mcause
    li   t1, 11
    bne  t0, t1, fail2

    csrr t0, mepc
    addi t0, t0, 4
    csrw mepc, t0

    li   s0, 1
    mret

fail1:
    li   x31, 0xE1
1:  j    1b
fail2:
    li   x31, 0xE2
1:  j    1b
