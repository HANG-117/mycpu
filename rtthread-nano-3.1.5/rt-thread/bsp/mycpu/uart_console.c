#include <rtthread.h>

#include "board.h"

static rt_uint32_t uart_status(void)
{
    return MYCPU_REG32(MYCPU_MMIO_UART_STATUS);
}

static void uart_putc(char ch)
{
    while ((uart_status() & MYCPU_UART_STATUS_TX_READY) == 0)
    {
        __asm__ volatile ("nop");
    }

    MYCPU_REG32(MYCPU_MMIO_UART_TXDATA) = (rt_uint32_t)(rt_uint8_t)ch;
}

void rt_hw_console_output(const char *str)
{
    while (*str)
    {
        if (*str == '\n')
        {
            uart_putc('\r');
        }
        uart_putc(*str++);
    }
}

char rt_hw_console_getchar(void)
{
    while ((uart_status() & MYCPU_UART_STATUS_RX_VALID) == 0)
    {
        rt_thread_mdelay(1);
    }

    return (char)(MYCPU_REG32(MYCPU_MMIO_UART_RXDATA) & 0xffu);
}
