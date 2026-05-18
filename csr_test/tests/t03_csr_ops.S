.option norvc
.section .text
.globl _start

_start:
    csrw mscratch, zero
    csrr t0, mscratch
    bnez t0, fail1

    li   t1, 0x0f
    csrs mscratch, t1
    csrr t2, mscratch
    li   t3, 0x0f
    bne  t2, t3, fail2

    li   t1, 0x03
    csrc mscratch, t1
    csrr t2, mscratch
    li   t3, 0x0c
    bne  t2, t3, fail3

    csrwi mscratch, 31
    csrr  t2, mscratch
    li    t3, 31
    bne   t2, t3, fail4

    csrci mscratch, 1
    csrr  t2, mscratch
    li    t3, 30
    bne   t2, t3, fail5

pass:
    li x31, 1
1:  j 1b
fail1:
    li x31, 0xE1
1:  j 1b
fail2:
    li x31, 0xE2
1:  j 1b
fail3:
    li x31, 0xE3
1:  j 1b
fail4:
    li x31, 0xE4
1:  j 1b
fail5:
    li x31, 0xE5
1:  j 1b
