OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY
{
    ROM (rx)  : ORIGIN = 0x80000000, LENGTH = 256K
    RAM (rwx) : ORIGIN = 0x80040000, LENGTH = 256K
}

SECTIONS
{
    . = ORIGIN(ROM);
    .text : {
        *(.init)
        *(.text*)
    } > ROM
    .rodata : { *(.rodata*) } > ROM
    .data : { *(.data*) } > RAM AT > ROM
    .bss : { *(.bss*) *(COMMON) } > RAM
}
