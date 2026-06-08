/**
 * led_test.c — LED + 数码管 + 拨码开关综合测试
 *
 * 地址映射（来自 perip_bridge.sv）：
 *   0x80200000  SW0   拨码开关低 32 位（只读）
 *   0x80200004  SW1   拨码开关高 32 位（只读）
 *   0x80200010  KEY   按键输入    [7:0]（只读）
 *   0x80200020  SEG   数码管显示  [31:0]（只写）
 *   0x80200040  LED   LED 输出    [31:0]，每 bit 控制一个 LED（只写）
 *
 * 测试步骤（在仿真波形 virtual_led_output / virtual_seg_output 信号里观察）：
 *   Step 1: 全部 LED 亮（0xFFFFFFFF）
 *   Step 2: 奇数位亮（0xAAAAAAAA）
 *   Step 3: 偶数位亮（0x55555555）
 *   Step 4: 把拨码开关 SW0 的值镜像到 LED
 *   Step 5: 数码管显示 1234
 *   Step 6: 数码管显示 SW0 的低 16 位
 *   Step 7: LED 全灭，结束
 */

#include <stdint.h>

/* ===================== 外设地址定义 ===================== */
#define SW0_ADDR  ((volatile uint32_t*)0x80200000U)
#define SW1_ADDR  ((volatile uint32_t*)0x80200004U)
#define KEY_ADDR  ((volatile uint32_t*)0x80200010U)
#define SEG_ADDR  ((volatile uint32_t*)0x80200020U)
#define LED_ADDR  ((volatile uint32_t*)0x80200040U)

/* ===================== 简单延迟（防止波形太密） ===================== */
static void delay(volatile int n) {
    while (n-- > 0);
}

/* ===================== 主函数 ===================== */
int main(void) {
    uint32_t sw_val;

    /* Step 1: 全亮 */
    *LED_ADDR = 0xFFFFFFFFU;
    delay(200);

    /* Step 2: 奇数位亮（bit1, bit3, bit5 ... = 0xAAAAAAAA） */
    *LED_ADDR = 0xAAAAAAAAU;
    delay(200);

    /* Step 3: 偶数位亮（bit0, bit2, bit4 ... = 0x55555555） */
    *LED_ADDR = 0x55555555U;
    delay(200);

    /* Step 4: 把拨码开关 SW0 镜像到 LED */
    sw_val    = *SW0_ADDR;
    *LED_ADDR = sw_val;
    delay(200);

    /* Step 5: 数码管显示 1234 */
    *SEG_ADDR = 1234U;
    delay(200);

    /* Step 6: 数码管显示 SW0 低 16 位 */
    *SEG_ADDR = (*SW0_ADDR) & 0xFFFFU;
    delay(200);

    /* Step 7: LED 全灭 */
    *LED_ADDR = 0x00000000U;
    delay(100);

    /* ===================== 测试通过：gp = 1 ===================== */
    __asm__ volatile ("li gp, 1");

    /* ===================== 触发仿真器退出 ===================== */
    __asm__ volatile (
        "li a7, 93\n"
        "li a0, 0\n"
        "ecall"
    );

    while (1);
    return 0;
}
