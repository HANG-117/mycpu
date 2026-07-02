#include <iostream>
#include <iomanip>
#include <vector>
#include <string>
#include <cstdint>
#include <cstdlib>
#include <optional>

#include "Vstudent_top.h"
#include "verilated.h"
#include "verilated_vcd_c.h"

#include <filesystem> 
#include <algorithm> 

// Spike headers
#include <riscv/mmu.h>
#include <riscv/sim.h>
#include <riscv/processor.h>

// ============================================================
// 全局变量
// ============================================================

static sim_t* spike_sim = nullptr;
static processor_t* spike_cpu = nullptr;

static uint64_t commit_count = 0;

static bool no_difftest = false;
static bool ecall_exit  = false;

static VerilatedVcdC* tfp = nullptr;

// 静态变量用于记录最后一次写入特定寄存器的值
static uint32_t last_gp = 0;  // x3
static uint32_t last_a0 = 0;  // x10
static uint32_t last_a7 = 0;  // x17

// ============================================================
// 工具函数
// ============================================================

static void close_wave()
{
    if (tfp) {
        tfp->flush();
        tfp->close();
    }
}

// ============================================================
// DPI-C 回调：RTL 每提交一条指令会调用一次
// ============================================================

extern "C" void difftest_step(int pc, int inst, char wen, char waddr, int wdata)
{
    uint32_t u_inst = static_cast<uint32_t>(inst);
    uint32_t u_pc   = static_cast<uint32_t>(pc);

    // ------------------------------------------------------------
    // 1. 打印 RTL commit 信息
    // ------------------------------------------------------------
    std::cout << "[Commit "
              << std::dec << std::setw(3) << std::setfill('0') << commit_count << "] "
              << "PC: 0x" << std::hex << std::setw(8) << std::setfill('0') << u_pc
              << " | Inst: 0x" << std::hex << std::setw(8) << std::setfill('0') << u_inst;

    if (wen && waddr != 0) {
        std::cout << "  ==>  Write x" << std::dec << static_cast<int>(waddr)
                  << " = 0x" << std::hex << std::setw(8) << std::setfill('0') << static_cast<uint32_t>(wdata);
    } else {
        std::cout << "  ==>  (No Reg Write)";
    }
    std::cout << std::endl;

    // ------------------------------------------------------------
    // 2. 记录最后一次写入特定寄存器的值（用于 ECALL 退出判断）
    // ------------------------------------------------------------
    if (wen) {
        uint32_t reg_waddr = static_cast<uint32_t>(waddr) & 0x1f;
        uint32_t reg_wdata = static_cast<uint32_t>(wdata);

        if (reg_waddr == 3) {
            last_gp = reg_wdata;   // x3 (gp)
        } else if (reg_waddr == 10) {
            last_a0 = reg_wdata;   // x10 (a0)
        } else if (reg_waddr == 17) {
            last_a7 = reg_wdata;   // x17 (a7)
        }
    }

    // ------------------------------------------------------------
    // 3. 处理 ECALL（0x00000073）作为测试退出点
    //    仅当 a7 == 93 时才判定测试结果，否则忽略（用于 trap 测试）
    // ------------------------------------------------------------
    if (u_inst == 0x00000073u) {  // ECALL
        if (last_a7 == 93) {      // 退出系统调用号（通常由测试程序约定）
            std::cout << "\n======================================\n";
            std::cout << "[ECALL DETECTED!] PC = 0x"
                      << std::hex << u_pc << std::dec << "\n";

            if (last_gp == 1) {
                std::cout << "[TEST PASSED] gp=1\n";
                close_wave();
                std::exit(0);      // 成功
            } else if (last_gp == 2) {
                std::cerr << "[TEST FAILED] gp=2\n";
                close_wave();
                std::exit(1);      // 失败
            } else {
                std::cerr << "[TEST UNKNOWN] gp=0x"
                          << std::hex << last_gp
                          << ", a0=0x" << last_a0
                          << ", a7=0x" << last_a7
                          << std::dec << "\n";
                close_wave();
                std::exit(1);      // 未知结果视为失败
            }
        }
        // 若 a7 != 93，则不退出，继续仿真（例如用于 trap 处理测试）
    }

    // ------------------------------------------------------------
    // 4. RTL-only 模式 (no_difftest) 后续处理
    // ------------------------------------------------------------
    if (no_difftest) {
        commit_count++;
        // 可选：保留 x31 检查（如果你的测试不用这个，删掉里面的 if 也可以）
        if (wen && static_cast<int>(waddr) == 31) {
            uint32_t value = static_cast<uint32_t>(wdata);
            if (value >= 0xE1u && value <= 0xEFu) {
                std::cout << "\n[RTL-ONLY] Trap failure code detected in x31: 0x" << std::hex << value << "\n";
                close_wave();
                std::exit(-1);
            }
        }
        return;
    }

    // ------------------------------------------------------------
    // 5. 正常 difftest 模式比对
    // ------------------------------------------------------------
    if (!spike_cpu) {
        std::cerr << "\n[Difftest Error] spike_cpu is null!\n";
        close_wave();
        std::exit(-1);
    }

    // 比对 PC
    uint32_t spike_pc = static_cast<uint32_t>(spike_cpu->get_state()->pc);
    if (u_pc != spike_pc) {
        std::cerr << "\n[Difftest Error] PC Mismatch! RTL PC: 0x" << std::hex << u_pc 
                  << " | Spike PC: 0x" << spike_pc << "\n";
        close_wave();
        std::exit(-1);
    }

    // 让 Spike 执行一条指令
    spike_cpu->step(1);
    commit_count++;

    // 比对写回寄存器
    if (wen && waddr != 0) {
        uint32_t spike_wdata = static_cast<uint32_t>(spike_cpu->get_state()->XPR[static_cast<int>(waddr)]);
        if (static_cast<uint32_t>(wdata) != spike_wdata) {
            std::cerr << "\n[Difftest Error] Register Data Mismatch at PC 0x" << std::hex << u_pc << "!\n";
            std::cerr << "RTL wrote: 0x" << static_cast<uint32_t>(wdata) 
                      << " | Spike wrote: 0x" << spike_wdata << " in x" << std::dec << static_cast<int>(waddr) << "\n";
            close_wave();
            std::exit(-1);
        }
    }
}

