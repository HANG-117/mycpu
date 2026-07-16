#include "coremark.h"

#ifndef ITERATIONS
#define ITERATIONS 10u
#endif
#ifndef COREMARK_TICKS_PER_SECOND
#define COREMARK_TICKS_PER_SECOND 1u
#endif

volatile ee_s32 seed1_volatile = 0x3415;
volatile ee_s32 seed2_volatile = 0x3415;
volatile ee_s32 seed3_volatile = 0x66;
volatile ee_s32 seed4_volatile = ITERATIONS;
volatile ee_s32 seed5_volatile = 0;

static volatile ee_u32 start_tick;
static volatile ee_u32 stop_tick;
static volatile ee_u32 validated;

static ee_u32 read_mcycle(void)
{
    ee_u32 value;
    __asm__ volatile ("csrr %0, mcycle" : "=r"(value));
    return value;
}

static int text_equals(const char *left, const char *right)
{
    while (*left != '\0' && *right != '\0') {
        if (*left != *right) return 0;
        ++left;
        ++right;
    }
    return *left == *right;
}

void start_time(void) { start_tick = read_mcycle(); }
void stop_time(void) { stop_tick = read_mcycle(); }
CORE_TICKS get_time(void) { return stop_tick - start_tick; }
secs_ret time_in_secs(CORE_TICKS ticks) { return ticks / COREMARK_TICKS_PER_SECOND; }

void portable_init(core_portable *p, int *argc, char *argv[])
{
    (void)argc;
    (void)argv;
    validated = 0;
    p->portable_id = 1;
}

void portable_fini(core_portable *p) { p->portable_id = 0; }

int ee_printf(const char *fmt, ...)
{
    /* CoreMark emits this exact message only after its known CRC checks pass. */
    static const char validation_message[] =
        "Correct operation validated. See README.md for run and reporting rules.\n";
    if (text_equals(fmt, validation_message)) validated = 1;
    return 0;
}

ee_u32 coremark_validation_result(void) { return validated; }
ee_u32 coremark_elapsed_ticks(void) { return get_time(); }

ee_u32 default_num_contexts = 1;
