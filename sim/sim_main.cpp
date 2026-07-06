#include <iostream>
#include <iomanip>
#include <vector>
#include <deque>
#include <string>
#include <cstdint>
#include <cstdlib>
#include <optional>
#include <filesystem>
#include <fstream>
#include <sstream>
#include <regex>

#include "Vstudent_top.h"
#include "verilated.h"
#include "verilated_vcd_c.h"

// Spike headers
#include <riscv/mmu.h>
#include <riscv/sim.h>
#include <riscv/processor.h>

// ============================================================
// 全局配置
// ============================================================

static sim_t* spike_sim = nullptr;
static processor_t* spike_cpu = nullptr;

static uint64_t commit_count = 0;
static uint64_t current_cycle = 0;

static bool no_difftest = false;
static bool ecall_exit  = false;

// 官方 v2 长程序模式：
//   - 不逐条打印 commit
//   - 每隔 progress_interval 个 cycle 打印一条进度
//   - mismatch 时打印最近 history_size 条 commit
static bool v2_mode = false;
static bool no_wave = false;

// +v2_flat_mmio 只作为仿真参数记录：
//   - perip_bridge.sv 会自己用 $test$plusargs("v2_flat_mmio") 决定是否启用 shadow MMIO。
//   - sim_main.cpp 这里记录它，是为了让 log/summary 明确区分 core_diff 和 board_trace。
static bool v2_flat_mmio = false;

// 官方 v2 程序结束点：
//   v2.dump 中 _start 最后三条测试调用返回后，会进入
//       0x80000014: 0x0000006f
//   即 jal x0, 0 原地自旋。
// 这里连续观察到若干次该提交后，认为 v2 已经到达最终 idle loop，停止仿真。
static bool     v2_finish_requested = false;
static uint32_t v2_final_idle_seen  = 0;

static constexpr uint32_t V2_FINAL_IDLE_PC           = 0x80000014u;
static constexpr uint32_t V2_FINAL_IDLE_INST         = 0x0000006fu;
static constexpr uint32_t V2_FINAL_IDLE_STABLE_COUNT = 16u;

static uint64_t progress_interval = 10000000ull;
static uint64_t next_progress_cycle = 10000000ull;
static size_t history_size = 200;

static VerilatedVcdC* tfp = nullptr;

// 静态变量用于记录最后一次写入特定寄存器的值
static uint32_t last_gp = 0;  // x3
static uint32_t last_a0 = 0;  // x10
static uint32_t last_a7 = 0;  // x17

// Runtime performance and branch-predictor statistics.
static uint64_t bp_total = 0;
static uint64_t bp_cond_total = 0;
static uint64_t bp_jump_total = 0;
static uint64_t bp_taken_total = 0;
static uint64_t bp_correct_total = 0;
static uint64_t bp_mispredict_total = 0;
static uint64_t bp_cond_mispredict = 0;
static uint64_t bp_jump_mispredict = 0;

// ============================================================
// 指令镜像，用于打印 Spike 当前 PC 对应的“应取指令”
// ============================================================

static std::vector<uint32_t> irom_words;
static std::vector<uint32_t> dram_words;

static constexpr uint32_t V2_IROM_BASE = 0x80000000u;
static constexpr uint32_t V2_DRAM_BASE = 0x80100000u;

struct CommitRecord {
    uint64_t commit_id = 0;
    uint64_t cycle = 0;

    uint32_t rtl_pc = 0;
    uint32_t rtl_inst = 0;

    uint32_t spike_pc = 0;
    uint32_t spike_inst = 0;
    bool     spike_inst_valid = false;

    bool     wen = false;
    uint32_t waddr = 0;
    uint32_t rtl_wdata = 0;
    uint32_t spike_wdata = 0;
    bool     spike_wdata_valid = false;
};

static std::deque<CommitRecord> history;

// ============================================================
// 工具函数
// ============================================================

static std::string hex32(uint32_t v)
{
    std::ostringstream oss;
    oss << "0x" << std::hex << std::setw(8) << std::setfill('0') << v;
    return oss.str();
}

