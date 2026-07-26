ENTRY(_start)
SECTIONS
{
  . = 0x80000000;
  .text : { *(.text*) }

  . = 0x80100000;
  .data : { *(.data*) }

  /DISCARD/ : { *(.comment*) *(.riscv.attributes*) *(.note*) }
}
