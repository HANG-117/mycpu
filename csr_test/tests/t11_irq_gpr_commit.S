.option norvc
.option norelax
.section .text
.globl _start

.equ CLINT_MTIMECMP, 0x02004000
.equ CLINT_MTIME,    0x0200BFF8
.equ SENTINEL,       0x321

_start:
    la   t0, trap_entry
    csrw mtvec, t0

    li   s0, 0
    li   s1, 0

    # Make MTIP pending while global MIE is still clear.
    li   t0, CLINT_MTIME
    li   t1, 100
    sw   t1, 0(t0)
    sw   zero, 4(t0)

    li   t0, CLINT_MTIMECMP
    li   t1, -1
    sw   t1, 4(t0)
    li   t1, 20
    sw   t1, 0(t0)
    sw   zero, 4(t0)

    li   t0, 0x80
    csrw mie, t0

    # MTIP is already pending.  Once this CSR write retires, the following
    # addi is the current normal instruction at the interrupt boundary.
    li   t0, 0x8
    csrs mstatus, t0

irq_commit_instruction:
    addi s1, zero, SENTINEL
after_irq_commit:
    beqz s0, fail_timeout
    li   x31, 1
1:
    j 1b

trap_entry:
    # The interrupted instruction must have committed its GPR result before
    # the handler observes architectural state.
    li   t0, SENTINEL
    bne  s1, t0, fail_gpr

    csrr t0, mepc
    la   t1, after_irq_commit
    bne  t0, t1, fail_mepc

    csrr t0, mcause
    li   t1, 0x80000007
    bne  t0, t1, fail_cause

    # Prevent a repeated timer interrupt.
    li   t0, CLINT_MTIMECMP
    li   t1, -1
    sw   t1, 4(t0)
    sw   t1, 0(t0)
    li   t0, 0x80
    csrc mie, t0

    li   s0, 1
    mret

fail_timeout:
    li x31, 0xE1
1:
    j 1b

fail_gpr:
    li x31, 0xE2
1:
    j 1b

fail_mepc:
    li x31, 0xE3
1:
    j 1b

fail_cause:
    li x31, 0xE4
1:
    j 1b
