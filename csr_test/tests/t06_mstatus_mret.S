.option norvc
.option norelax
.section .text
.globl _start

_start:
    la   t0, trap_entry
    csrw mtvec, t0

    # Set mstatus.MIE = 1 before ecall.
    li   t0, 0x8
    csrw mstatus, t0

    ecall

    # After mret, MIE should be restored to 1.
    csrr t1, mstatus
    andi t2, t1, 0x8
    beqz t2, fail1

pass:
    li x31, 1
1:
    j 1b

trap_entry:
    # Inside trap handler: MIE should be 0, MPIE should be 1.
    csrr t0, mstatus
    andi t1, t0, 0x8
    bnez t1, fail2
    andi t1, t0, 0x80
    beqz t1, fail3

    # Skip ecall.
    csrr t0, mepc
    addi t0, t0, 4
    csrw mepc, t0
    mret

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
