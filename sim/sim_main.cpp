#include <iostream>
#include <iomanip>
#include <vector>
#include <string>

// 包含 Verilator 自动生成的你的 CPU 顶层头文件
// 注意：如果你的顶层模块叫 myCPU，这里就是 VmyCPU.h
#include "VmyCPU.h" 
#include "verilated.h"

// 包含 Spike 的头文件
#include "riscv/sim.h"
#include "riscv/processor.h"

// 全局指针，方便 DPI-C 的回调函数访问
static sim_t* spike_sim = nullptr;
static processor_t* spike_cpu = nullptr;
static uint64_t commit_count = 0; // 记录总共执行了多少条指令

// ====================================================================
// 【核心探针】：这就是你的 Verilog 会调用的 C 函数！
// 必须与你在 SystemVerilog 中 import "DPI-C" 的参数列表完全一致
// ====================================================================
extern "C" void difftest_step(int pc, int inst, char wen, char waddr, int wdata) {
    
    // 1. 获取 Spike 准备执行的下一条指令的 PC
    uint32_t spike_pc = (uint32_t)spike_cpu->get_state()->pc;

    // 2. 【比对 PC】
    if ((uint32_t)pc != spike_pc) {
        std::cerr << "\n[Difftest Error] PC Mismatch!" << std::endl;
        std::cerr << "RTL PC   : 0x" << std::hex << std::setw(8) << std::setfill('0') << pc << std::endl;
        std::cerr << "Spike PC : 0x" << std::hex << std::setw(8) << std::setfill('0') << spike_pc << std::endl;
        std::cerr << "Instruction code: 0x" << std::hex << inst << std::endl;
        exit(-1);
    }

    // 3. 让 Spike 真正执行这一条指令
    spike_cpu->step(1);
    commit_count++;

    // 4. 【比对通用寄存器】
    // 只有当 RTL 认为需要写寄存器，且写的不是 x0 寄存器时才比对
    if (wen && waddr != 0) {
        // 从 Spike 中获取刚执行完的寄存器状态
        uint32_t spike_wdata = (uint32_t)spike_cpu->get_state()->XPR[(int)waddr];
        
        if ((uint32_t)wdata != spike_wdata) {
            std::cerr << "\n[Difftest Error] Register Data Mismatch at PC 0x" 
                      << std::hex << std::setw(8) << std::setfill('0') << pc << "!" << std::endl;
            std::cerr << "Register x" << std::dec << (int)waddr << std::endl;
            std::cerr << "RTL wrote   : 0x" << std::hex << std::setw(8) << std::setfill('0') << wdata << std::endl;
            std::cerr << "Spike wrote : 0x" << std::hex << std::setw(8) << std::setfill('0') << spike_wdata << std::endl;
            exit(-1);
        }
    }
}

// ====================================================================
// 主函数：驱动时钟
// ====================================================================
int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    
    // 实例化你的 RTL 顶层模块
    VmyCPU* top = new VmyCPU();

    // 初始化 Spike (指定 RV32IM 架构，M 特权级)
    // 假设我们要跑的测试程序叫 test.elf，必须在运行这个程序时保证同目录下有这个文件
    std::vector<std::string> spike_args = {"test.elf"};
    spike_sim = new sim_t("rv32im", "M", "", spike_args, std::vector<int>(), std::vector<std::string>(), 0, 0, 0, 0);
    spike_cpu = spike_sim->get_core(0);

    // 复位 RTL
    top->reset = 1;
    top->clk = 0; top->eval();
    top->clk = 1; top->eval();
    top->reset = 0;

    std::cout << "Difftest Started..." << std::endl;

    // 驱动时钟循环
    // 设置一个最大时钟周期防止死循环（比如 100000 拍）
    uint64_t ticks = 0;
    while (!Verilated::gotFinish() && ticks < 2000000000) {
        top->clk = 0; top->eval();
        top->clk = 1; top->eval(); 
        
        // 解释：在 eval() 的过程中，如果你的 Verilog 里 commit_valid 为 1
        // Verilator 会自动阻塞在这里，跳转去执行上面的 difftest_step 函数！
        // 等 C++ 比对完没报错，再继续往下走。
        
        ticks++;
    }

    std::cout << "Simulation Finished. Total executed instructions: " << std::dec << commit_count << std::endl;
    
    delete top;
    return 0;
}