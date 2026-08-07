#ifndef __BOARD_H__
#define __BOARD_H__

#include <rtthread.h>

// 1. 寄存器读写辅助宏
#define MYCPU_REG32(addr)  (*(volatile rt_uint32_t *)(addr))

// 2. CPU 主频
#define MYCPU_CPU_FREQ_HZ         200000000UL     // 200 MHz

// 3. 板级外设 MMIO 地址 (与 perip_bridge.sv 对齐)
#define MYCPU_MMIO_SW0            0x80200000UL
#define MYCPU_MMIO_SW1            0x80200004UL
#define MYCPU_MMIO_KEY            0x80200010UL
#define MYCPU_MMIO_SEG            0x80200020UL    // 数码管
#define MYCPU_MMIO_LED            0x80200040UL    // LED
#define MYCPU_MMIO_CNT            0x80200050UL    // 计数器

#define MYCPU_MMIO_UART_TXDATA    0x80200060UL
#define MYCPU_MMIO_UART_RXDATA    0x80200064UL
#define MYCPU_MMIO_UART_STATUS    0x80200068UL

// 4. CLINT 定时器地址 (与 rtl/soc/clint_timer.sv 默认参数对齐)
#define MYCPU_CLINT_MSIP          0x02000000UL
#define MYCPU_CLINT_MTIMECMP      0x02004000UL
#define MYCPU_CLINT_MTIME         0x0200BFF8UL
// 5. UART 状态标志掩码
#define MYCPU_UART_STATUS_RX_VALID (1u << 0)
#define MYCPU_UART_STATUS_TX_BUSY  (1u << 1)
#define MYCPU_UART_STATUS_TX_READY (1u << 2)

// 6. 函数原型声明
void mycpu_led_write(rt_uint32_t val);
void mycpu_seg_write(rt_uint32_t val);
rt_uint32_t mycpu_sw_read(void);

int  rt_hw_tick_init(void);    // 修正返回值为 int
void rt_hw_us_delay(rt_uint32_t us);
void mycpu_board_fault(rt_uint32_t mcause, rt_uint32_t mepc);

#endif /* __BOARD_H__ */
