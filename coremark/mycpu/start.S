    .section .text.init
    .globl _start

_start:
    li sp, 0x80140000

    la a0, __bss_start
    la a1, __bss_end
.Lclear_bss:
    bgeu a0, a1, .Lcall_main
    sw zero, 0(a0)
    addi a0, a0, 4
    j .Lclear_bss

.Lcall_main:
    call main

    beqz a0, .Lpass
    li gp, 2
    j .Lexit

.Lpass:
    li gp, 1

.Lexit:
    li a7, 93
    ecall

.Lhang:
    j .Lhang
