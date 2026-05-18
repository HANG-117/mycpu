.option norvc
.option norelax
.section .text
.globl _start

_start:
    la   t0, trap_entry
    csrw mtvec, t0

    li   s0, 0

    # 非法 CSR，应该触发 illegal instruction trap
    .word 0x7c0022f3

after_illegal:
    # 只有 trap handler 设置过 s0=1 才算通过
    li   t0, 1
    bne  s0, t0, fail1
    j    pass

trap_entry:
    csrr t0, mcause
    li   t1, 2
    bne  t0, t1, fail2

    csrr t0, mtval
    li   t1, 0x7c0022f3
    bne  t0, t1, fail3

    li   s0, 1

    # 返回非法指令后一条，也就是 after_illegal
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