.option norvc
.option norelax
.section .text
.globl _start

_start:
    la   t0, trap_entry
    csrw mtvec, t0

    li   s0, 0
    li   s1, 0x80100000

    # Word load at +2 must trap without writing t2.
    lw   t2, 2(s1)
after_load:
    li   t0, 1
    bne  s0, t0, fail1

    # Word store at +2 must trap without reaching memory.
    li   t3, 0x12345678
    sw   t3, 2(s1)
after_store:
    li   t0, 2
    bne  s0, t0, fail2
    j    pass

trap_entry:
    csrr t0, mcause
    csrr t1, mtval
    li   t2, 0x80100002
    bne  t1, t2, fail3

    beqz s0, check_load
    li   t1, 1
    bne  s0, t1, fail4
    li   t1, 6
    bne  t0, t1, fail5
    li   s0, 2
    j    trap_return

check_load:
    li   t1, 4
    bne  t0, t1, fail6
    li   s0, 1

trap_return:
    csrr t0, mepc
    addi t0, t0, 4
    csrw mepc, t0
    mret

pass:
    li   x31, 1
1:  j    1b

fail1:
    li   x31, 0xE1
1:  j    1b
fail2:
    li   x31, 0xE2
1:  j    1b
fail3:
    li   x31, 0xE3
1:  j    1b
fail4:
    li   x31, 0xE4
1:  j    1b
fail5:
    li   x31, 0xE5
1:  j    1b
fail6:
    li   x31, 0xE6
1:  j    1b
