OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY
{
    irom (R)  : ORIGIN = 0x80000000, LENGTH = 16K
    dram (RW) : ORIGIN = 0x80100000, LENGTH = 256K
}

SECTIONS
{
    . = ORIGIN(irom);
    .text : {
        *(.text.init)
        *(.text)
        *(.text.*)
    } > irom

    . = ORIGIN(dram);
    .rodata : { *(.rodata*) *(.srodata*) } > dram
    .data : { *(.data*) *(.sdata*) } > dram
    .bss : {
        __bss_start = .;
        *(.bss*) *(.sbss*) *(COMMON)
        __bss_end = .;
    } > dram
    __bss_size = __bss_end - __bss_start;
}
