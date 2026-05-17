.option norvc
.option norelax
.section .text
.globl _start

_start:
    la   t0, trap_entry
    csrw mtvec, t0

    # csrr t0, 0x7c0; should trap as illegal CSR in the round1 CSR file.
    .word 0x7c0022f3

    j fail1

trap_entry:
    csrr t0, mcause
    li   t1, 2
    bne  t0, t1, fail2

    csrr t0, mepc
    addi t0, t0, 4
    csrw mepc, t0
    mret

pass:
    li x31, 1
1:  j 1b
fail1:
    li x31, 0xE1
1:  j 1b
fail2:
    li x31, 0xE2
1:  j 1b
