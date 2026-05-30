// ==============================================================================
// test_memmove.c - 内存重叠搬运与 Store Buffer 压力测试
// 测试重点：内存区域重叠时的搬运方向、Store-Load 数据一致性、
//          前向/后向复制、部分字写入、字节/半字/字混合搬运
// ==============================================================================

#include <stdint.h>

#pragma GCC push_options
#pragma GCC optimize ("O0")

uint8_t  buf8[256];
uint32_t buf32[128];

// ==========================================
// 1. memmove 前向复制 (dst < src, 低地址 -> 高地址)
// ==========================================
void memmove_forward(uint8_t* buf, int dst_off, int src_off, int len) {
    // dst < src: 从前向后复制安全
    for (int i = 0; i < len; i++) {
        buf[dst_off + i] = buf[src_off + i];
    }
}

// ==========================================
// 2. memmove 后向复制 (dst > src, 高地址 -> 低地址)
// ==========================================
void memmove_backward(uint8_t* buf, int dst_off, int src_off, int len) {
    // dst > src: 从后向前复制安全
    for (int i = len - 1; i >= 0; i--) {
        buf[dst_off + i] = buf[src_off + i];
    }
}

// ==========================================
// 3. 32-bit 重叠搬运 (字粒度)
// ==========================================
void memmove32_forward(uint32_t* buf, int dst_off, int src_off, int len) {
    for (int i = 0; i < len; i++) {
        buf[dst_off + i] = buf[src_off + i];
    }
}

void memmove32_backward(uint32_t* buf, int dst_off, int src_off, int len) {
    for (int i = len - 1; i >= 0; i--) {
        buf[dst_off + i] = buf[src_off + i];
    }
}

// ==========================================
// 4. 写后立即读 (同一地址 Store-Load 前递)
// ==========================================
int test_same_addr_forward() {
    volatile uint32_t arr[32];

    // 写后立即读，同一地址
    arr[0] = 0x12345678;
    if (arr[0] != 0x12345678) return 0;

    arr[0] = 0xDEADBEEF;
    arr[1] = 0xCAFEBABE;
    if (arr[0] != 0xDEADBEEF) return 0;
    if (arr[1] != 0xCAFEBABE) return 0;

    // 写后立即读，相邻地址
    arr[5] = 100;
    arr[6] = 200;
    if (arr[5] != 100 || arr[6] != 200) return 0;

    // 字节写后字读 (部分更新)
    arr[10] = 0xFFFFFFFF;
    *(volatile uint8_t*)&arr[10] = 0x00;  // 只清零低字节
    if (arr[10] != 0xFFFFFF00) return 0;

    // 半字写后字读
    arr[11] = 0xFFFFFFFF;
    *(volatile uint16_t*)&arr[11] = 0x0000;  // 只清零低半字
    if (arr[11] != 0xFFFF0000) return 0;

    // 字写后字节读
    arr[12] = 0xABCD1234;
    uint8_t b0 = *(volatile uint8_t*)&arr[12];
    uint8_t b1 = *((volatile uint8_t*)&arr[12] + 1);
    uint8_t b2 = *((volatile uint8_t*)&arr[12] + 2);
    uint8_t b3 = *((volatile uint8_t*)&arr[12] + 3);
    if (b0 != 0x34 || b1 != 0x12 || b2 != 0xCD || b3 != 0xAB) return 0;

    return 1;
}

// ==========================================
// 5. Store Buffer 压力 (连续 Store 不读)
// ==========================================
int test_store_burst() {
    volatile uint32_t arr[128];

    // 连续 128 个 Store (不插入 Load)
    for (int i = 0; i < 128; i++) {
        arr[i] = (uint32_t)(i * 0x01010101);
    }

    // 验证所有写入
    for (int i = 0; i < 128; i++) {
        if (arr[i] != (uint32_t)(i * 0x01010101)) return 0;
    }

    return 1;
}

