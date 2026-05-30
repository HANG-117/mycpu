// ==============================================================================
// test_divtest.c - 乘除法边界与溢出极限测试
// 测试重点：MUL/MULH/MULHU/MULHSU 四种乘法指令、
//          DIV/DIVU/REM/REMU 除法指令、
//          除零行为、INT_MIN/-1 溢出、有符号/无符号边界
// ==============================================================================

#include <stdint.h>

#pragma GCC push_options
#pragma GCC optimize ("O0")

// ==========================================
// 1. MUL 基础测试
// ==========================================
int test_mul_basic() {
    volatile int32_t a, b, c;

    // 正 * 正
    a = 6; b = 7; c = a * b;       if (c != 42) return 0;

    // 正 * 负
    a = 100; b = -3; c = a * b;     if (c != -300) return 0;

    // 负 * 负
    a = -12; b = -5; c = a * b;     if (c != 60) return 0;

    // 零乘法
    a = 0; b = 12345; c = a * b;    if (c != 0) return 0;

    // 大数乘法 (低 32 位)
    a = 65536; b = 65536; c = a * b; // = 2^32 = 0 (低32位)
    if (c != 0) return 0;

    // 边界乘法
    a = 46340; b = 46341;
    // 46340 * 46341 = 2147483940 > INT32_MAX, 会溢出
    // 低32位 = 2147483940 - 2^32 = -2147471356
    c = a * b;
    if (c != (int32_t)0x7FFF6B1C) return 0;

    return 1;
}

// ==========================================
// 2. MULH / MULHU / MULHSU 高32位测试
// 这些用内联汇编直接测试，因为 C 编译器可能不直接映射到这些指令
// ==========================================
int test_mulh() {
    volatile int32_t a, b, high;

    // MULH: 有符号 * 有符号，取高 32 位
    // 0x40000000 * 0x40000000 = 0x1000000000000000
    // 高32位 = 0x10000000
    a = 0x40000000; b = 0x40000000;
    __asm__ volatile (
        "mulh %0, %1, %2"
        : "=r"(high)
        : "r"(a), "r"(b)
    );
    if (high != 0x10000000) return 0;

    // 负数 MULH
    a = -1; b = -1;  // -1 * -1 = 1, 高32位 = 0
    __asm__ volatile (
        "mulh %0, %1, %2"
        : "=r"(high)
        : "r"(a), "r"(b)
    );
    if (high != 0) return 0;

    // MULHU: 无符号 * 无符号，取高 32 位
    uint32_t ua = 0x80000000, ub = 2;
    uint32_t uhigh;
    __asm__ volatile (
        "mulhu %0, %1, %2"
        : "=r"(uhigh)
        : "r"(ua), "r"(ub)
    );
    // 0x80000000 * 2 = 0x100000000, 高32位 = 1
    if (uhigh != 1) return 0;

    // MULHSU: 有符号 * 无符号，取高 32 位
    a = -1;          // 0xFFFFFFFF
    ub = 0xFFFFFFFF;  // 无符号最大值
    // -1 (符号扩展为全1) * 0xFFFFFFFF = 0xFFFFFFFE00000001
    // 高32位 = 0xFFFFFFFE
    __asm__ volatile (
        "mulhsu %0, %1, %2"
        : "=r"(high)
        : "r"(a), "r"(ub)
    );
    if (high != (int32_t)0xFFFFFFFE) return 0;

    return 1;
}

// ==========================================
// 3. DIV/DIVU 除法测试
// ==========================================
int test_div() {
    volatile int32_t a, b, c;

    // DIV: 有符号除法
    a = 100; b = 3;  c = a / b;  if (c != 33)  return 0;  // 向零舍入
    a = -100; b = 3; c = a / b;  if (c != -33) return 0;
    a = 100; b = -3; c = a / b;  if (c != -33) return 0;
    a = -100; b = -3; c = a / b; if (c != 33)  return 0;

    // DIV: 除数为零
    a = 42; b = 0; c = a / b;
    // RISC-V 规范: 除零结果为 -1 (全1)
    if (c != -1) return 0;

    // DIV: INT_MIN / -1 (经典溢出)
    a = (int32_t)0x80000000;  // -2147483648
    b = -1;
    c = a / b;
    // RISC-V 规范: 溢出返回被除数本身
    if (c != (int32_t)0x80000000) return 0;

    // DIVU: 无符号除法
    volatile uint32_t ua, ub, uc;
    ua = 100; ub = 3;  uc = ua / ub; if (uc != 33)  return 0;
    ua = 0xFFFFFFFF; ub = 2; uc = ua / ub; if (uc != 0x7FFFFFFF) return 0;

    // DIVU: 除数为零
    ua = 42; ub = 0; uc = ua / ub;
    // RISC-V 规范: 除零结果为 2^32 - 1 (全1)
    if (uc != 0xFFFFFFFF) return 0;

    return 1;
}

// ==========================================
// 4. REM/REMU 取余测试
// ==========================================
int test_rem() {
    volatile int32_t a, b, c;

    // REM: 有符号取余
    a = 100; b = 3;  c = a % b;  if (c != 1)  return 0;
    a = -100; b = 3; c = a % b;  if (c != -1) return 0;
    a = 100; b = -3; c = a % b;  if (c != 1)  return 0;
    a = -100; b = -3; c = a % b; if (c != -1) return 0;

    // REM: 除数为零
    a = 42; b = 0; c = a % b;
    // RISC-V 规范: 除零结果 = 被除数
    if (c != 42) return 0;

    // REM: INT_MIN % -1
    a = (int32_t)0x80000000; b = -1; c = a % b;
    // RISC-V 规范: 溢出结果 = 0
    if (c != 0) return 0;

    // REMU: 无符号取余
    volatile uint32_t ua, ub, uc;
    ua = 100; ub = 3;  uc = ua % ub; if (uc != 1)  return 0;
    ua = 17;  ub = 5;  uc = ua % ub; if (uc != 2)  return 0;
    ua = 0xFFFFFFFF; ub = 256; uc = ua % ub; if (uc != 255) return 0;

    // REMU: 除数为零
    ua = 42; ub = 0; uc = ua % ub;
    // RISC-V 规范: 除零结果 = 被除数
    if (uc != 42) return 0;

    return 1;
}

// ==========================================
// 5. 乘加密集链 (考验前递)
// ==========================================
int test_mul_chain() {
    volatile int32_t a = 3, b = 7, c = 11, d = 13;
    volatile int32_t r1, r2, r3, r4, r5;

    // 密集乘法链：每一步都依赖前一步结果
    r1 = a * b;        // 21
    r2 = r1 * c;       // 231 (依赖 r1，需要前递)
    r3 = r2 * d;       // 3003 (依赖 r2)
    r4 = r3 * a;       // 9009 (依赖 r3)
    r5 = r4 * b;       // 63063 (依赖 r4)

    if (r1 != 21 || r2 != 231 || r3 != 3003 || r4 != 9009 || r5 != 63063) return 0;

    // 交错乘加
    volatile int32_t x = 2, y = 3, z = 4;
    x = x * y + z;     // 10
    y = x * z - y;     // 37
    z = y * x + z;     // 374
    x = z / y - x;     // 0 (374/37=10, 10-10=0)

    if (x != 0 || y != 37 || z != 374) return 0;

    return 1;
}

// ==========================================
// 主函数
// ==========================================
int main() {
    int passed = 1;

    if (!test_mul_basic())  passed = 0;
    if (!test_mulh())       passed = 0;
    if (!test_div())        passed = 0;
    if (!test_rem())        passed = 0;
    if (!test_mul_chain())  passed = 0;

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
