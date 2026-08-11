#include <rthw.h>
#include <rtthread.h>

#include "board.h"

#ifndef MYCPU_SIM_DIFFTEST
#define MYCPU_SIM_DIFFTEST 0
#endif

#define MIE_MSIE           (1u << 3)
#define MIE_MTIE           (1u << 7)
#define MCAUSE_INTERRUPT   0x80000000u
#define MCAUSE_CODE_MASK   0x7fffffffu
#define IRQ_M_SOFT         3u
#define IRQ_M_TIMER        7u

static rt_uint64_t tick_cycles;
RT_USED volatile rt_uint32_t rtthread_trap_signature[4];

static rt_uint64_t clint_mtime_read(void)
{
    volatile rt_uint32_t *mtime = (volatile rt_uint32_t *)MYCPU_CLINT_MTIME;
    rt_uint32_t high_before;
    rt_uint32_t high_after;
    rt_uint32_t low;

    do
    {
        high_before = mtime[1];
        low = mtime[0];
        high_after = mtime[1];
    } while (high_before != high_after);

    return ((rt_uint64_t)high_after << 32) | low;
}

static void clint_mtimecmp_write(rt_uint64_t value)
{
    volatile rt_uint32_t *mtimecmp = (volatile rt_uint32_t *)MYCPU_CLINT_MTIMECMP;

    mtimecmp[1] = 0xffffffffu;
    mtimecmp[0] = (rt_uint32_t)value;
    mtimecmp[1] = (rt_uint32_t)(value >> 32);
}

static void enable_machine_timer_irq(void)
{
    rt_uint32_t mask;

    mask = MIE_MTIE;
    __asm__ volatile ("csrs mie, %0" :: "r"(mask) : "memory");
}

int rt_hw_tick_init(void)
{
    rt_uint32_t mie_mask = MIE_MTIE | MIE_MSIE;

    __asm__ volatile ("csrc mie, %0" :: "r"(mie_mask) : "memory");
    MYCPU_REG32(MYCPU_CLINT_MSIP) = 0;

#if MYCPU_SIM_DIFFTEST
    /* Spike and RTL do not observe asynchronous timer edges on the same commit. */
    tick_cycles = 0;
    return 0;
#else

    tick_cycles = (rt_uint64_t)MYCPU_TIME_FREQ_HZ / RT_TICK_PER_SECOND;
    if (tick_cycles == 0)
        tick_cycles = 1;

    clint_mtimecmp_write(clint_mtime_read() + tick_cycles);
    enable_machine_timer_irq();

    return 0;
#endif
}

void rt_hw_tick_isr(void)
{
    rt_uint64_t next = clint_mtime_read() + tick_cycles;

    clint_mtimecmp_write(next);
    rt_tick_increase();
}

void handle_trap(rt_ubase_t mcause, rt_ubase_t mepc, rt_ubase_t *stack_frame)
{
    rt_ubase_t cause = mcause & MCAUSE_CODE_MASK;

    (void)stack_frame;

    rtthread_trap_signature[0] = (rt_uint32_t)mcause;
    rtthread_trap_signature[1] = (rt_uint32_t)mepc;
    rtthread_trap_signature[2]++;

    if (mcause & MCAUSE_INTERRUPT)
    {
        if (cause == IRQ_M_TIMER)
        {
            rt_hw_tick_isr();
            return;
        }

        if (cause == IRQ_M_SOFT)
        {
            MYCPU_REG32(MYCPU_CLINT_MSIP) = 0;
            return;
        }
    }

    rtthread_trap_signature[3] = 0xBAD00000u | (rt_uint32_t)cause;
    mycpu_board_fault(mcause, mepc);
}
