#include <iostream>
#include <memory>
// 这里的 Vtop.h 是 Verilator 稍后根据 top.sv 自动生成的
#include "Vtop.h"
#include "verilated.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    auto top = std::make_unique<Vtop>();
    
    // 初始化外设输入信号
    top->i_sys_clk_p = 0;
    top->i_sys_clk_n = 1;
    top->i_uart_rx   = 1;
    
    std::cout << "[Verilator] Start Simulation (High-Speed Mode)..." << std::endl;
    
    vluint64_t sim_time = 0;
    // 设定 10,000,000 个半周期作为超时保护
    while (!Verilated::gotFinish() && sim_time < 5000000000) {
        // 翻转差分时钟
        top->i_sys_clk_p = !top->i_sys_clk_p;
        top->i_sys_clk_n = !top->i_sys_clk_n;
        
        top->eval(); // 评估一次电路状态
        sim_time++;
    }
    
    if (sim_time >= 5000000000) {
        std::cout << "[Verilator] ⚠️ TIMEOUT: Reached max simulation time." << std::endl;
    }
    
    return 0;
}