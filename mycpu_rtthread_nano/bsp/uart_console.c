#include <rtthread.h>
#include "board.h"

// 获取串口状态
static rt_uint32_t uart_status(void)
{
    return MYCPU_REG32(MYCPU_MMIO_UART_STATUS);
}

// 基础单字符发送函数
static void uart_putc(char ch)
{
    // 改为判断 Bit 1 (TX_BUSY)：只要 TX_BUSY 为 1 就等待。
    // 在 Difftest 影子 RAM 读到 0 时，Bit 1 为 0，可以直接通过！
    while (MYCPU_REG32(MYCPU_MMIO_UART_STATUS) & MYCPU_UART_STATUS_TX_BUSY)
    {
        __asm__ volatile ("nop");
    }

    MYCPU_REG32(MYCPU_MMIO_UART_TXDATA) = (rt_uint32_t)(rt_uint8_t)ch;
}
// RT-Thread 控制台打印输出接口 (rt_kprintf 底层)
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

// RT-Thread FinSH/MSH 获取控制台输入接口 (非阻塞式)
char rt_hw_console_getchar(void)
{
    int ch = -1;

    // 检查 Bit 0 (RX_VALID) 是否有有效数据
    if (uart_status() & MYCPU_UART_STATUS_RX_VALID)
    {
        // 读取 RXDATA 寄存器。
        // perip_bridge 硬件会自动检测到对 0x80200064 的读操作，
        // 并将 uart_rx_valid_q 拉低，无需软件额外清标志！
        ch = (int)(MYCPU_REG32(MYCPU_MMIO_UART_RXDATA) & 0xffu);
    }

    return ch; // 如果无数据，必须返回 -1 给 MSH 线程
}