#include <rtthread.h>
#include "board.h"

void mycpu_led_write(rt_uint32_t value)
{
    MYCPU_REG32(MYCPU_MMIO_LED) = value;
}

void mycpu_seg_write(rt_uint32_t value)
{
    MYCPU_REG32(MYCPU_MMIO_SEG) = value;
}

rt_uint32_t mycpu_sw_read(void)
{
    return MYCPU_REG32(MYCPU_MMIO_SW0);
}

/* 硬件 Fault / 异常打印函数 */
void mycpu_board_fault(rt_uint32_t mcause, rt_uint32_t mepc)
{
    rt_kprintf("\n[CPU FAULT] Unhandled Interrupt / Exception!\n");
    rt_kprintf("  mcause = 0x%08x\n", mcause);
    rt_kprintf("  mepc   = 0x%08x\n", mepc);
    while (1);
}

void rt_hw_us_delay(rt_uint32_t us)
{
    rt_uint32_t start, now, delta;
    rt_uint32_t ticks = us * (MYCPU_CPU_FREQ_HZ / 1000000UL);

    start = MYCPU_REG32(MYCPU_CLINT_MTIME);
    do
    {
        now = MYCPU_REG32(MYCPU_CLINT_MTIME);
        delta = now - start;
    } while (delta < ticks);
}

void rt_hw_board_init(void)
{
    /* 1. 初始化硬件 Tick 定时器 */
    rt_hw_tick_init();

#ifdef RT_USING_HEAP
    /* 2. 初始化动态内存堆 (堆顶 = linker 的 __heap_end__，即 DRAM 顶 - 栈) */
    extern char __bss_end__;
    extern char __heap_end__;
    rt_system_heap_init((void *)&__bss_end__, (void *)&__heap_end__);
#endif

#ifdef RT_USING_COMPONENTS_INIT
    /* 3. 组件自动初始化 (自动启动 FinSH/MSH 等) */
    rt_components_board_init();
#endif
}