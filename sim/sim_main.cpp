#include <iostream>
#include <iomanip>
#include <vector>
#include <string>

// 包含 Verilator 自动生成的你的 CPU 顶层头文件
#include "VminiSoc.h" 
#include "verilated.h"
#include "riscv/mmu.h"     

// 包含 Spike 的头文件
#include "riscv/sim.h"
#include "riscv/processor.h"
#include "verilated_vcd_c.h"

// 全局指针，方便 DPI-C 的回调函数访问，以及退出时强行保存波形
static sim_t* spike_sim = nullptr;
static processor_t* spike_cpu = nullptr;
static uint64_t commit_count = 0; 
VerilatedVcdC* tfp = nullptr; 

// ====================================================================
// 【核心探针】：DPI-C 回调函数
// ====================================================================
extern "C" void difftest_step(int pc, int inst, char wen, char waddr, int wdata) {
    // if (inst == 0x00000073) { // 发现了 ecall 指令！
    //     std::cout << "\n======================================" << std::endl;
    //     std::cout << "🎉 ECALL Instruction Encountered!" << std::endl;
        
    //     // 读取 Spike 中的 gp (x3) 寄存器的值作为最终成绩
    //     uint32_t gp_val = (uint32_t)spike_cpu->get_state()->XPR[3];
        
    //     if (gp_val == 1) {
    //         std::cout << "✅ [TEST PASSED] Congratulations! All tests cleared!" << std::endl;
    //     } else {
    //         // 如果跑到 ecall 时 gp 不是 1，说明是从 <fail> 标签过来的
    //         std::cout << "❌ [TEST FAILED] Failed at Test Node: " << (gp_val >> 1) << std::endl;
    //     }
    //     std::cout << "======================================\n" << std::endl;
        
    //     // 既然测试结束了，保存波形，正常退出进程！
    //     if (tfp) { tfp->flush(); tfp->close(); }
    //     exit(0); 
    // }
    // 华丽的指令执行追踪打印 (极大方便 Debug，终端即波形)
    std::cout << "[Commit " << std::dec << std::setw(3) << std::setfill('0') << commit_count << "] "
              << "PC: 0x" << std::hex << std::setw(8) << std::setfill('0') << pc 
              << " | Inst: 0x" << std::hex << std::setw(8) << std::setfill('0') << inst;
    if (wen && waddr != 0) {
        std::cout << "  ==>  Write x" << std::dec << (int)waddr 
                  << " = 0x" << std::hex << std::setw(8) << std::setfill('0') << wdata;
    } else {
        std::cout << "  ==>  (No Reg Write)";
    }
    std::cout << std::endl;

    // 1. 获取 Spike 准备执行的下一条指令的 PC
    uint32_t spike_pc = (uint32_t)spike_cpu->get_state()->pc;

    // 2. 【比对 PC】
    if ((uint32_t)pc != spike_pc) {
        std::cerr << "\n[Difftest Error] PC Mismatch!" << std::endl;
        std::cerr << "RTL PC   : 0x" << std::hex << std::setw(8) << std::setfill('0') << pc << std::endl;
        std::cerr << "Spike PC : 0x" << std::hex << std::setw(8) << std::setfill('0') << spike_pc << std::endl;
        std::cerr << "Instruction code: 0x" << std::hex << inst << std::endl;
        
        // 临死前强行刷入波形
        if (tfp) { tfp->flush(); tfp->close(); } 
        exit(-1);
    }

    // 3. 让 Spike 真正执行这一条指令
    spike_cpu->step(1);
    commit_count++;

    // 4. 【比对通用寄存器】
    if (wen && waddr != 0) {
        uint32_t spike_wdata = (uint32_t)spike_cpu->get_state()->XPR[(int)waddr];
        
        if ((uint32_t)wdata != spike_wdata) {
            std::cerr << "\n[Difftest Error] Register Data Mismatch at PC 0x" 
                      << std::hex << std::setw(8) << std::setfill('0') << pc << "!" << std::endl;
            std::cerr << "Register x" << std::dec << (int)waddr << std::endl;
            std::cerr << "RTL wrote   : 0x" << std::hex << std::setw(8) << std::setfill('0') << wdata << std::endl;
            std::cerr << "Spike wrote : 0x" << std::hex << std::setw(8) << std::setfill('0') << spike_wdata << std::endl;
            
            // 临死前强行刷入波形
            if (tfp) { tfp->flush(); tfp->close(); } 
            exit(-1);
        }
    }
}

// ====================================================================
// 主函数：驱动时钟
// ====================================================================
int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);
    
    if (argc < 2) {
        std::cerr << "Usage: " << argv[0] << " <elf_file> +hex_file=<hex_file>" << std::endl;
        return -1;
    }

    std::string elf_file_path = argv[1];
    std::vector<std::string> spike_args = {elf_file_path};

    std::cout << "[Spike] Loading ELF from: " << elf_file_path << std::endl;
    
    VminiSoc* top = new VminiSoc();
    
    // 【修改点】：直接使用全局变量 tfp，去掉前缀类型声明
    tfp = new VerilatedVcdC(); 
    top->trace(tfp, 99); 
    tfp->open("wave.vcd");

    cfg_t cfg;
    cfg.isa = "rv32im_zicsr_zifencei";
    cfg.priv = "MSU";  // 开启全权限模式，防 CSR 钓鱼
    cfg.start_pc.set_global(0x80000000); 
    cfg.mem_layout.push_back(mem_cfg_t(0x80000000, 256ull << 20));

    std::vector<std::pair<reg_t, abstract_mem_t*>> mems;
    mems.push_back(std::make_pair(0x80000000, new mem_t(256ull << 20)));
    std::vector<device_factory_sargs_t> plugin_device_factories;
    debug_module_config_t dm_config;

    spike_sim = new sim_t(
        &cfg, false, mems, plugin_device_factories, false, 
        spike_args, dm_config, nullptr, false, nullptr, false, nullptr, std::nullopt
    );
    spike_sim->start();
    
    spike_cpu = spike_sim->get_core(0);

    // 复位 RTL
    top->cpu_rst = 1;
    top->cpu_clk = 0; top->eval();
    top->cpu_clk = 1; top->eval();
    top->cpu_rst = 0;

    std::cout << "Difftest Started..." << std::endl;

    // 驱动时钟循环
    uint64_t ticks = 0;
    while (!Verilated::gotFinish() && ticks < 100000) { 
        top->cpu_clk = 0; top->eval();
        tfp->dump(ticks * 10); 

        top->cpu_clk = 1; top->eval();
        tfp->dump(ticks * 10 + 5); 
        
        ticks++;
    }
 
    std::cout << "Simulation Finished. Total executed instructions: " << std::dec << commit_count << std::endl;
    
    // 正常结束时的波形关闭
    if (tfp) {
        tfp->flush();
        tfp->close();
    }
    
    delete top;
    delete spike_sim;
    return 0;
}