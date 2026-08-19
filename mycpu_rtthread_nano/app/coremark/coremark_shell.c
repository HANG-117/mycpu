#include <rtthread.h>

#include "board.h"
#include "coremark.h"
#include "finsh.h"

#ifndef RTTHREAD_COREMARK_ITERATIONS
#define RTTHREAD_COREMARK_ITERATIONS 18000
#endif

#ifndef COREMARK_TICKS_PER_SECOND
#define COREMARK_TICKS_PER_SECOND MYCPU_TIME_FREQ_HZ
#endif

#define CM_MARK_READY 0xc0de0050u
#define CM_MARK_START MYCPU_COREMARK_LED_START
#define CM_MARK_PASS  MYCPU_COREMARK_LED_PASS
#define CM_MARK_FAIL  MYCPU_COREMARK_LED_FAIL
#define CM_MARK_BUSY  MYCPU_COREMARK_LED_BUSY

extern volatile ee_s32 seed1_volatile;
extern volatile ee_s32 seed2_volatile;
extern volatile ee_s32 seed3_volatile;
extern volatile ee_s32 seed4_volatile;
extern volatile ee_s32 seed5_volatile;
extern ee_u32 default_num_contexts;
extern int coremark_main(void);
extern char rt_hw_console_getchar(void);

RT_USED volatile rt_uint32_t mycpu_coremark_signature[8];

static volatile rt_uint32_t coremark_busy;
static char coremark_team_id[32] = "NO_ID";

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

    if (!text || !*text)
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

static int cm_set_team_id(const char *text)
{
    rt_size_t length = 0;

    if (!text || !*text)
    {
        return 0;
    }

    while (text[length])
    {
        if (length >= sizeof(coremark_team_id) - 1 ||
            text[length] < 32 || text[length] > 126)
        {
            return 0;
        }
        length++;
    }

    rt_memcpy(coremark_team_id, text, length);
    coremark_team_id[length] = '\0';
    return 1;
}

/* The competition package reads the Team ID from the console immediately
 * before CoreMark.  Keep that behavior, but yield while waiting so the MSH
 * thread does not busy-spin and starve lower-priority RT-Thread work. */
static void cm_read_team_id(void)
{
    int character;
    int pending = -1;
    rt_size_t length = 0;

    coremark_team_id[0] = '\0';

    /* Consume the CR/LF left by the MSH command.  Preserve an ID character if
     * the user has already started typing. */
    rt_thread_mdelay(20);
    while ((character = (int)rt_hw_console_getchar()) >= 0)
    {
        if (character == '\r' || character == '\n')
        {
            continue;
        }
        pending = character;
        break;
    }

    rt_kprintf("\n========================================\n");
    rt_kprintf("Please enter your Team ID and press Enter:\n");
    rt_kprintf("team id: ");

    for (;;)
    {
        if (pending >= 0)
        {
            character = pending;
            pending = -1;
        }
        else
        {
            character = (int)rt_hw_console_getchar();
            if (character < 0)
            {
                rt_thread_mdelay(1);
                continue;
            }
        }

        if (character == '\r' || character == '\n')
        {
            rt_kprintf("\n");
            break;
        }

        if (character == '\b' || character == 127)
        {
            if (length > 0)
            {
                length--;
                coremark_team_id[length] = '\0';
                rt_kprintf("\b \b");
            }
            continue;
        }

        if (character >= 32 && character <= 126)
        {
            if (length < sizeof(coremark_team_id) - 1)
            {
                coremark_team_id[length++] = (char)character;
                coremark_team_id[length] = '\0';
                rt_kprintf("%c", character);
            }
        }
    }

    if (length == 0)
    {
        (void)cm_set_team_id("NO_ID");
    }

    rt_kprintf("Team ID locked: %s\n", coremark_team_id);
    rt_kprintf("Starting CoreMark, please wait...\n");
    rt_kprintf("========================================\n\n");
}

