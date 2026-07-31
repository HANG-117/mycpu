.option norvc
.option norelax
.section .text
.globl _start

_start:
    la   t0, trap_entry
    csrw mtvec, t0
    li   s0, 0

    # These eight encodings used to be implemented as a private Z-extension
    # subset.  They are intentionally outside the current RV32IM_Zicsr ISA.
    li   s1, 0x60001013
    .word 0x60001013             # clz
    li   s1, 0x60101013
    .word 0x60101013             # ctz
    li   s1, 0x60201013
    .word 0x60201013             # cpop
    li   s1, 0x28705013
    .word 0x28705013             # orc.b
    li   s1, 0x60005033
    .word 0x60005033             # ror
    li   s1, 0x08004033
    .word 0x08004033             # zext.h
    li   s1, 0x0a001033
    .word 0x0a001033             # clmul
    li   s1, 0x28002033
    .word 0x28002033             # xperm4

    li   t0, 8
    bne  s0, t0, fail_count
    j    pass

trap_entry:
    csrr t0, mcause
    li   t1, 2
    bne  t0, t1, fail_cause

    csrr t0, mtval
    bne  t0, s1, fail_tval

    addi s0, s0, 1
    csrr t0, mepc
    addi t0, t0, 4
    csrw mepc, t0
    mret

pass:
    li   x31, 1
1:  j    1b

fail_count:
    li   x31, 0xE1
1:  j    1b

fail_cause:
    li   x31, 0xE2
1:  j    1b

fail_tval:
    li   x31, 0xE3
1:  j    1b