// ============================================================
// main
// ============================================================

int main(int argc, char** argv)
{
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    // ------------------------------------------------------------
    // 解析参数
    // ------------------------------------------------------------
    std::string elf_file_path;
    std::string hex_file_path;
    std::string dram_file_path;
    uint64_t max_cycles = 10000000;
    std::string vcd_dir = "tests/vcd"; // 定义 VCD 输出目录

    for (int i = 1; i < argc; ++i) {
        std::string arg = argv[i];

        if (arg == "+no_difftest") {
            no_difftest = true;
        } else if (arg == "+ecall_exit") {
            ecall_exit = true;
        } else if (arg.rfind("+max_cycles=", 0) == 0) {
            std::string value = arg.substr(std::string("+max_cycles=").size());
            max_cycles = std::strtoull(value.c_str(), nullptr, 0);
        } else if (arg.rfind("+hex_file=", 0) == 0) {
            hex_file_path = arg.substr(std::string("+hex_file=").size());
        } else if (arg.rfind("+dram_file=", 0) == 0) {
            dram_file_path = arg.substr(std::string("+dram_file=").size());
        } else if (!arg.empty() && arg[0] != '+') {
            if (elf_file_path.empty()) {
                elf_file_path = arg;
            }
        }
    }

    if (!no_difftest && elf_file_path.empty()) {
        std::cerr << "Usage: " << argv[0]
                  << " elf_file +hex_file=hex_file +dram_file=dram_file [+no_difftest] [+max_cycles=N]\n";
        return -1;
    }

    if (no_difftest) {
        std::cout << "[Difftest] Disabled by +no_difftest\n";
    } else {
        std::cout << "[Spike] Loading ELF from: "
                  << elf_file_path << std::endl;
    }

    // ------------------------------------------------------------
    // 创建 RTL 顶层与 VCD 波形
    // ------------------------------------------------------------
    
    // 【修复点】：移除多余的条件判定，保证 top 能够被正常实例化
    Vstudent_top* top = new Vstudent_top();

    tfp = new VerilatedVcdC();
    top->trace(tfp, 99);
    
    std::string vcd_filename = "wave.vcd"; // 默认名称

    if (!elf_file_path.empty()) {
        std::filesystem::path p(elf_file_path);
        std::string stem = p.stem().string();
        std::filesystem::create_directories(vcd_dir);
        vcd_filename = vcd_dir + "/" + stem + ".vcd";
        std::cout << "[VCD] Output file: " << vcd_filename << std::endl;
    } else {
        std::filesystem::create_directories(vcd_dir);
        vcd_filename = vcd_dir + "/wave.vcd";
        std::cout << "[VCD] Output file: " << vcd_filename << " (Default name)" << std::endl;
    }

    tfp->open(vcd_filename.c_str());

    // ------------------------------------------------------------
    // 创建 Spike
    // ------------------------------------------------------------
    if (!no_difftest) {
        cfg_t cfg;
        cfg.isa = "rv32im_zicsr_zifencei";
        cfg.priv = "MSU";
        cfg.start_pc.set_global(0x80000000);
        cfg.mem_layout.push_back(mem_cfg_t(0x80000000, 256ull << 20));

        std::vector<std::pair<reg_t, abstract_mem_t*>> mems;
        mems.push_back(std::make_pair(0x80000000, new mem_t(256ull << 20)));

        std::vector<device_factory_sargs_t> plugin_device_factories;
        debug_module_config_t dm_config;

        std::vector<std::string> spike_args;
        spike_args.push_back(elf_file_path);

        spike_sim = new sim_t(
            &cfg, false, mems, plugin_device_factories, false,
            spike_args, dm_config, nullptr, false, nullptr,
            false, nullptr, std::nullopt
        );

        spike_sim->start();
        spike_cpu = spike_sim->get_core(0);
    }

    // ------------------------------------------------------------
    // 复位 RTL
    // ------------------------------------------------------------
    top->w_clk_rst = 1;
    top->w_cpu_clk = 0;
    top->eval();

    top->w_cpu_clk = 1;
    top->eval();

    top->w_clk_rst = 0;

    if (no_difftest) {
        std::cout << "RTL-only simulation started...\n";
    } else {
        std::cout << "Difftest Started...\n";
    }

    // ------------------------------------------------------------
    // 时钟循环
    // ------------------------------------------------------------
    uint64_t ticks = 0;

    while (!Verilated::gotFinish() && ticks < max_cycles) {
        top->w_cpu_clk = 0;
        top->eval();
        tfp->dump(ticks * 10);

        top->w_cpu_clk = 1;
        top->eval();
        tfp->dump(ticks * 10 + 5);

        ticks++;
    }

    std::cout << "Simulation Finished. Total committed instructions: "
              << std::dec << commit_count << std::endl;

    close_wave();

    delete top;

    if (spike_sim) {
        delete spike_sim;
        spike_sim = nullptr;
        spike_cpu = nullptr;
    }

    return 0;
}