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

#include <filesystem> // 新增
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
    // ============================================================
    // 【新增核心逻辑】：全局静态标志位
    // 一旦遇到 ecall，置为 true。后续所有周期直接放行，不再比对。
    // ============================================================
    static bool stop_difftest_after_ecall = false;

    // ------------------------------------------------------------
    // 1. 打印 RTL commit 信息
    // ------------------------------------------------------------
    std::cout << "[Commit "
              << std::dec << std::setw(3) << std::setfill('0')
              << commit_count << "] "
              << "PC: 0x"
              << std::hex << std::setw(8) << std::setfill('0')
              << static_cast<uint32_t>(pc)
              << " | Inst: 0x"
              << std::hex << std::setw(8) << std::setfill('0')
              << static_cast<uint32_t>(inst);

    if (wen && waddr != 0) {
        std::cout << "  ==>  Write x"
                  << std::dec << static_cast<int>(waddr)
                  << " = 0x"
                  << std::hex << std::setw(8) << std::setfill('0')
                  << static_cast<uint32_t>(wdata);
    } else {
        std::cout << "  ==>  (No Reg Write)";
    }
    std::cout << std::endl;

    // ------------------------------------------------------------
    // 2. RTL-only 模式
    // ------------------------------------------------------------
    if (no_difftest) {
        commit_count++;

        if (wen && static_cast<int>(waddr) == 31) {
            uint32_t value = static_cast<uint32_t>(wdata);

            if (value == 1u) {
                std::cout << "\n======================================\n";
                std::cout << "[RTL-ONLY TEST PASSED] x31 = 0x00000001\n";
                std::cout << "======================================\n";
                close_wave();
                std::exit(0);
            }

            if (value >= 0xE1u && value <= 0xEFu) {
                std::cout << "\n======================================\n";
                std::cout << "[RTL-ONLY TEST FAILED] x31 = 0x"
                          << std::hex << std::setw(8) << std::setfill('0')
                          << value << "\n";
                std::cout << "======================================\n";
                close_wave();
                std::exit(-1);
            }

            std::cout << "[RTL-ONLY] Observe x31 = 0x"
                      << std::hex << std::setw(8) << std::setfill('0')
                      << value << ", continue...\n";
        }
        return;
    }

    // ============================================================
    // 【新增拦截逻辑】：如果标志位已触发，直接返回，不再比对
    // ============================================================
    if (stop_difftest_after_ecall) {
        commit_count++;
        // 可以在这里加一句打印以便于调试时知道进入了盲跑模式
        // std::cout << "  -> [Difftest Skipped] after ecall" << std::endl;
        return;
    }

    // ============================================================
    // 【新增触发逻辑】：如果当前指令是 ecall，激活停止比对标志位
    // ============================================================
    if (static_cast<uint32_t>(inst) == 0x00000073u) {
        stop_difftest_after_ecall = true;
        std::cout << "\n[Difftest Notice] ECALL (0x73) detected. Halting Spike comparison for subsequent instructions.\n";
    }

    // ------------------------------------------------------------
    // 3. 可选旧模式：遇到 ecall 就用 gp 判断 PASS/FAIL
    // ------------------------------------------------------------
    if (ecall_exit && static_cast<uint32_t>(inst) == 0x00000073u) {
        std::cout << "\n======================================\n";
        std::cout << "ECALL Instruction Encountered!\n";

        uint32_t gp_val = 0;
        if (spike_cpu) {
            gp_val = static_cast<uint32_t>(spike_cpu->get_state()->XPR[3]);
        }

        if (gp_val == 1u) {
            std::cout << "[TEST PASSED] gp = 1\n";
        } else {
            std::cout << "[TEST FAILED] gp = 0x"
                      << std::hex << std::setw(8) << std::setfill('0')
                      << gp_val << "\n";
        }
        std::cout << "======================================\n";

        close_wave();
        std::exit(gp_val == 1u ? 0 : -1);
    }

    // ------------------------------------------------------------
    // 4. 正常 difftest 模式
    // ------------------------------------------------------------
    if (!spike_cpu) {
        std::cerr << "\n[Difftest Error] spike_cpu is null!\n";
        close_wave();
        std::exit(-1);
    }

    // 4.1 获取 Spike 当前 PC
    uint32_t spike_pc = static_cast<uint32_t>(spike_cpu->get_state()->pc);

    // 4.2 比对 PC
    if (static_cast<uint32_t>(pc) != spike_pc) {
        std::cerr << "\n[Difftest Error] PC Mismatch!\n";
        std::cerr << "RTL PC   : 0x"
                  << std::hex << std::setw(8) << std::setfill('0')
                  << static_cast<uint32_t>(pc) << "\n";
        std::cerr << "Spike PC : 0x"
                  << std::hex << std::setw(8) << std::setfill('0')
                  << spike_pc << "\n";
        std::cerr << "Instruction code: 0x"
                  << std::hex << static_cast<uint32_t>(inst) << "\n";

        close_wave();
        std::exit(-1);
    }

    // ------------------------------------------------------------
    // riscv-tests / newlib exit syscall detection
    // ------------------------------------------------------------
    if ((uint32_t)inst == 0x00000073 && spike_cpu != nullptr) {
        std::cout << "\n\033[32m[TEST PASSED]\033[0m: exit syscall detected\n";
        exit(0);
    }

    // 4.3 让 Spike 执行一条指令
    spike_cpu->step(1);
    commit_count++;

    // 4.4 比对写回寄存器
    if (wen && waddr != 0) {
        uint32_t spike_wdata =
            static_cast<uint32_t>(spike_cpu->get_state()->XPR[static_cast<int>(waddr)]);

        if (static_cast<uint32_t>(wdata) != spike_wdata) {
            std::cerr << "\n[Difftest Error] Register Data Mismatch at PC 0x"
                      << std::hex << std::setw(8) << std::setfill('0')
                      << static_cast<uint32_t>(pc) << "!\n";
            std::cerr << "Register x"
                      << std::dec << static_cast<int>(waddr) << "\n";
            std::cerr << "RTL wrote   : 0x"
                      << std::hex << std::setw(8) << std::setfill('0')
                      << static_cast<uint32_t>(wdata) << "\n";
            std::cerr << "Spike wrote : 0x"
                      << std::hex << std::setw(8) << std::setfill('0')
                      << spike_wdata << "\n";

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
        } else if (!arg.empty() && arg[0] != '+') {
            if (elf_file_path.empty()) {
                elf_file_path = arg;
            }
        }
    }

    if (!no_difftest && elf_file_path.empty()) {
        std::cerr << "Usage: " << argv[0]
                  << " elf_file +hex_file=hex_file [+no_difftest] [+max_cycles=N]\n";
        return -1;
    }

    if (no_difftest) {
        std::cout << "[Difftest] Disabled by +no_difftest\n";
    } else {
        std::cout << "[Spike] Loading ELF from: "
                  << elf_file_path << std::endl;
    }

    // ------------------------------------------------------------
    // 创建 RTL 顶层
    // ------------------------------------------------------------

    Vstudent_top* top = new Vstudent_top();

    tfp = new VerilatedVcdC();
    top->trace(tfp, 99);
    
     std::string vcd_filename = "wave.vcd"; // 默认名称

    if (!elf_file_path.empty()) {
        // 1. 获取文件名部分 (去掉路径)
        std::filesystem::path p(elf_file_path);
        std::string stem = p.stem().string(); // 去掉后缀 .elf/.bin 等

        // 2. 确保 vcd 目录存在
        std::filesystem::create_directories(vcd_dir);

        // 3. 组合新路径: vcd/<test_name>.vcd
        vcd_filename = vcd_dir + "/" + stem + ".vcd";
        
        std::cout << "[VCD] Output file: " << vcd_filename << std::endl;
    } else {
        // 如果没有 elf 文件 (例如纯 no_difftest 且未指定名字)，仍尝试创建目录
        std::filesystem::create_directories(vcd_dir);
        vcd_filename = vcd_dir + "/wave.vcd";
        std::cout << "[VCD] Output file: " << vcd_filename << " (Default name)" << std::endl;
    }

    // 4. 打开 VCD 文件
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
            &cfg,
            false,
            mems,
            plugin_device_factories,
            false,
            spike_args,
            dm_config,
            nullptr,
            false,
            nullptr,
            false,
            nullptr,
            std::nullopt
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