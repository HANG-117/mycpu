MEMORY
{
    IROM (rx) : ORIGIN = 0x00000000, LENGTH = 16K
    DRAM (rwx) : ORIGIN = 0x20000000, LENGTH = 64K
}

SECTIONS
{
    .text 0x00000000 : {
        _start = .;
        *(.text)
        *(.text.*)
    } > IROM

    .data 0x20000000 : {
        _data_start = .;
        *(.data)
        *(.rodata)
    } > DRAM
}