// ==========================================
// 6. 混合宽度读写
// ==========================================
int test_mixed_width() {
    volatile uint32_t arr[16];

    // 初始化
    for (int i = 0; i < 16; i++) arr[i] = 0;

    // 不同宽度混合写入
    arr[0] = 0xDEADBEEF;                     // SW
    *(volatile uint16_t*)&arr[1] = 0xABCD;    // SH
    *(volatile uint8_t*)&arr[2] = 0x12;       // SB
    arr[3] = 0x12345678;                     // SW
    *(volatile uint16_t*)(&arr[4]) = 0xFEDC;  // SH
    *(volatile uint8_t*)(&arr[5]) = 0x9A;     // SB

    // 不同宽度混合读取验证
    if (arr[0] != 0xDEADBEEF) return 0;
    if (*(volatile uint16_t*)&arr[1] != 0xABCD) return 0;
    if (*(volatile uint8_t*)&arr[2] != 0x12) return 0;
    if (arr[3] != 0x12345678) return 0;
    if (*(volatile uint16_t*)(&arr[4]) != 0xFEDC) return 0;
    if (*(volatile uint8_t*)(&arr[5]) != 0x9A) return 0;

    // 相邻区域不互相干扰
    if (arr[0] != 0xDEADBEEF) return 0;
    if (arr[3] != 0x12345678) return 0;

    return 1;
}

// ==========================================
// 7. 滑动窗口复制 (增量重叠搬运)
// ==========================================
int test_sliding_window() {
    uint8_t buf[100];

    // 初始化
    for (int i = 0; i < 100; i++) buf[i] = (uint8_t)i;

    // 滑动窗口: 每次将 [i] 复制到 [i+1]，模拟 memmove 增量
    // 向前滑: 从后向前复制
    for (int shift = 1; shift <= 10; shift++) {
        // 将 buf[0..89] 移动到 buf[shift..shift+89]
        for (int i = 89; i >= 0; i--) {
            buf[i + shift] = buf[i];
        }
    }

    // 最后一个 shift 后，buf[0..9] 是原始的 buf[0..9]
    // buf[10] = buf[0], buf[11] = buf[1], ...
    // 验证部分位置
    if (buf[10] != 0) return 0;  // buf[10] 来自 buf[0]
    if (buf[20] != 10) return 0; // buf[20] 来自 buf[10]
    if (buf[0] != 0) return 0;   // 头部未变

    return 1;
}

// ==========================================
// 8. 批量内存清零后验证
// ==========================================
int test_bulk_zero() {
    volatile uint32_t arr[256];

    // 填充垃圾值
    for (int i = 0; i < 256; i++) arr[i] = 0xFFFFFFFF;

    // 清零
    for (int i = 0; i < 256; i++) arr[i] = 0;

    // 验证全零
    for (int i = 0; i < 256; i++) {
        if (arr[i] != 0) return 0;
    }

    return 1;
}

// ==========================================
// 主测试
// ==========================================
int main() {
    int passed = 1;

    // --- 测试 1: 前向重叠复制 ---
    for (int i = 0; i < 256; i++) buf8[i] = (uint8_t)i;
    memmove_forward(buf8, 10, 0, 50);  // 复制 [0..49] -> [10..59]
    for (int i = 0; i < 50; i++) {
        if (buf8[10 + i] != (uint8_t)i) { passed = 0; break; }
    }
    // 尾部不应被修改
    for (int i = 60; i < 100; i++) {
        if (buf8[i] != (uint8_t)i) { passed = 0; break; }
    }

    // --- 测试 2: 后向重叠复制 ---
    for (int i = 0; i < 256; i++) buf8[i] = (uint8_t)i;
    memmove_backward(buf8, 20, 0, 50);  // 复制 [0..49] -> [20..69]
    for (int i = 0; i < 50; i++) {
        if (buf8[20 + i] != (uint8_t)i) { passed = 0; break; }
    }

    // --- 测试 3: 32-bit 重叠复制 ---
    for (int i = 0; i < 128; i++) buf32[i] = (uint32_t)(i * 100);
    memmove32_forward(buf32, 5, 0, 30);
    for (int i = 0; i < 30; i++) {
        if (buf32[5 + i] != (uint32_t)(i * 100)) { passed = 0; break; }
    }

    for (int i = 0; i < 128; i++) buf32[i] = (uint32_t)(i * 100);
    memmove32_backward(buf32, 5, 0, 30);
    for (int i = 0; i < 30; i++) {
        if (buf32[5 + i] != (uint32_t)(i * 100)) { passed = 0; break; }
    }

    // --- 测试 4-8 ---
    if (!test_same_addr_forward()) passed = 0;
    if (!test_store_burst())       passed = 0;
    if (!test_mixed_width())       passed = 0;
    if (!test_sliding_window())    passed = 0;
    if (!test_bulk_zero())         passed = 0;

    // --- 结果 ---
    if (passed) {
        __asm__ volatile ("li gp, 1");
    } else {
        __asm__ volatile ("li gp, 2");
    }

    __asm__ volatile (
        "li a7, 93\n"
        "li a0, 0\n"
        "ecall"
    );
    while(1);
    return 0;
}

#pragma GCC pop_options
