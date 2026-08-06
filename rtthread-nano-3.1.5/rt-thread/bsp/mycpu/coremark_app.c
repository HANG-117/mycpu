#include <rtthread.h>

#include "board.h"
#include "coremark.h"
#include "finsh.h"

#ifndef RTTHREAD_COREMARK_ITERATIONS
#define RTTHREAD_COREMARK_ITERATIONS 0
#endif

#ifndef COREMARK_TICKS_PER_SECOND
#define COREMARK_TICKS_PER_SECOND MYCPU_CPU_FREQ_HZ
#endif

#define CM_MARK_READY 0xc0de0050u
#define CM_MARK_START 0xc0de0000u
#define CM_MARK_PASS  0xc0de0001u
#define CM_MARK_FAIL  0xbad0c0deu
#define CM_MARK_BUSY  0xbad0b051u

extern volatile ee_s32 seed1_volatile;
extern volatile ee_s32 seed2_volatile;
extern volatile ee_s32 seed3_volatile;
extern volatile ee_s32 seed4_volatile;
extern volatile ee_s32 seed5_volatile;
extern ee_u32 default_num_contexts;
extern int coremark_main(void);

RT_USED volatile rt_uint32_t mycpu_coremark_signature[8];

static volatile rt_uint32_t coremark_busy;

static int cm_streq(const char *lhs, const char *rhs)
{
    while (*lhs && *rhs && *lhs == *rhs)
    {
        lhs++;
        rhs++;
    }

    return *lhs == *rhs;
}

static int cm_parse_u32(const char *text, rt_uint32_t *value)
{
    rt_uint32_t parsed = 0;

    if (!text || !text[0])
    {
        return 0;
    }

    while (*text)
    {
        if (*text < '0' || *text > '9')
        {
            return 0;
        }
        parsed = parsed * 10u + (rt_uint32_t)(*text - '0');
        text++;
    }

    *value = parsed;
    return 1;
}

static void cm_set_seeds(rt_uint32_t smoke_mode, rt_uint32_t iterations)
{
    if (smoke_mode)
    {
        seed1_volatile = 0x3415;
        seed2_volatile = 0x3415;
        seed3_volatile = 0x66;
        coremark_port_set_ticks_per_second(1);
    }
    else
    {
        seed1_volatile = 0;
        seed2_volatile = 0;
        seed3_volatile = 0x66;
        coremark_port_set_ticks_per_second(COREMARK_TICKS_PER_SECOND);
    }

    seed4_volatile = (ee_s32)iterations;
    seed5_volatile = 0;
    default_num_contexts = 1;
}

static rt_uint32_t cm_score_x1000(rt_uint32_t iterations, CORE_TICKS cycles)
{
    rt_uint32_t cycles_million;

    if (cycles == 0)
    {
        return 0;
    }

    cycles_million = cycles / 1000000u;
    if (cycles_million == 0)
    {
        return (iterations * 1000u) / cycles;
    }

    return (iterations * 1000u) / cycles_million;
}

static void cm_print_result(rt_uint32_t iterations,
                            rt_uint32_t smoke_mode,
                            CORE_TICKS cycles,
                            rt_uint32_t crc_valid,
                            rt_uint32_t crc_error,
                            rt_uint32_t pass)
{
    rt_uint32_t score_x1000 = cm_score_x1000(iterations, cycles);
    rt_uint32_t score_valid = 0;

    if (!smoke_mode && pass &&
        cycles >= ((CORE_TICKS)MYCPU_CPU_FREQ_HZ * 10u))
    {
        score_valid = 1;
    }

    rt_kprintf("[mycpu-coremark] cycles=0x%08x\n", (rt_uint32_t)cycles);
    rt_kprintf("[mycpu-coremark] crc_valid=%u crc_error=%u\n",
               crc_valid, crc_error);
    rt_kprintf("[mycpu-coremark] iterations=%u score_x1000=%u score_valid=%u\n",
               iterations, score_x1000, score_valid);

    mycpu_coremark_signature[1] = iterations;
    mycpu_coremark_signature[2] = crc_valid;
    mycpu_coremark_signature[3] = (rt_uint32_t)cycles;
    mycpu_coremark_signature[4] = score_x1000;
    mycpu_coremark_signature[5] = score_valid;
    mycpu_coremark_signature[6] = crc_error;
    mycpu_coremark_signature[7] = pass;
}

