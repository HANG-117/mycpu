#ifndef __BOARD_H__
#define __BOARD_H__

#include <rtthread.h>

// 1. 寄存器读写辅助宏
#define MYCPU_REG32(addr)  (*(volatile rt_uint32_t *)(addr))

// 2. 固定平台时钟：time/timeh、CLINT mtime 都由 50 MHz 参考时钟驱动
#define MYCPU_TIME_FREQ_HZ        50000000UL

// 3. 板级外设 MMIO 地址 (与 perip_bridge.sv 对齐)
#define MYCPU_MMIO_SW0            0x80200000UL
#define MYCPU_MMIO_SW1            0x80200004UL
#define MYCPU_MMIO_KEY            0x80200010UL
#define MYCPU_MMIO_SEG            0x80200020UL    // 数码管
#define MYCPU_MMIO_LED            0x80200040UL    // LED
#define MYCPU_MMIO_CNT            0x80200050UL    // 计数器

// CoreMark LED states.  START and DONE bracket only the measured workload;
// PASS/FAIL are written later, after CoreMark's CRC/result validation.
#define MYCPU_COREMARK_LED_START  0xC0DE0000UL
#define MYCPU_COREMARK_LED_DONE   0xC0DE0002UL
#define MYCPU_COREMARK_LED_PASS   0xC0DE0001UL
#define MYCPU_COREMARK_LED_FAIL   0xBAD0C0DEUL
#define MYCPU_COREMARK_LED_BUSY   0xBAD0B051UL

#define MYCPU_MMIO_UART_TXDATA    0x80200060UL
#define MYCPU_MMIO_UART_RXDATA    0x80200064UL
#define MYCPU_MMIO_UART_STATUS    0x80200068UL

#define MYCPU_MMIO_DIAG_VALID     0x80200070UL
#define MYCPU_MMIO_DIAG_W0        0x80200074UL
#define MYCPU_MMIO_DIAG_W1        0x80200078UL
#define MYCPU_MMIO_DIAG_W2        0x8020007CUL
#define MYCPU_MMIO_DIAG_W3        0x80200080UL
#define MYCPU_MMIO_DIAG_B0        0x80200084UL
#define MYCPU_MMIO_DIAG_B1        0x80200088UL
#define MYCPU_MMIO_DIAG_B2        0x8020008CUL
#define MYCPU_MMIO_DIAG_B3        0x80200090UL
#define MYCPU_MMIO_DIAG_C0        0x80200094UL
#define MYCPU_MMIO_DIAG_C1        0x80200098UL
#define MYCPU_MMIO_DIAG_C2        0x8020009CUL
#define MYCPU_MMIO_DIAG_C3        0x802000A0UL
#define MYCPU_MMIO_DIAG_R0        0x802000A4UL
#define MYCPU_MMIO_DIAG_R4        0x802000A8UL

#define MYCPU_MMIO_FAN_CTRL       0x802000B0UL
#define MYCPU_MMIO_FAN_STATUS     0x802000B4UL
#define MYCPU_MMIO_FAN_TEMP_X10   0x802000B8UL
#define MYCPU_MMIO_FAN_HUM_X10    0x802000BCUL

#define MYCPU_FAN_CTRL_MANUAL     (1u << 0)
#define MYCPU_FAN_CTRL_DUTY_SHIFT 8
#define MYCPU_FAN_STATUS_MANUAL   (1u << 0)
#define MYCPU_FAN_STATUS_SENSOR_VALID (1u << 1)
#define MYCPU_FAN_STATUS_I2C_ERROR    (1u << 2)
#define MYCPU_FAN_STATUS_DUTY_SHIFT   8

// 4. CLINT 定时器地址 (与 rtl/soc/clint_timer.sv 默认参数对齐)
#define MYCPU_CLINT_MSIP          0x02000000UL
#define MYCPU_CLINT_MTIMECMP      0x02004000UL
#define MYCPU_CLINT_MTIME         0x0200BFF8UL
// 5. UART 状态标志掩码
#define MYCPU_UART_STATUS_RX_VALID (1u << 0)
#define MYCPU_UART_STATUS_TX_BUSY  (1u << 1)
#define MYCPU_UART_STATUS_TX_READY (1u << 2)
#define MYCPU_UART_STATUS_HOST_SEEN (1u << 3)

// 6. 函数原型声明
void mycpu_led_write(rt_uint32_t val);
void mycpu_seg_write(rt_uint32_t val);
rt_uint32_t mycpu_sw_read(void);
void mycpu_fan_auto(void);
void mycpu_fan_manual(rt_uint32_t duty_percent);

int  rt_hw_tick_init(void);    // 修正返回值为 int
void rt_hw_us_delay(rt_uint32_t us);
void mycpu_board_fault(rt_uint32_t mcause, rt_uint32_t mepc);

#endif /* __BOARD_H__ */
