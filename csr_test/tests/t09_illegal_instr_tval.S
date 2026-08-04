.option norvc
.option norelax
.section .text
.globl _start

_start:
    la   t0, trap_entry
    csrw mtvec, t0

    li   s0, 0

    # Non-CSR illegal instruction.  EX2 must reconstruct mtval from the
    # registered instruction word after the front-end exc_tval bus is removed.
    .word 0xffffffff

after_illegal:
    li   t0, 1
    bne  s0, t0, fail1
    j    pass

trap_entry:
    csrr t0, mcause
    li   t1, 2
    bne  t0, t1, fail2

    csrr t0, mtval
    li   t1, -1
    bne  t0, t1, fail3

    li   s0, 1

    csrr t0, mepc
    addi t0, t0, 4
    csrw mepc, t0
    mret

pass:
    li x31, 1
1:
    j 1b

fail1:
    li x31, 0xE1
1:
    j 1b

fail2:
    li x31, 0xE2
1:
    j 1b

fail3:
    li x31, 0xE3
1:
    j 1b