static double ratio_or_zero(uint64_t num, uint64_t den)
{
    if (den == 0) return 0.0;
    return static_cast<double>(num) / static_cast<double>(den);
}

static void print_sim_stats(uint64_t cycle_count, uint64_t committed)
{
    uint64_t cycles = (cycle_count == 0) ? 1 : cycle_count;
    uint64_t bp_cond_correct = bp_cond_total - bp_cond_mispredict;
    uint64_t bp_jump_correct = bp_jump_total - bp_jump_mispredict;

    std::cout << std::fixed << std::setprecision(6);
    std::cout << "[SIM-STATS] cycles=" << std::dec << cycle_count
              << " commits=" << committed
              << " ipc=" << ratio_or_zero(committed, cycles)
              << " cpi=" << ratio_or_zero(cycles, committed)
              << "\n";

    std::cout << "[BP-STATS] total=" << bp_total
              << " correct=" << bp_correct_total
              << " mispredict=" << bp_mispredict_total
              << " accuracy=" << ratio_or_zero(bp_correct_total * 100, bp_total)
              << "% taken=" << bp_taken_total
              << "\n";

    std::cout << "[BP-STATS-COND] total=" << bp_cond_total
              << " correct=" << bp_cond_correct
              << " mispredict=" << bp_cond_mispredict
              << " accuracy=" << ratio_or_zero(bp_cond_correct * 100, bp_cond_total)
              << "%\n";

    std::cout << "[BP-STATS-JUMP] total=" << bp_jump_total
              << " correct=" << bp_jump_correct
              << " mispredict=" << bp_jump_mispredict
              << " accuracy=" << ratio_or_zero(bp_jump_correct * 100, bp_jump_total)
              << "%\n";
    std::cout.unsetf(std::ios::floatfield);
}

static void close_wave()
{
    if (tfp) {
        tfp->flush();
        tfp->close();
        delete tfp;
        tfp = nullptr;
    }
}

static std::vector<uint32_t> load_hex_words(const std::string& path)
{
    std::vector<uint32_t> out;
    if (path.empty()) return out;

    std::ifstream fin(path);
    if (!fin) {
        std::cerr << "[WARN] Cannot open hex file for instruction image: "
                  << path << "\n";
        return out;
    }

    std::string tok;
    while (fin >> tok) {
        // 兼容极少数带逗号/分号的输入，但正常应为 prepare_v2.py 生成的纯 hex。
        while (!tok.empty() && (tok.back() == ',' || tok.back() == ';')) {
            tok.pop_back();
        }
        if (tok.empty()) continue;

        uint64_t value = std::strtoull(tok.c_str(), nullptr, 16);
        out.push_back(static_cast<uint32_t>(value));
    }

    return out;
}

static std::optional<uint32_t> memory_inst_at(uint32_t pc)
{
    if ((pc & 0x3u) != 0) {
        return std::nullopt;
    }

    if (pc >= V2_IROM_BASE) {
        uint32_t index = (pc - V2_IROM_BASE) >> 2;
        if (index < irom_words.size()) {
            return irom_words[index];
        }
    }

    if (pc >= V2_DRAM_BASE) {
        uint32_t index = (pc - V2_DRAM_BASE) >> 2;
        if (index < dram_words.size()) {
            return dram_words[index];
        }
    }

    return std::nullopt;
}

static void push_history(const CommitRecord& rec)
{
    history.push_back(rec);
    while (history.size() > history_size) {
        history.pop_front();
    }
}

static void print_commit_line(const CommitRecord& rec, const char* prefix = "[Commit]")
{
    std::cout << prefix << " "
              << "#" << std::dec << rec.commit_id
              << " cycle=" << rec.cycle
              << " RTL_PC=" << hex32(rec.rtl_pc)
              << " RTL_INST=" << hex32(rec.rtl_inst);

    if (!no_difftest) {
        std::cout << " | SPIKE_PC=" << hex32(rec.spike_pc);

        if (rec.spike_inst_valid) {
            std::cout << " SPIKE_INST=" << hex32(rec.spike_inst);
        } else {
            std::cout << " SPIKE_INST=<unknown>";
        }
    } else {
        std::cout << " | RTL_ONLY";
    }

    if (rec.wen && rec.waddr != 0) {
        std::cout << " | RTL_WRITE x" << std::dec << rec.waddr
                  << "=" << hex32(rec.rtl_wdata);

        if (!no_difftest && rec.spike_wdata_valid) {
            std::cout << " SPIKE_x" << std::dec << rec.waddr
                      << "=" << hex32(rec.spike_wdata);
        }
    } else {
        std::cout << " | NoRegWrite";
    }

    std::cout << "\n";
}