int coremark(int argc, char **argv)
{
    rt_uint32_t iterations = RTTHREAD_COREMARK_ITERATIONS;
    rt_uint32_t smoke_mode = 0;
    CORE_TICKS cycles;
    rt_uint32_t crc_valid;
    rt_uint32_t crc_error;
    rt_uint32_t pass;

    if (coremark_busy)
    {
        mycpu_led_write(CM_MARK_BUSY);
        rt_kprintf("[mycpu-coremark] busy\n");
        return -RT_EBUSY;
    }

    if (argc >= 2)
    {
        if (cm_streq(argv[1], "smoke"))
        {
            smoke_mode = 1;
            iterations = 10;
            if (argc >= 3 && !cm_parse_u32(argv[2], &iterations))
            {
                rt_kprintf("usage: coremark [smoke [iterations]|score|perf|iterations]\n");
                return -RT_ERROR;
            }
        }
        else if (cm_streq(argv[1], "score") || cm_streq(argv[1], "perf"))
        {
            smoke_mode = 0;
        }
        else if (!cm_parse_u32(argv[1], &iterations))
        {
            rt_kprintf("usage: coremark [smoke [iterations]|score|perf|iterations]\n");
            return -RT_ERROR;
        }
    }

    coremark_busy = 1;
    coremark_port_reset();
    cm_set_seeds(smoke_mode, iterations);

    mycpu_led_write(CM_MARK_START);
    mycpu_seg_write(iterations);
    mycpu_coremark_signature[0] = CM_MARK_START;

    rt_kprintf("[mycpu-coremark] start mode=%s iterations=%u\n",
               smoke_mode ? "smoke" : "score", iterations);

    coremark_main();

    cycles = coremark_port_get_elapsed_ticks();
    crc_valid = coremark_port_is_validated();
    crc_error = coremark_port_has_error();
    pass = crc_valid && !crc_error;

    cm_print_result(iterations, smoke_mode, cycles, crc_valid, crc_error, pass);

    if (pass)
    {
        mycpu_led_write(CM_MARK_PASS);
        mycpu_seg_write(mycpu_coremark_signature[4]);
        mycpu_coremark_signature[0] = CM_MARK_PASS;
        rt_kprintf("[mycpu-coremark] PASS\n");
    }
    else
    {
        mycpu_led_write(CM_MARK_FAIL);
        mycpu_seg_write(coremark_port_duration_too_short() ? 0xbad00010u : 0xbad00001u);
        mycpu_coremark_signature[0] = CM_MARK_FAIL;
        rt_kprintf("[mycpu-coremark] FAIL\n");
    }

    coremark_busy = 0;
    return pass ? 0 : -RT_ERROR;
}
MSH_CMD_EXPORT(coremark, run CoreMark benchmark);

#if RTTHREAD_COREMARK_AUTORUN
static void coremark_autorun_entry(void *parameter)
{
    char *argv[] = { "coremark", "smoke", "10" };

    (void)parameter;
    coremark(3, argv);
}
#endif

int main(void)
{
    mycpu_led_write(CM_MARK_READY);
    mycpu_seg_write(0);
    rt_kprintf("\nRT-Thread CoreMark shell ready. Type: coremark\n");

#if RTTHREAD_COREMARK_AUTORUN
    rt_thread_t thread = rt_thread_create("cmauto",
                                          coremark_autorun_entry,
                                          RT_NULL,
                                          8192,
                                          8,
                                          20);
    if (thread)
    {
        rt_thread_startup(thread);
    }
    else
    {
        mycpu_led_write(CM_MARK_FAIL);
        rt_kprintf("[mycpu-coremark] autorun thread create failed\n");
    }
#endif

    return 0;
}
