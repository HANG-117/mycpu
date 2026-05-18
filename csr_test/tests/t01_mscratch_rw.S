.option norvc
.section .text
.globl _start

_start:
    li   t0, 0x12345678
    csrw mscratch, t0
    csrr t1, mscratch
    bne  t0, t1, fail

pass:
    li   x31, 1
1:  j    1b

fail:
    li   x31, 0xE1
1:  j    1b
