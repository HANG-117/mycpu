OUTPUT_ARCH("riscv")
ENTRY(_start)

SECTIONS
{
    /* 1. IROM 区域 (只读代码) */
    . = 0x80000000;
    .text : {
        *(.text.init)  /* 启动汇编 */
        *(.text)       /* C 代码 */
        *(.rodata*)    /* 只读常量 */
    }

    /* 2. DRAM 区域 (读写数据) */
    /* 强制将数据段起始地址跳到 DRAM */
    . = 0x80100000;
    .data : { 
        *(.data*) 
        *(.sdata*) 
    }
    .bss : { 
        *(.bss*) 
        *(.sbss*) 
        *(COMMON) 
    }
}