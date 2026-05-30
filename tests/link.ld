/* link.ld — 简单版本
 *
 * IROM: 4KB, 只存 .text (指令)
 * DRAM: 64KB, 存 .data / .bss
 * 约束: load 指令不读 IROM
 * 注意: .rodata 段不要使用 (编译选项消除, 或代码里不用字符串常量)
 */

OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY
{
    irom (R)  : ORIGIN = 0x80000000, LENGTH = 4K
    dram (RW) : ORIGIN = 0x80100000, LENGTH = 64K
}

SECTIONS
{
    /* IROM: 指令段 */
    . = ORIGIN(irom);

    .text : {
        *(.text.init)
        *(.text)
    } > irom

    /* DRAM: 数据段 */
    . = ORIGIN(dram);

    .rodata : {
        *(.rodata*)
        *(.srodata*)
    } > dram

    .data : {
        *(.data*)
        *(.sdata*)
    } > dram

    .bss : {
        __bss_start = .;
        *(.bss*)
        *(.sbss*)
        *(COMMON)
        __bss_end = .;
    } > dram

    __bss_size = __bss_end - __bss_start;
}
