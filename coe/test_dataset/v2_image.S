.section .text, "ax", @progbits
.globl _start
_start:
.incbin "irom-v2.bin"

.section .data, "aw", @progbits
.incbin "dram-v2.bin"
