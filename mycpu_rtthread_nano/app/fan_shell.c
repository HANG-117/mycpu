#include <rtthread.h>

#include "board.h"
#include "finsh.h"

static int fan_streq(const char *lhs, const char *rhs)
{
    while (*lhs && *rhs && *lhs == *rhs)
    {
        lhs++;
        rhs++;
    }
    return *lhs == *rhs;
}

static int fan_parse_percent(const char *text, rt_uint32_t *value)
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
        if (parsed > 100u)
        {
            return 0;
        }
        text++;
    }

    *value = parsed;
    return 1;
}

static void fan_print_x10(const char *name, rt_int32_t value, const char *unit)
{
    rt_uint32_t mag;

    if (value < 0)
    {
        mag = (rt_uint32_t)(-value);
        rt_kprintf("%s=-%u.%u%s", name, mag / 10u, mag % 10u, unit);
    }
    else
    {
        mag = (rt_uint32_t)value;
        rt_kprintf("%s=%u.%u%s", name, mag / 10u, mag % 10u, unit);
    }
}

static void fan_print_status(void)
{
    rt_uint32_t status = MYCPU_REG32(MYCPU_MMIO_FAN_STATUS);
    rt_uint32_t duty =
        (status >> MYCPU_FAN_STATUS_DUTY_SHIFT) & 0xffu;
    rt_int32_t temp_x10 =
        (rt_int32_t)MYCPU_REG32(MYCPU_MMIO_FAN_TEMP_X10);
    rt_uint32_t hum_x10 =
        MYCPU_REG32(MYCPU_MMIO_FAN_HUM_X10) & 0xffffu;

    rt_kprintf("[fan] mode=%s duty=%u%% sensor=%s i2c=%s ",
               (status & MYCPU_FAN_STATUS_MANUAL) ? "MANUAL" : "AUTO",
               duty,
               (status & MYCPU_FAN_STATUS_SENSOR_VALID) ? "valid" : "invalid",
               (status & MYCPU_FAN_STATUS_I2C_ERROR) ? "error" : "ok");
    fan_print_x10("temp", temp_x10, "C");
    rt_kprintf(" ");
    fan_print_x10("hum", (rt_int32_t)hum_x10, "%");
    rt_kprintf("\n");
}

int fan(int argc, char **argv)
{
    rt_uint32_t duty;

    if (argc == 2 && fan_streq(argv[1], "auto"))
    {
        mycpu_fan_auto();
        rt_kprintf("[fan] auto mode\n");
        fan_print_status();
        return 0;
    }

    if (argc == 3 && fan_streq(argv[1], "manual"))
    {
        if (!fan_parse_percent(argv[2], &duty))
        {
            rt_kprintf("usage: fan auto | fan manual <0-100> | fan status\n");
            return -RT_ERROR;
        }
        mycpu_fan_manual(duty);
        rt_kprintf("[fan] manual duty=%u%%\n", duty);
        fan_print_status();
        return 0;
    }

    if (argc == 2 && fan_streq(argv[1], "status"))
    {
        fan_print_status();
        return 0;
    }

    rt_kprintf("usage: fan auto | fan manual <0-100> | fan status\n");
    return -RT_ERROR;
}
MSH_CMD_EXPORT(fan, control fan mode and duty);
