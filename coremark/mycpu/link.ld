OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY
{
    irom (rx)  : ORIGIN = 0x80000000, LENGTH = 16K
    dram (rwx) : ORIGIN = 0x80100000, LENGTH = 256K
}

SECTIONS
{
    . = ORIGIN(irom);

    .text : {
        KEEP(*(.text.init))
        *(.text*)
    } > irom

    . = ORIGIN(dram);

    .rodata : {
        *(.rodata*)
        *(.srodata*)
    } > dram

    .data : {
        *(.data*)
        *(.sdata*)
    } > dram

    .bss (NOLOAD) : {
        __bss_start = .;
        *(.bss*)
        *(.sbss*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > dram

    __stack_top = ORIGIN(dram) + LENGTH(dram);
}
