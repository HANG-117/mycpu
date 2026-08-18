OUTPUT_ARCH("riscv")
ENTRY(_start)

__STACKSIZE__ = 0x2000;

MEMORY
{
    irom (rx)  : ORIGIN = 0x80000000, LENGTH = 64K
    dram (rwx) : ORIGIN = 0x80100000, LENGTH = 256K
}

SECTIONS
{
    . = ORIGIN(irom);

    .text.init :
    {
        KEEP(*(.text.init))
    } > irom

    .text :
    {
        *(.text.entry)
        *(.text)
        *(.text.*)
    } > irom

    . = ORIGIN(dram);

    .rodata :
    {
        . = ALIGN(4);
        *(.rodata)
        *(.rodata.*)
        *(.srodata)
        *(.srodata.*)

        . = ALIGN(4);
        __fsymtab_start = .;
        KEEP(*(FSymTab))
        __fsymtab_end = .;

        . = ALIGN(4);
        __vsymtab_start = .;
        KEEP(*(VSymTab))
        __vsymtab_end = .;

        . = ALIGN(4);
        __rt_init_start = .;
        KEEP(*(SORT(.rti_fn*)))
        __rt_init_end = .;
        . = ALIGN(4);
    } > dram

    .data :
    {
        . = ALIGN(4);
        __data_start__ = .;
        *(.data)
        *(.data.*)
        *(.sdata)
        *(.sdata.*)
        . = ALIGN(4);
        __data_end__ = .;
    } > dram
    __data_load_start__ = LOADADDR(.data);
    __data_load_end__ = LOADADDR(.data) + SIZEOF(.data);

    PROVIDE(__global_pointer$ = __data_start__ + 0x800);

    .bss (NOLOAD) :
    {
        . = ALIGN(4);
        __bss_start__ = .;
        *(.bss)
        *(.bss.*)
        *(.sbss)
        *(.sbss.*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end__ = .;
    } > dram

    __heap_start__ = __bss_end__;
    __heap_end__ = ORIGIN(dram) + LENGTH(dram) - __STACKSIZE__;
    .stack __heap_end__ (NOLOAD) :
    {
        __stack_bottom__ = .;
        . += __STACKSIZE__;
        __stack_top__ = .;
    } > dram

    __bss_size__ = __bss_end__ - __bss_start__;
    _end = __heap_start__;

    ASSERT(__heap_start__ <= __heap_end__, "DRAM overflow before heap")
    ASSERT(ADDR(.text) + SIZEOF(.text) <= ORIGIN(irom) + LENGTH(irom), "IROM overflow")
}