static void cm_print_usage(void)
{
    rt_kprintf("usage: coremark [--id TEAM_ID] "
               "[smoke [iterations]|score|perf|iterations]\n");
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

static rt_uint32_t cm_per_second_x1000(rt_uint32_t iterations,
                                       CORE_TICKS elapsed_ticks)
{
    ee_u64 numerator;

    if (!iterations || !elapsed_ticks)
    {
        return 0;
    }
    numerator = (ee_u64)iterations * (ee_u64)COREMARK_TICKS_PER_SECOND * 1000u;
    return (rt_uint32_t)(numerator / elapsed_ticks);
}

static rt_uint32_t cm_per_mhz_x1000(rt_uint32_t iterations,
                                    CORE_TICKS elapsed_cpu_cycles)
{
    ee_u64 numerator;

    if (!iterations || !elapsed_cpu_cycles)
    {
        return 0;
    }

    // CoreMark/MHz = iterations * 1,000,000 / elapsed CPU cycles.
    // Keep three decimal places without floating-point support.
    numerator = (ee_u64)iterations * 1000000000ULL;
    return (rt_uint32_t)(numerator / elapsed_cpu_cycles);
}

static void cm_print_result(rt_uint32_t iterations,
                            rt_uint32_t smoke_mode,
                            CORE_TICKS elapsed_ticks,
                            CORE_TICKS elapsed_cpu_cycles,
                            rt_uint32_t crc_valid,
                            rt_uint32_t crc_error,
                            rt_uint32_t pass)
{
    rt_uint32_t score_x1000 = cm_per_second_x1000(iterations, elapsed_ticks);
    rt_uint32_t cm_mhz_x1000 = cm_per_mhz_x1000(iterations,
                                                elapsed_cpu_cycles);
    rt_uint32_t score_valid = 0;

    if (!smoke_mode && pass &&
        elapsed_ticks >= (CORE_TICKS)COREMARK_TICKS_PER_SECOND * 10u)
    {
        score_valid = 1;
    }

    rt_kprintf("[mycpu-coremark] time_ticks_hi=0x%08x time_ticks_lo=0x%08x\n",
               (rt_uint32_t)(elapsed_ticks >> 32),
               (rt_uint32_t)elapsed_ticks);
    rt_kprintf("[mycpu-coremark] cpu_cycles_hi=0x%08x cpu_cycles_lo=0x%08x\n",
               (rt_uint32_t)(elapsed_cpu_cycles >> 32),
               (rt_uint32_t)elapsed_cpu_cycles);
    rt_kprintf("CoreMark/Sec     : %u.%03u\n",
               score_x1000 / 1000u, score_x1000 % 1000u);
    rt_kprintf("CoreMark/MHz     : %u.%03u\n",
               cm_mhz_x1000 / 1000u, cm_mhz_x1000 % 1000u);
    rt_kprintf("[mycpu-coremark] crc_valid=%u crc_error=%u\n",
               crc_valid, crc_error);
    rt_kprintf("[mycpu-coremark] iterations=%u score_x1000=%u cm_mhz_x1000=%u score_valid=%u\n",
               iterations, score_x1000, cm_mhz_x1000, score_valid);

    mycpu_coremark_signature[1] = iterations;
    mycpu_coremark_signature[2] = crc_valid;
    mycpu_coremark_signature[3] = (rt_uint32_t)elapsed_ticks;
    mycpu_coremark_signature[4] = score_x1000;
    mycpu_coremark_signature[5] = score_valid;
    mycpu_coremark_signature[6] = crc_error;
    mycpu_coremark_signature[7] = pass;
}

int coremark(int argc, char **argv)
{
    rt_uint32_t requested_iterations = RTTHREAD_COREMARK_ITERATIONS;
    rt_uint32_t actual_iterations;
    rt_uint32_t smoke_mode = 0;
    CORE_TICKS elapsed_ticks;
    CORE_TICKS elapsed_cpu_cycles;
    rt_uint32_t crc_valid;
    rt_uint32_t crc_error;
    rt_uint32_t pass;
    int argument = 1;
    int team_id_from_argument = 0;

    if (coremark_busy)
    {
        mycpu_led_write(CM_MARK_BUSY);
        rt_kprintf("[mycpu-coremark] busy\n");
        return -RT_EBUSY;
    }

    if (argc >= 2 && cm_streq(argv[1], "--id"))
    {
        if (argc < 3 || !cm_set_team_id(argv[2]))
        {
            cm_print_usage();
            rt_kprintf("TEAM_ID must contain 1..31 printable characters.\n");
            return -RT_ERROR;
        }
        team_id_from_argument = 1;
        argument = 3;
    }

    if (argument < argc)
    {
        if (cm_streq(argv[argument], "smoke"))
        {
            smoke_mode = 1;
            requested_iterations = 10;
            argument++;
            if (argument < argc &&
                !cm_parse_u32(argv[argument], &requested_iterations))
            {
                cm_print_usage();
                return -RT_ERROR;
            }
            if (argument < argc)
            {
                argument++;
            }
        }
        else if (cm_streq(argv[argument], "score") ||
                 cm_streq(argv[argument], "perf"))
        {
            smoke_mode = 0;
            argument++;
        }
        else if (!cm_parse_u32(argv[argument], &requested_iterations))
        {
            cm_print_usage();
            return -RT_ERROR;
        }
        else
        {
            argument++;
        }
    }

    if (argument != argc || requested_iterations == 0)
    {
        cm_print_usage();
        return -RT_ERROR;
    }

    if (!team_id_from_argument)
    {
        cm_read_team_id();
    }

    coremark_busy = 1;
    coremark_port_reset();
    cm_set_seeds(smoke_mode, requested_iterations);

    mycpu_seg_write(requested_iterations);
    mycpu_coremark_signature[0] = CM_MARK_START;
    rt_kprintf("[mycpu-coremark] start mode=%s iterations=%u\n",
               smoke_mode ? "smoke" : "score", requested_iterations);
    rt_kprintf("[mycpu-coremark] timer=csr_time_50mhz ticks_per_second=%u\n",
               (rt_uint32_t)COREMARK_TICKS_PER_SECOND);
    rt_kprintf("CoreMark Team ID: %s\n", coremark_team_id);

    coremark_main();

    rt_kprintf("CoreMark Team ID: %s\n", coremark_team_id);

    elapsed_ticks = coremark_port_get_elapsed_ticks();
    elapsed_cpu_cycles = coremark_port_get_elapsed_cpu_cycles();
    actual_iterations = coremark_port_get_iterations();
    if (!actual_iterations)
    {
        actual_iterations = requested_iterations;
    }
    crc_valid = coremark_port_is_validated();
    crc_error = coremark_port_has_error();
    pass = crc_valid && !crc_error;

    cm_print_result(actual_iterations, smoke_mode, elapsed_ticks,
                    elapsed_cpu_cycles,
                    crc_valid, crc_error, pass);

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

int main(void)
{
    mycpu_led_write(CM_MARK_READY);
    mycpu_seg_write(0);

    // Print the readiness message once at boot.  FinSH prints its own prompt
    // and remains ready for a later terminal connection.
    rt_kprintf("\nRT-Thread CoreMark shell ready. Type: coremark\n");

    return 0;
}
