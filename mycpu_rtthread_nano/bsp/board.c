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

void mycpu_fan_auto(void)
{
    MYCPU_REG32(MYCPU_MMIO_FAN_CTRL) = 0u;
}

void mycpu_fan_manual(rt_uint32_t duty_percent)
{
    MYCPU_REG32(MYCPU_MMIO_FAN_CTRL) =
        MYCPU_FAN_CTRL_MANUAL |
        ((duty_percent & 0xffu) << MYCPU_FAN_CTRL_DUTY_SHIFT);
}

static void board_data_copy_check(void)
{
    extern rt_uint32_t __data_load_start__[];
    extern rt_uint32_t __data_start__[];
    extern rt_uint32_t __data_end__[];
    volatile const rt_uint32_t *src = __data_load_start__;
    volatile const rt_uint32_t *dst = __data_start__;
    rt_uint32_t words = (rt_uint32_t)(__data_end__ - __data_start__);
    rt_uint32_t src_hash = 0u;
    rt_uint32_t dst_hash = 0u;
    rt_uint32_t path_valid;
    rt_uint32_t i;

    for (i = 0; i < words; i++)
    {
        src_hash = src_hash * 33u + src[i];
        dst_hash = dst_hash * 33u + dst[i];
    }

    rt_kprintf("[MEMCHK] n=%u S0=%08x S4=%08x D0=%08x D4=%08x SH=%08x DH=%08x\n",
               words, src[0], src[4], dst[0], dst[4], src_hash, dst_hash);

    path_valid = MYCPU_REG32(MYCPU_MMIO_DIAG_VALID);
    rt_kprintf("[PATH-W] %08x %08x %08x %08x\n",
               MYCPU_REG32(MYCPU_MMIO_DIAG_W0), MYCPU_REG32(MYCPU_MMIO_DIAG_W1),
               MYCPU_REG32(MYCPU_MMIO_DIAG_W2), MYCPU_REG32(MYCPU_MMIO_DIAG_W3));
    rt_kprintf("[PATH-B] %08x %08x %08x %08x\n",
               MYCPU_REG32(MYCPU_MMIO_DIAG_B0), MYCPU_REG32(MYCPU_MMIO_DIAG_B1),
               MYCPU_REG32(MYCPU_MMIO_DIAG_B2), MYCPU_REG32(MYCPU_MMIO_DIAG_B3));
    rt_kprintf("[PATH-C] %08x %08x %08x %08x\n",
               MYCPU_REG32(MYCPU_MMIO_DIAG_C0), MYCPU_REG32(MYCPU_MMIO_DIAG_C1),
               MYCPU_REG32(MYCPU_MMIO_DIAG_C2), MYCPU_REG32(MYCPU_MMIO_DIAG_C3));
    rt_kprintf("[PATH-R] V=%08x R0=%08x R4=%08x\n", path_valid,
               MYCPU_REG32(MYCPU_MMIO_DIAG_R0), MYCPU_REG32(MYCPU_MMIO_DIAG_R4));
}

/* 硬件 Fault / 异常打印函数 */
void mycpu_board_fault(rt_uint32_t mcause, rt_uint32_t mepc)
{
    rt_uint32_t mtval;
    rt_uint32_t fault_inst = 0xffffffffu;

    __asm__ volatile ("csrr %0, mtval" : "=r"(mtval));
    if (mepc >= 0x80000000u && mepc < 0x80010000u)
        fault_inst = MYCPU_REG32(mepc);

    rt_kprintf("\n[CPU FAULT] Unhandled Interrupt / Exception!\n");
    rt_kprintf("  mcause = 0x%08x\n", mcause);
    rt_kprintf("  mepc   = 0x%08x\n", mepc);
    rt_kprintf("  mtval  = 0x%08x\n", mtval);
    rt_kprintf("  inst   = 0x%08x\n", fault_inst);
    while (1);
}

void rt_hw_us_delay(rt_uint32_t us)
{
    rt_uint32_t start, now, delta;
    rt_uint32_t ticks = us * (MYCPU_TIME_FREQ_HZ / 1000000UL);

    start = MYCPU_REG32(MYCPU_CLINT_MTIME);
    do
    {
        now = MYCPU_REG32(MYCPU_CLINT_MTIME);
        delta = now - start;
    } while (delta < ticks);
}

void rt_hw_board_init(void)
{
    mycpu_led_write(0x52540001u);
    mycpu_seg_write(0u);

#ifdef RTTHREAD_APP_COREMARK
    rt_kprintf("\n[IMAGE] mycpu-rtthread-coremark-dram-path-v5\n");
#endif

    board_data_copy_check();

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
