.section .text.init
.global _start

_start:
    li sp, 0x80140000
    li gp, 0

    la a0, __bss_start
    la a2, __bss_size
    beq a2, zero, 2f
1:
    sw zero, 0(a0)
    addi a0, a0, 4
    addi a2, a2, -4
    bgtz a2, 1b

2:
    call main
    call coremark_validation_result
    mv t0, a0
    call coremark_elapsed_ticks

    beq t0, zero, 3f
    li gp, 1
    j 4f
3:
    li gp, 2
4:
    li a7, 93
    ecall
5:
    j 5b
