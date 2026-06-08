    .text
    .globl _start
_start:
    # x5 = 0x80200000
    lui  x5, 0x80200
    
    # 写 LED (0x80200040) — 亮低4位
    addi x5, x5, 0x040
    li   x6, 0x0000000F
    sw   x6, 0(x5)
    
    # 写 SEG (0x80200020) — 显示 0x12345678
    lui  x5, 0x80200
    addi x5, x5, 0x020
    li   x6, 0x12345678
    sw   x6, 0(x5)
    
    # 无限循环
loop:
    j loop
