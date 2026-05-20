#include <stdint.h>

// 声明异常处理函数，GCC 会自动为其生成保存寄存器和 mret 返回的汇编代码
void trap_handle(void) __attribute__((interrupt("machine")));

// 全局变量，用于记录 trap 是否成功被处理
volatile int trap_success = 0;

// ==========================================
// Trap 处理函数 (必须按要求命名为 trap_handle)
// ==========================================
void trap_handle(void) {
    uint32_t cause, epc;
    
    // 读取 mcause 和 mepc
    __asm__ volatile ("csrr %0, mcause" : "=r"(cause));
    __asm__ volatile ("csrr %0, mepc" : "=r"(epc));

    // 检查是否是因为 ecall 触发的 (M模式下 ecall 的 exception code 为 11)
    if (cause == 11) {
        trap_success = 1;
    }

    // mepc 必须加 4，否则 mret 返回后会无限循环执行 ecall
    epc += 4;
    __asm__ volatile ("csrw mepc, %0" : : "r"(epc));
    
    // 函数结束，GCC 会在这里自动插入 mret
}

// ==========================================
// 主函数
// ==========================================
int main() {
    uint32_t status;

    // 1. 设置 mtvec (将 trap_handle 的地址写入 mtvec)
    // 默认末尾两位为 00，即 Direct 模式
    __asm__ volatile ("csrw mtvec, %0" : : "r"(trap_handle));

    // 2. 测试 mstatus (读出 -> 修改 MIE[位3] 和 MPIE[位7] -> 写入)
    __asm__ volatile ("csrr %0, mstatus" : "=r"(status));
    status |= (1 << 3) | (1 << 7); 
    __asm__ volatile ("csrw mstatus, %0" : : "r"(status));

    // 3. 触发异常 (执行 ecall)
    __asm__ volatile ("ecall");

    // 4. 从 trap_handle 返回后，验证结果
    if (trap_success == 1) {
        // 测试通过，将 gp 置为 1
        __asm__ volatile ("li gp, 1");
    } else {
        // 测试失败，将 gp 置为 2
        __asm__ volatile ("li gp, 2");
    }

    // ==========================================
    // 5. 触发仿真器退出机制！
    // 将 a7 设置为 93，a0 设置为 0，然后执行 ecall
    // ==========================================
    __asm__ volatile (
        "li a7, 93\n"
        "li a0, 0\n"
        "ecall"
    );

    // 理论上仿真器在上一步 ecall 时就 exit(0) 结束了
    // 加上死循环防止意外跑飞
    while(1);

    return 0;
}