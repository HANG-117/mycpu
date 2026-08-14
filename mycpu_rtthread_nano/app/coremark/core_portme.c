#include <rtthread.h>

#include "board.h"
#include "coremark.h"

#ifndef COREMARK_TICKS_PER_SECOND
#define COREMARK_TICKS_PER_SECOND MYCPU_TIME_FREQ_HZ
#endif

volatile ee_s32 seed1_volatile = 0;
volatile ee_s32 seed2_volatile = 0;
volatile ee_s32 seed3_volatile = 0x66;
volatile ee_s32 seed4_volatile = RTTHREAD_COREMARK_ITERATIONS;
volatile ee_s32 seed5_volatile = 0;

ee_u32 default_num_contexts = 1;

static volatile CORE_TICKS coremark_start_ticks;
static volatile CORE_TICKS coremark_stop_ticks;
static volatile CORE_TICKS coremark_start_cpu_cycles;
static volatile CORE_TICKS coremark_stop_cpu_cycles;
static volatile CORE_TICKS coremark_ticks_per_second = COREMARK_TICKS_PER_SECOND;
static volatile ee_u32 coremark_reported_iterations;
static volatile ee_u32 coremark_validated;
static volatile ee_u32 coremark_error;
static volatile ee_u32 coremark_short_run;

static CORE_TICKS mycpu_read_time(void)
{
    ee_u32 high_before;
    ee_u32 high_after;
    ee_u32 low;

    do
    {
        __asm__ volatile ("csrr %0, timeh" : "=r"(high_before));
        __asm__ volatile ("csrr %0, time" : "=r"(low));
        __asm__ volatile ("csrr %0, timeh" : "=r"(high_after));
    } while (high_before != high_after);

    return ((CORE_TICKS)high_after << 32) | low;
}

static CORE_TICKS mycpu_read_mcycle(void)
{
    ee_u32 high_before;
    ee_u32 high_after;
    ee_u32 low;

    do
    {
        __asm__ volatile ("csrr %0, mcycleh" : "=r"(high_before));
        __asm__ volatile ("csrr %0, mcycle" : "=r"(low));
        __asm__ volatile ("csrr %0, mcycleh" : "=r"(high_after));
    } while (high_before != high_after);

    return ((CORE_TICKS)high_after << 32) | low;
}

static ee_u32 text_contains(const char *text, const char *needle)
{
    const char *left;
    const char *right;

    if (!text || !needle || !*needle)
    {
        return 0;
    }
    while (*text)
    {
        left = text;
        right = needle;
        while (*left && *right && *left == *right)
        {
            left++;
            right++;
        }
        if (!*right)
        {
            return 1;
        }
        text++;
    }
    return 0;
}

#if HAS_FLOAT
// RT-Thread Nano's compact rt_vsnprintf intentionally has no %f support.
// CoreMark needs decimal reports, so format its software float values locally.
// A typed interface avoids C varargs promoting float to double.  GCC emits
// RV32IM single-precision libgcc helpers; no F instructions are required.
static void coremark_format_soft_float(char *buffer,
                                       ee_size_t buffer_size,
                                       ee_f32 value)
{
    ee_u32 whole;
    ee_u32 fraction;
    ee_u32 negative = 0;

    if (value < 0.0f)
    {
        negative = 1;
        value = -value;
    }

    whole = (ee_u32)value;
    fraction = (ee_u32)((value - (ee_f32)whole) * 1000000.0f + 0.5f);
    if (fraction >= 1000000u)
    {
        whole++;
        fraction -= 1000000u;
    }

    rt_snprintf(buffer, (rt_size_t)buffer_size, "%s%u.%06u",
                negative ? "-" : "", whole, fraction);
}

void ee_printf_f32(const char *prefix, ee_f32 value, const char *suffix)
{
    char float_buffer[40];

    coremark_format_soft_float(float_buffer, sizeof(float_buffer), value);
    rt_kprintf("%s%s%s", prefix ? prefix : "", float_buffer,
               suffix ? suffix : "");
}
#endif

void coremark_port_reset(void)
{
    coremark_start_ticks = 0;
    coremark_stop_ticks = 0;
    coremark_start_cpu_cycles = 0;
    coremark_stop_cpu_cycles = 0;
    coremark_reported_iterations = 0;
    coremark_validated = 0;
    coremark_error = 0;
    coremark_short_run = 0;
}

void coremark_port_set_ticks_per_second(CORE_TICKS ticks_per_second)
{
    coremark_ticks_per_second = ticks_per_second ? ticks_per_second : 1;
}

CORE_TICKS coremark_port_get_elapsed_ticks(void)
{
    return coremark_stop_ticks - coremark_start_ticks;
}

CORE_TICKS coremark_port_get_elapsed_cpu_cycles(void)
{
    return coremark_stop_cpu_cycles - coremark_start_cpu_cycles;
}

ee_u32 coremark_port_get_iterations(void)
{
    return coremark_reported_iterations;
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
    // Make the physical benchmark boundary visible without charging the MMIO
    // store to CoreMark: the LED write retires before either start timestamp.
    mycpu_led_write(MYCPU_COREMARK_LED_START);
    coremark_start_ticks = mycpu_read_time();
    coremark_start_cpu_cycles = mycpu_read_mcycle();
}

void stop_time(void)
{
    // Stop both counters first, then expose the DONE state.  Result/CRC
    // processing later replaces it with the persistent PASS or FAIL pattern.
    coremark_stop_cpu_cycles = mycpu_read_mcycle();
    coremark_stop_ticks = mycpu_read_time();
    mycpu_led_write(MYCPU_COREMARK_LED_DONE);
}

CORE_TICKS get_time(void)
{
    return coremark_port_get_elapsed_ticks();
}

secs_ret time_in_secs(CORE_TICKS ticks)
{
    CORE_TICKS ticks_per_second = coremark_ticks_per_second;

#if HAS_FLOAT
    return (secs_ret)ticks /
           (secs_ret)(ticks_per_second ? ticks_per_second : 1);
#else
    return (secs_ret)(ticks / (ticks_per_second ? ticks_per_second : 1));
#endif
}

void portable_init(core_portable *portable, int *argc, char *argv[])
{
    (void)argc;
    (void)argv;
    if (portable)
    {
        portable->portable_id = 1;
    }
}

void portable_fini(core_portable *portable)
{
    if (portable)
    {
        portable->portable_id = 0;
    }
}

void *portable_malloc(ee_size_t size)
{
    return rt_malloc((rt_size_t)size);
}

void portable_free(void *memory)
{
    rt_free(memory);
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
    if (text_contains(fmt, "Iterations       :"))
    {
        va_list inspect;

        __builtin_va_copy(inspect, args);
        coremark_reported_iterations = (ee_u32)va_arg(inspect, unsigned long);
        va_end(inspect);
    }
    rt_vsnprintf(buffer, sizeof(buffer), fmt, args);
    va_end(args);

    rt_kprintf("%s", buffer);
    return 0;
}
