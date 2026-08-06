#include <stdarg.h>

#include <rtthread.h>

#include "board.h"
#include "coremark.h"

#ifndef COREMARK_TICKS_PER_SECOND
#define COREMARK_TICKS_PER_SECOND MYCPU_CPU_FREQ_HZ
#endif

volatile ee_s32 seed1_volatile = 0;
volatile ee_s32 seed2_volatile = 0;
volatile ee_s32 seed3_volatile = 0x66;
volatile ee_s32 seed4_volatile = RTTHREAD_COREMARK_ITERATIONS;
volatile ee_s32 seed5_volatile = 0;

ee_u32 default_num_contexts = 1;

static volatile CORE_TICKS coremark_start_ticks;
static volatile CORE_TICKS coremark_stop_ticks;
static volatile CORE_TICKS coremark_ticks_per_second = COREMARK_TICKS_PER_SECOND;
static volatile ee_u32 coremark_validated;
static volatile ee_u32 coremark_error;
static volatile ee_u32 coremark_short_run;

static CORE_TICKS mycpu_read_mcycle(void)
{
    ee_u32 cycles;

    __asm__ volatile ("csrr %0, mcycle" : "=r"(cycles));
    return (CORE_TICKS)cycles;
}

static ee_u32 text_contains(const char *text, const char *needle)
{
    const char *p;
    const char *q;

    if (!text || !needle || !needle[0])
    {
        return 0;
    }

    while (*text)
    {
        p = text;
        q = needle;
        while (*p && *q && *p == *q)
        {
            p++;
            q++;
        }
        if (!*q)
        {
            return 1;
        }
        text++;
    }

    return 0;
}

void coremark_port_reset(void)
{
    coremark_start_ticks = 0;
    coremark_stop_ticks = 0;
    coremark_validated = 0;
    coremark_error = 0;
    coremark_short_run = 0;
}

void coremark_port_set_ticks_per_second(CORE_TICKS ticks_per_second)
{
    if (ticks_per_second == 0)
    {
        ticks_per_second = 1;
    }
    coremark_ticks_per_second = ticks_per_second;
}

CORE_TICKS coremark_port_get_elapsed_ticks(void)
{
    return coremark_stop_ticks - coremark_start_ticks;
}

ee_u32 coremark_port_is_validated(void)
{
    return coremark_validated;
}

ee_u32 coremark_port_has_error(void)
{
    return coremark_error;
}

ee_u32 coremark_port_duration_too_short(void)
{
    return coremark_short_run;
}

void start_time(void)
{
    coremark_start_ticks = mycpu_read_mcycle();
}

void stop_time(void)
{
    coremark_stop_ticks = mycpu_read_mcycle();
}

CORE_TICKS get_time(void)
{
    return coremark_port_get_elapsed_ticks();
}

secs_ret time_in_secs(CORE_TICKS ticks)
{
    CORE_TICKS ticks_per_second = coremark_ticks_per_second;

    if (ticks_per_second == 0)
    {
        ticks_per_second = 1;
    }

    return (secs_ret)(ticks / ticks_per_second);
}

void portable_init(core_portable *p, int *argc, char *argv[])
{
    (void)argc;
    (void)argv;

    if (p)
    {
        p->portable_id = 1;
    }
}

void portable_fini(core_portable *p)
{
    if (p)
    {
        p->portable_id = 0;
    }
}

void *portable_malloc(ee_size_t size)
{
    return rt_malloc((rt_size_t)size);
}

void portable_free(void *p)
{
    rt_free(p);
}

int ee_printf(const char *fmt, ...)
{
    char buffer[192];
    va_list args;

    if (text_contains(fmt, "Correct operation validated"))
    {
        coremark_validated = 1;
    }
    if (text_contains(fmt, "Errors detected") || text_contains(fmt, "ERROR!"))
    {
        coremark_error = 1;
    }
    if (text_contains(fmt, "Must execute for at least 10 secs"))
    {
        coremark_short_run = 1;
    }

    va_start(args, fmt);
    rt_vsnprintf(buffer, sizeof(buffer), fmt, args);
    va_end(args);

    rt_kprintf("%s", buffer);
    return 0;
}
