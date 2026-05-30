.section .text.init
    .global _start

_start:
    # 初始化堆栈指针 (Stack Pointer)
    # DRAM 分配在 0x80100000 ~ 0x8013FFFF
    li sp, 0x80140000
    
    # 初始化 gp 寄存器 (作为测试状态指示，0代表运行中)
    li gp, 0

    # 清零 .bss 段
    la a0, __bss_start
    la a2, __bss_size
    beq a2, zero, .L_call_main

.L_clear_bss_loop:
    sw zero, 0(a0)
    addi a0, a0, 4
    addi a2, a2, -4
    bgtz a2, .L_clear_bss_loop

.L_call_main:
    # 跳转到 C 语言的 main 函数
    call main

    # 如果 main 函数意外返回，死循环停机
inf_loop:
    j inf_loop
