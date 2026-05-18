.option norvc
.section .text
.globl _start

_start:
    li   t0, 0x55aa55aa
    csrw mscratch, t0
    csrr t1, mscratch
    bne  t1, t0, fail1

    li   t2, 0x0000000f
    csrw mscratch, t2
    csrr t3, mscratch
    addi t4, t3, 1
    li   t5, 0x00000010
    bne  t4, t5, fail2

pass:
    li   x31, 1
1:  j    1b

fail1:
    li   x31, 0xE1
1:  j    1b

fail2:
    li   x31, 0xE2
1:  j    1b
