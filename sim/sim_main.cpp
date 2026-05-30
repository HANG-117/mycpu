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
    // 2. RTL-only 模式：用于 CLINT/timer/MMIO 测试
    // ------------------------------------------------------------
    //
    // t07_clint_timer_irq 会访问自定义 CLINT 外设。
    // Spike 的 CLINT/MMIO 行为不一定和 RTL SoC 一致，
    // 因此该测试不适合逐条 difftest。
    //
    // 使用方法：
    //   ./obj_dir/VminiSoc csr_test/out/t07_clint_timer_irq.elf \
    //     +hex_file=csr_test/out/t07_clint_timer_irq.hex \
    //     +no_difftest
    //
    // 在 no_difftest 模式下：
    //   x31 = 1      PASS
    //   x31 != 1    FAIL
    // ------------------------------------------------------------

    if (no_difftest) {
    commit_count++;

    if (wen && static_cast<int>(waddr) == 31) {
        uint32_t value = static_cast<uint32_t>(wdata);

        // x31 = 1：约定为测试通过
        if (value == 1u) {
            std::cout << "\n======================================\n";
            std::cout << "[RTL-ONLY TEST PASSED] x31 = 0x00000001\n";
            std::cout << "======================================\n";

            close_wave();
            std::exit(0);
        }

        // x31 = 0xE1 ~ 0xEF：约定为测试失败码
        // 注意：不要把其它 x31 写入都当失败，因为 x31/t6 可能被用作临时寄存器。
        if (value >= 0xE1u && value <= 0xEFu) {
            std::cout << "\n======================================\n";
            std::cout << "[RTL-ONLY TEST FAILED] x31 = 0x"
                      << std::hex << std::setw(8) << std::setfill('0')
                      << value << "\n";
            std::cout << "======================================\n";

            close_wave();
            std::exit(-1);
        }

        // 其它 x31 写入只是普通临时值，例如 t07 里的等待计数器 0x7d0。
        std::cout << "[RTL-ONLY] Observe x31 = 0x"
                  << std::hex << std::setw(8) << std::setfill('0')
                  << value << ", continue...\n";
        }

        return;
    }

    // ------------------------------------------------------------
    // 3. 可选旧模式：遇到 ecall 就用 gp 判断 PASS/FAIL
    // ------------------------------------------------------------
    //
    // 注意：
    // CSR/trap 测试不要开这个。
    // 如果老测试依赖 ecall 结束，可以运行时加：
    //   +ecall_exit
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
    // 只在 a7 == 93 的 ecall 上退出。
    // 不要对所有 ecall 都退出，否则会破坏 CSR/trap 测试。
    // ------------------------------------------------------------
    if ((uint32_t)inst == 0x00000073 && spike_cpu != nullptr) {
        uint32_t gp_val = (uint32_t)spike_cpu->get_state()->XPR[3];   // x3/gp
        uint32_t a0_val = (uint32_t)spike_cpu->get_state()->XPR[10];  // x10/a0
        uint32_t a7_val = (uint32_t)spike_cpu->get_state()->XPR[17];  // x17/a7

        if (a7_val == 93) {
            std::cout << "\n========================================\n";
            std::cout << "[RISCV-TEST EXIT ECALL]\n";
            std::cout << "gp/x3  = 0x" << std::hex << gp_val << "\n";
            std::cout << "a0/x10 = 0x" << std::hex << a0_val << "\n";
            std::cout << "a7/x17 = 0x" << std::hex << a7_val << "\n";

            if (gp_val == 1 && a0_val == 0) {
                std::cout << "[TEST PASSED]\n";
                std::cout << "========================================\n";
                if (tfp) {
                    tfp->flush();
                    tfp->close();
                }
                exit(0);
            } else {
                std::cout << "[TEST FAILED]\n";
                std::cout << "========================================\n";
                if (tfp) {
                    tfp->flush();
                    tfp->close();
                }
                exit(1);
            }
        }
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