#ifndef MYCPU_BOARD_H__
#define MYCPU_BOARD_H__

#include <rtthread.h>

#define MYCPU_IROM_BASE       0x80000000u
#define MYCPU_IROM_SIZE       0x00010000u
#define MYCPU_DRAM_BASE       0x80100000u
#define MYCPU_DRAM_SIZE       0x00040000u

#define MYCPU_CLINT_MSIP      0x02000000u
#define MYCPU_CLINT_MTIMECMP  0x02004000u
#define MYCPU_CLINT_MTIME     0x0200BFF8u

#define MYCPU_MMIO_SEG        0x80200020u
#define MYCPU_MMIO_LED        0x80200040u
#define MYCPU_MMIO_UART_TXDATA 0x80200060u
#define MYCPU_MMIO_UART_RXDATA 0x80200064u
#define MYCPU_MMIO_UART_STATUS 0x80200068u

#define MYCPU_UART_STATUS_RX_VALID 0x1u
#define MYCPU_UART_STATUS_TX_BUSY  0x2u
#define MYCPU_UART_STATUS_TX_READY 0x4u

#ifndef MYCPU_CPU_FREQ_HZ
#define MYCPU_CPU_FREQ_HZ     200000000u
#endif

#ifndef MYCPU_SIM_DIFFTEST
#define MYCPU_SIM_DIFFTEST    0
#endif

#define MYCPU_REG32(addr)     (*(volatile rt_uint32_t *)(addr))

void mycpu_led_write(rt_uint32_t value);
void mycpu_seg_write(rt_uint32_t value);
void mycpu_board_fault(rt_ubase_t mcause, rt_ubase_t mepc);
int rt_hw_tick_init(void);
void rt_hw_tick_isr(void);

#endif