static void print_history()
{
    std::cerr << "\n========== Last " << history.size()
              << " committed instructions ==========\n";

    for (const auto& rec : history) {
        std::cerr << "#"
                  << std::dec << rec.commit_id
                  << " cycle=" << rec.cycle
                  << " RTL_PC=" << hex32(rec.rtl_pc)
                  << " RTL_INST=" << hex32(rec.rtl_inst)
                  << " | SPIKE_PC=" << hex32(rec.spike_pc);

        if (rec.spike_inst_valid) {
            std::cerr << " SPIKE_INST=" << hex32(rec.spike_inst);
        } else {
            std::cerr << " SPIKE_INST=<unknown>";
        }

        if (rec.wen && rec.waddr != 0) {
            std::cerr << " | RTL_WRITE x" << std::dec << rec.waddr
                      << "=" << hex32(rec.rtl_wdata);

            if (rec.spike_wdata_valid) {
                std::cerr << " SPIKE_x" << std::dec << rec.waddr
                          << "=" << hex32(rec.spike_wdata);
            }
        } else {
            std::cerr << " | NoRegWrite";
        }

        std::cerr << "\n";
    }

    std::cerr << "====================================================\n";
}

[[noreturn]] static void fail_and_exit(const std::string& reason, const CommitRecord& current)
{
    push_history(current);

    std::cerr << "\n[Difftest Error] " << reason << "\n";
    print_history();
    print_sim_stats(current_cycle + 1, commit_count);

    close_wave();
    std::exit(1);
}

static void maybe_print_progress(const CommitRecord& rec)
{
    if (!v2_mode) return;

    if (current_cycle >= next_progress_cycle) {
        std::cout << "[V2-PROGRESS] ";
        print_commit_line(rec, "");
        std::cout.flush();

        while (next_progress_cycle <= current_cycle) {
            next_progress_cycle += progress_interval;
        }
    }
}

static void check_v2_final_idle_loop(const CommitRecord& rec)
{
    if (!v2_mode || v2_finish_requested) {
        return;
    }

    if (rec.rtl_pc == V2_FINAL_IDLE_PC && rec.rtl_inst == V2_FINAL_IDLE_INST) {
        v2_final_idle_seen++;

        if (v2_final_idle_seen == 1) {
            std::cout << "[V2] Final idle loop observed first time at cycle="
                      << std::dec << rec.cycle
                      << ", commit=" << rec.commit_id
                      << ", PC=" << hex32(rec.rtl_pc)
                      << ", INST=" << hex32(rec.rtl_inst) << "\n";
        }

        if (v2_final_idle_seen >= V2_FINAL_IDLE_STABLE_COUNT) {
            std::cout << "\n======================================\n";
            std::cout << "[V2 REACHED FINAL IDLE LOOP]\n";
            std::cout << "PC=" << hex32(rec.rtl_pc)
                      << " INST=" << hex32(rec.rtl_inst) << "\n";
            std::cout << "stable_count=" << std::dec << v2_final_idle_seen << "\n";
            std::cout << "cycle=" << rec.cycle << "\n";
            std::cout << "commit_count=" << rec.commit_id << "\n";
            std::cout << "v2_flat_mmio="
                      << (v2_flat_mmio ? "enabled" : "disabled") << "\n";
            std::cout << "======================================\n";

            v2_finish_requested = true;
        }
    } else {
        v2_final_idle_seen = 0;
    }
}

// ============================================================
// DPI-C 回调：RTL 每提交一条指令会调用一次
// ============================================================

