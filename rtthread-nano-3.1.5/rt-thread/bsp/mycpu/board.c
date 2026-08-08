#include <rthw.h>
#include <rtthread.h>

#include "board.h"

extern char __bss_end__;
extern char __heap_end__;

void mycpu_led_write(rt_uint32_t value)
{
    MYCPU_REG32(MYCPU_MMIO_LED) = value;
}

void mycpu_seg_write(rt_uint32_t value)
{
    MYCPU_REG32(MYCPU_MMIO_SEG) = value;
}

void mycpu_board_fault(rt_ubase_t mcause, rt_ubase_t mepc)
{
    mycpu_led_write(0xBAD00000u | ((rt_uint32_t)mcause & 0x0000FFFFu));
    mycpu_seg_write((rt_uint32_t)mepc);

    while (1)
    {
        __asm__ volatile ("nop");
    }
}

void rt_hw_us_delay(rt_uint32_t us)
{
    rt_uint32_t start;
    rt_uint32_t now;
    rt_uint32_t cycles_per_us;
    rt_uint32_t wait_cycles;

    cycles_per_us = MYCPU_CPU_FREQ_HZ / 1000000u;
    if (cycles_per_us == 0)
    {
        cycles_per_us = 1;
    }

#if MYCPU_SIM_DIFFTEST
    __asm__ volatile ("csrr %0, mcycle" : "=r"(start));
#else
    start = *((volatile rt_uint32_t *)MYCPU_CLINT_MTIME);
#endif
    wait_cycles = cycles_per_us * us;

    do
    {
#if MYCPU_SIM_DIFFTEST
        __asm__ volatile ("csrr %0, mcycle" : "=r"(now));
#else
        now = *((volatile rt_uint32_t *)MYCPU_CLINT_MTIME);
#endif
    } while ((now - start) < wait_cycles);
}

void rt_hw_board_init(void)
{
#ifdef RT_USING_HEAP
    rt_system_heap_init(&__bss_end__, &__heap_end__);
#endif

    mycpu_led_write(0x52540001u);
    mycpu_seg_write(0x00000000u);

    rt_hw_tick_init();

#ifdef RT_USING_COMPONENTS_INIT
    rt_components_board_init();
#endif
}
