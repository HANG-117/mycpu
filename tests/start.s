.section .text.init
    .global _start

_start:
    # 初始化堆栈指针 (Stack Pointer)
    # 假设你的 DRAM 分配在 0x80100000 ~ 0x8013FFFF
    li sp, 0x80140000
    
    # 初始化 gp 寄存器 (作为测试状态指示，0代表运行中)
    li gp, 0

    # 跳转到 C 语言的 main 函数
    call main

    # 如果 main 函数意外返回，死循环停机
inf_loop:
    j inf_loop