extern "C" void branch_stat_step(int pc, int inst, char is_jump, char actual_taken, char mispredict)
{
    (void)pc;
    (void)inst;

    bool jump = (is_jump != 0);
    bool taken = (actual_taken != 0);
    bool miss = (mispredict != 0);

    bp_total++;
    if (jump) {
        bp_jump_total++;
        if (miss) bp_jump_mispredict++;
    } else {
        bp_cond_total++;
        if (miss) bp_cond_mispredict++;
    }

    if (taken) bp_taken_total++;
    if (miss) {
        bp_mispredict_total++;
    } else {
        bp_correct_total++;
    }
}

extern "C" void difftest_step(int pc, int inst, char wen, char waddr, int wdata)
{
    uint32_t u_inst = static_cast<uint32_t>(inst);
    uint32_t u_pc   = static_cast<uint32_t>(pc);

    uint32_t reg_waddr = static_cast<uint32_t>(waddr) & 0x1fu;
    uint32_t reg_wdata = static_cast<uint32_t>(wdata);

    // ------------------------------------------------------------
    // 1. 非 v2 模式才逐条打印 commit。v2 长程序模式只打印进度和错误尾迹。
    // ------------------------------------------------------------
    if (!v2_mode) {
        std::cout << "[Commit "
                  << std::dec << std::setw(3) << std::setfill('0') << commit_count << "] "
                  << "PC: " << hex32(u_pc)
                  << " | Inst: " << hex32(u_inst);

        if (wen && reg_waddr != 0) {
            std::cout << "  ==>  Write x" << std::dec << reg_waddr
                      << " = " << hex32(reg_wdata);
        } else {
            std::cout << "  ==>  (No Reg Write)";
        }
        std::cout << std::endl;
    }

    // ------------------------------------------------------------
    // 2. 记录最后一次写入特定寄存器的值（用于 C 单测 ECALL 退出判断）
    // ------------------------------------------------------------
    if (wen) {
        if (reg_waddr == 3) {
            last_gp = reg_wdata;   // x3 (gp)
        } else if (reg_waddr == 10) {
            last_a0 = reg_wdata;   // x10 (a0)
        } else if (reg_waddr == 17) {
            last_a7 = reg_wdata;   // x17 (a7)
        }
    }

    // ------------------------------------------------------------
    // 3. ECALL 退出只用于 tests 下的 C 单测。
    //    run_v2 不传 +ecall_exit，因此官方程序里的 ecall/mret 不会被误当成结束。
    // ------------------------------------------------------------
    if (ecall_exit && u_inst == 0x00000073u) {
        if (last_a7 == 93) {
            std::cout << "\n======================================\n";
            std::cout << "[ECALL DETECTED!] PC = "
                      << hex32(u_pc) << "\n";

            if (last_gp == 1) {
                std::cout << "[TEST PASSED] gp=1";
                if (last_a0 != 0) {
                    std::cout << ", a0=" << hex32(last_a0);
                }
                std::cout << "\n";
                print_sim_stats(current_cycle + 1, commit_count + 1);
                close_wave();
                std::exit(0);
            } else if (last_gp == 2) {
                std::cerr << "[TEST FAILED] gp=2, a0="
                          << hex32(last_a0) << "\n";
                print_sim_stats(current_cycle + 1, commit_count + 1);
                close_wave();
                std::exit(1);
            } else {
                std::cerr << "[TEST UNKNOWN] gp=" << hex32(last_gp)
                          << ", a0=" << hex32(last_a0)
                          << ", a7=" << hex32(last_a7) << "\n";
                print_sim_stats(current_cycle + 1, commit_count + 1);
                close_wave();
                std::exit(1);
            }
        }
    }

    // ------------------------------------------------------------
    // 4. 形成本条 commit 的记录
    // ------------------------------------------------------------
    CommitRecord rec;
    rec.commit_id = commit_count;
    rec.cycle = current_cycle;
    rec.rtl_pc = u_pc;
    rec.rtl_inst = u_inst;
    rec.wen = (wen != 0);
    rec.waddr = reg_waddr;
    rec.rtl_wdata = reg_wdata;

    // ------------------------------------------------------------
    // 5. RTL-only 模式
    // ------------------------------------------------------------
    if (no_difftest) {
        rec.spike_pc = 0;
        rec.spike_inst_valid = false;
        push_history(rec);
        maybe_print_progress(rec);
        check_v2_final_idle_loop(rec);

        commit_count++;

        if (wen && reg_waddr == 31) {
            uint32_t value = reg_wdata;
            if (value >= 0xE1u && value <= 0xEFu) {
                std::cerr << "\n[RTL-ONLY] Trap failure code detected in x31: "
                          << hex32(value) << "\n";
                print_history();
                close_wave();
                std::exit(1);
            }
        }

        return;
    }

    if (!spike_cpu) {
        fail_and_exit("spike_cpu is null", rec);
    }

    // Spike 当前 PC，也就是“正确差分模型下一条应该提交的 PC”。
    uint32_t spike_pc = static_cast<uint32_t>(spike_cpu->get_state()->pc);
    rec.spike_pc = spike_pc;

    auto spike_inst_opt = memory_inst_at(spike_pc);
    if (spike_inst_opt.has_value()) {
        rec.spike_inst = *spike_inst_opt;
        rec.spike_inst_valid = true;
    }

    // ------------------------------------------------------------
    // 6. 比对 PC 和取到的指令
    // ------------------------------------------------------------
    if (u_pc != spike_pc) {
        fail_and_exit(
            "PC mismatch: RTL PC=" + hex32(u_pc) +
            " Spike PC=" + hex32(spike_pc),
            rec
        );
    }

    if (rec.spike_inst_valid && u_inst != rec.spike_inst) {
        fail_and_exit(
            "Instruction mismatch at PC " + hex32(u_pc) +
            ": RTL INST=" + hex32(u_inst) +
            " Spike/memory INST=" + hex32(rec.spike_inst),
            rec
        );
    }

    // ------------------------------------------------------------
    // 7. 让 Spike 执行一条指令，然后比较写回寄存器
    // ------------------------------------------------------------
    spike_cpu->step(1);

    if (wen && reg_waddr != 0) {
        uint32_t spike_wdata =
            static_cast<uint32_t>(spike_cpu->get_state()->XPR[reg_waddr]);

        rec.spike_wdata = spike_wdata;
        rec.spike_wdata_valid = true;

        if (reg_wdata != spike_wdata) {
            fail_and_exit(
                "Register data mismatch at PC " + hex32(u_pc) +
                ": RTL wrote x" + std::to_string(reg_waddr) +
                "=" + hex32(reg_wdata) +
                ", Spike has " + hex32(spike_wdata),
                rec
            );
        }
    }

    push_history(rec);
    maybe_print_progress(rec);
    check_v2_final_idle_loop(rec);

    commit_count++;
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
    uint64_t max_cycles = 10000000ull;
    std::string vcd_dir = "tests/vcd";

    for (int i = 1; i < argc; ++i) {
        std::string arg = argv[i];

        if (arg == "+no_difftest") {
            no_difftest = true;
        } else if (arg == "+ecall_exit") {
            ecall_exit = true;
        } else if (arg == "+v2_mode") {
            v2_mode = true;
        } else if (arg == "+v2_flat_mmio") {
            v2_flat_mmio = true;
        } else if (arg == "+no_wave") {
            no_wave = true;
        } else if (arg.rfind("+max_cycles=", 0) == 0) {
            std::string value = arg.substr(std::string("+max_cycles=").size());
            max_cycles = std::strtoull(value.c_str(), nullptr, 0);
        } else if (arg.rfind("+progress_interval=", 0) == 0) {
            std::string value = arg.substr(std::string("+progress_interval=").size());
            progress_interval = std::strtoull(value.c_str(), nullptr, 0);
            if (progress_interval == 0) progress_interval = 10000000ull;
            next_progress_cycle = progress_interval;
        } else if (arg.rfind("+history_size=", 0) == 0) {
            std::string value = arg.substr(std::string("+history_size=").size());
            history_size = static_cast<size_t>(std::strtoull(value.c_str(), nullptr, 0));
            if (history_size == 0) history_size = 200;
        } else if (arg.rfind("+hex_file=", 0) == 0) {
            hex_file_path = arg.substr(std::string("+hex_file=").size());
        } else if (arg.rfind("+dram_file=", 0) == 0) {
            dram_file_path = arg.substr(std::string("+dram_file=").size());
        } else if (arg.rfind("+vcd_dir=", 0) == 0) {
            vcd_dir = arg.substr(std::string("+vcd_dir=").size());
        } else if (!arg.empty() && arg[0] != '+') {
            if (elf_file_path.empty()) {
                elf_file_path = arg;
            }
        }
    }

    if (!no_difftest && elf_file_path.empty()) {
        std::cerr << "Usage: " << argv[0]
                  << " elf_file +hex_file=hex_file +dram_file=dram_file "
                  << "[+no_difftest] [+ecall_exit] [+v2_mode] [+v2_flat_mmio] [+no_wave] "
                  << "[+max_cycles=N] [+progress_interval=N] [+history_size=N]\n";
        return 1;
    }

    // 加载 hex 镜像，用于打印 Spike PC 对应的指令、以及检测取指不一致。
    irom_words = load_hex_words(hex_file_path);
    dram_words = load_hex_words(dram_file_path);

    if (!hex_file_path.empty()) {
        std::cout << "[IMAGE] IROM hex: " << hex_file_path
                  << " (" << irom_words.size() << " words)\n";
    }
    if (!dram_file_path.empty()) {
        std::cout << "[IMAGE] DRAM hex: " << dram_file_path
                  << " (" << dram_words.size() << " words)\n";
    }

    if (v2_mode) {
        std::cout << "[V2] Long official test mode enabled\n";
        std::cout << "[V2] v2_flat_mmio="
                  << (v2_flat_mmio ? "enabled" : "disabled")
                  << "  (enabled=core_diff, disabled=board_trace/real-MMIO)\n";
        std::cout << "[V2] max_cycles=" << std::dec << max_cycles
                  << ", progress_interval=" << progress_interval
                  << ", history_size=" << history_size << "\n";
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
    Vstudent_top* top = new Vstudent_top();

    if (!no_wave) {
        tfp = new VerilatedVcdC();
        top->trace(tfp, 99);

        std::string vcd_filename = "wave.vcd";

        if (!elf_file_path.empty()) {
            std::filesystem::path p(elf_file_path);
            std::string stem = p.stem().string();
            std::filesystem::create_directories(vcd_dir);
            vcd_filename = vcd_dir + "/" + stem + ".vcd";
        } else {
            std::filesystem::create_directories(vcd_dir);
            vcd_filename = vcd_dir + "/wave.vcd";
        }

        std::cout << "[VCD] Output file: " << vcd_filename << std::endl;
        tfp->open(vcd_filename.c_str());
    } else {
        std::cout << "[VCD] Disabled by +no_wave\n";
    }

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
    top->w_clk_50Mhz = 0;
    top->eval();

    top->w_cpu_clk = 1;
    top->w_clk_50Mhz = 1;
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

    while (!Verilated::gotFinish() && !v2_finish_requested && ticks < max_cycles) {
        current_cycle = ticks;

        top->w_cpu_clk = 0;
        top->w_clk_50Mhz = 0;
        top->eval();
        if (tfp) tfp->dump(ticks * 10);

        top->w_cpu_clk = 1;
        top->w_clk_50Mhz = 1;
        top->eval();
        if (tfp) tfp->dump(ticks * 10 + 5);

        ticks++;
    }

    std::cout << "Simulation Finished. ticks="
              << std::dec << ticks
              << ", committed instructions="
              << commit_count << std::endl;

    if (v2_finish_requested) {
        std::cout << "[SIM] Stopped because official v2 final idle loop was reached.\n";
    }

    if (ticks >= max_cycles) {
        std::cerr << "[SIM] Reached max_cycles without explicit PASS/FAIL.\n";
        if (v2_mode) {
            print_history();
        }
    }

    print_sim_stats(ticks, commit_count);

    close_wave();

    delete top;

    if (spike_sim) {
        delete spike_sim;
        spike_sim = nullptr;
        spike_cpu = nullptr;
    }

    return 0;
}
