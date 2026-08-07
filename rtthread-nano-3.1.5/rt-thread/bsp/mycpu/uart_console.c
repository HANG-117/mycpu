#include <rtthread.h>
#include "board.h"

static rt_uint32_t uart_status(void)
{
    return MYCPU_REG32(MYCPU_MMIO_UART_STATUS);
}

static void uart_putc(char ch)
{
    // 等待 TX 准备就绪（假设 MYCPU_UART_STATUS_TX_READY 为 1 表示空闲）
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

/**
 * RT-Thread FinSH / msh 线程获取字符接口
 */
char rt_hw_console_getchar(void)
{
    int ch = -1;

    // 采用非阻塞/低延迟检查：若 RX 标志有效则读取数据，否则返回 -1
    // 如果你的 msh 框架需要阻塞式，直接用 while 循环 nop 即可，绝不要加 mdelay
    if (uart_status() & MYCPU_UART_STATUS_RX_VALID)
    {
        ch = (int)(MYCPU_REG32(MYCPU_MMIO_UART_RXDATA) & 0xffu);
    }
    else
    {
        // 告诉 FinSH 当前没有接收到字符
        ch = -1; 
    }

    return ch;
}