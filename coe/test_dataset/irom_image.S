.section .text, "ax", @progbits
.globl _start
_start:
.incbin "irom.bin"

.section .data, "aw", @progbits
.incbin "dram.bin"
