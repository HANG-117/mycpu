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

// 仿真参考模型 Spike 头文件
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
static bool ignore_x31_fail = false;
// Opt-in predecessor window for a difftest failure.  Zero preserves the
// existing output; CoreMark's dedicated debug entry passes 20.
static size_t difftest_context_count = 0;

// 官方数据集长程序模式：
//   - 不逐条打印提交记录
//   - 每隔 progress_interval 个周期打印一条进度
//   - 不匹配时打印最近 history_size 条提交记录
static bool dataset_mode = false;
static bool no_wave = false;
static bool wave_requested = false;
static bool vcd_enabled = false;

// Detailed per-commit PC/instruction output is opt-in.  Long bare-metal
// programs otherwise generate logs large enough to obscure their result.
static bool detailed_commit_trace = false;

// Interactive RT-Thread console.  Input is requested after either the MSH
// prompt or the CoreMark Team ID prompt, then delivered through the existing
// byte-level UART handshake exposed by student_top.
static bool uart_console_enabled = false;
static bool uart_console_input_closed = false;
static std::string uart_console_command;
static bool uart_rx_inflight = false;
static bool uart_prompt_pending = false;
static std::deque<uint8_t> uart_rx_queue;
static std::string uart_tx_tail;

static void uart_console_drive(Vstudent_top* top)
{
    top->cpu_uart_rx_valid = 0;

    if (!uart_console_enabled) return;

    // Match the hardware FIFO contract: valid and data remain stable until
    // cpu_uart_rx_consume acknowledges the byte.
    if (uart_rx_inflight) {
        top->cpu_uart_rx_valid = 1;
        return;
    }

    if (!uart_rx_queue.empty()) {
        top->cpu_uart_rx_data = uart_rx_queue.front();
        uart_rx_queue.pop_front();
        top->cpu_uart_rx_valid = 1;
        uart_rx_inflight = true;
    }
}

static void uart_console_observe(Vstudent_top* top)
{
    static const std::string shell_prompt = "msh >";
    static const std::string team_id_prompt = "team id: ";

    if (!uart_console_enabled) return;

    if (top->cpu_uart_rx_consume) {
        uart_rx_inflight = false;
    }

    if (top->cpu_uart_tx_valid) {
        uart_tx_tail.push_back(static_cast<char>(top->cpu_uart_tx_data));
        if (uart_tx_tail.size() > team_id_prompt.size()) {
            uart_tx_tail.erase(0, uart_tx_tail.size() - team_id_prompt.size());
        }
        const bool shell_prompt_seen =
            uart_tx_tail.size() >= shell_prompt.size() &&
            uart_tx_tail.compare(uart_tx_tail.size() - shell_prompt.size(),
                                 shell_prompt.size(), shell_prompt) == 0;
        if (shell_prompt_seen || uart_tx_tail == team_id_prompt) {
            uart_prompt_pending = true;
        }
    }

    if (uart_prompt_pending && !uart_rx_inflight && uart_rx_queue.empty()) {
        std::string line;

        if (!uart_console_command.empty()) {
            line = uart_console_command;
            uart_console_command.clear();
            std::cout << line << std::endl;
        } else if (!std::getline(std::cin, line)) {
            std::cerr << "[UART] No interactive stdin. Run from a WSL terminal or "
                      << "use +uart_command='coremark --id SIM_ID'.\n";
            uart_console_input_closed = true;
            return;
        }

        for (char ch : line) {
            uart_rx_queue.push_back(static_cast<uint8_t>(ch));
        }
        // Match Windows/com0com terminals, which normally submit one line as
        // CRLF.  The RT-Thread console must collapse this to one MSH command.
        uart_rx_queue.push_back(static_cast<uint8_t>('\r'));
        uart_rx_queue.push_back(static_cast<uint8_t>('\n'));
        uart_prompt_pending = false;
    }
}

// +dataset_flat_mmio 在这里仅用于日志/报告记录。
// 桥接 RTL 模块会检查同名 plusarg 来决定是否启用影子 MMIO。
static bool dataset_flat_mmio = false;

// Dataset final idle-loop candidates:
//   - official irom-v2 commonly ends at 0x80000014: 0x0000006f
//   - src2/test_dataset image currently ends at 0x80000010: 0x0000006f
//   - coe/test_dataset image currently ends at 0x80000018: 0x0000006f
// Require the same self-loop to be observed continuously before stopping.
static bool     dataset_finish_requested = false;
static uint32_t dataset_final_idle_seen  = 0;
static uint32_t dataset_final_idle_pc_seen = 0;

static constexpr uint32_t DATASET_FINAL_IDLE_INST         = 0x0000006fu;
static constexpr uint32_t DATASET_FINAL_IDLE_STABLE_COUNT = 16u;
static constexpr uint32_t DATASET_FINAL_IDLE_PC_OLD       = 0x80000014u;
static constexpr uint32_t DATASET_FINAL_IDLE_PC_SRC2      = 0x80000010u;
static constexpr uint32_t DATASET_FINAL_IDLE_PC_COE       = 0x80000018u;

static bool is_dataset_final_idle_pc(uint32_t pc)
{
    return (pc == DATASET_FINAL_IDLE_PC_OLD) ||
           (pc == DATASET_FINAL_IDLE_PC_SRC2) ||
           (pc == DATASET_FINAL_IDLE_PC_COE);
}

static uint64_t progress_interval = 10000000ull;
static uint64_t next_progress_cycle = 10000000ull;
static size_t history_size = 200;
// Verilator remains cycle-accurate.  This frequency is used only to convert
// cycle counts into wall-clock performance data; the 50 MHz peripheral clock
// remains a separate RTL input.
static double cpu_freq_mhz = 350.0;

static VerilatedVcdC* tfp = nullptr;

// 静态变量用于记录最后一次写入特定寄存器的值
static uint32_t last_gp = 0;  // x3
static uint32_t last_a0 = 0;  // x10
static uint32_t last_a1 = 0;  // x11
static uint32_t last_a2 = 0;  // x12
static uint32_t last_a3 = 0;  // x13
static uint32_t last_a4 = 0;  // x14
static uint32_t last_a5 = 0;  // x15
static uint32_t last_a6 = 0;  // x16
static uint32_t last_a7 = 0;  // x17
static uint32_t last_t6 = 0;  // x31, bare-metal CoreMark result marker

// 运行性能与分支预测器统计。
static uint64_t bp_total = 0;
static uint64_t bp_cond_total = 0;
static uint64_t bp_jump_total = 0;
static uint64_t bp_taken_total = 0;
static uint64_t bp_correct_total = 0;
static uint64_t bp_mispredict_total = 0;
static uint64_t bp_cond_mispredict = 0;
static uint64_t bp_jump_mispredict = 0;

static uint64_t stall_raw_total = 0;
static uint64_t stall_load_wait_total = 0;
static uint64_t stall_mul_wait_total = 0;
static uint64_t stall_div_wait_total = 0;
static uint64_t stall_branch_flush_total = 0;
static uint64_t stall_trap_flush_total = 0;
static uint64_t stall_committed_total = 0;
static uint64_t raw_id_ex_total = 0;
static uint64_t raw_id_ex_load_total = 0;
static uint64_t raw_id_ex_mul_total = 0;
static uint64_t raw_id_ex_div_total = 0;
static uint64_t raw_id_ex_csr_total = 0;
static uint64_t raw_id_ex_forwardable_total = 0;
static uint64_t raw_ex1_ex2_load_total = 0;

static uint64_t load_pot_total = 0;
static uint64_t load_pot_dram = 0;
static uint64_t load_pot_mmio = 0;
static uint64_t load_pot_consecutive = 0;
static uint64_t load_pot_repeat_addr = 0;
static uint64_t load_pot_stride4 = 0;
static uint64_t load_pot_stride8 = 0;
static uint64_t load_pot_stride16 = 0;
static uint64_t load_pot_same_stride = 0;
static uint64_t load_pot_store_same_prev_load_word = 0;

static uint64_t dcache_load_hit_total = 0;
static uint64_t dcache_load_miss_total = 0;
static uint64_t dcache_store_hit_total = 0;
static uint64_t dcache_store_miss_total = 0;
static uint64_t dcache_refill_wait_cycles = 0;
static uint64_t dcache_mmio_bypass_total = 0;
static uint64_t scrc16_commit_total = 0;

// ============================================================
// 指令镜像，用于打印 Spike 当前 PC 对应的“应取指令”
// ============================================================

static std::vector<uint32_t> irom_words;
static std::vector<uint32_t> dram_words;

static constexpr uint32_t DATASET_IROM_BASE = 0x80000000u;
static constexpr uint32_t DATASET_DRAM_BASE = 0x80100000u;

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

static bool is_counter_csr_read(uint32_t inst)
{
    if ((inst & 0x7fu) != 0x73u) return false;

    const uint32_t csr_addr = (inst >> 20) & 0xfffu;
    return csr_addr == 0xb00u ||  // mcycle
           csr_addr == 0xb80u ||  // mcycleh
           csr_addr == 0xb02u ||  // minstret
           csr_addr == 0xb82u ||  // minstreth
           csr_addr == 0xc00u ||  // cycle
           csr_addr == 0xc80u ||  // cycleh
           csr_addr == 0xc01u ||  // time
           csr_addr == 0xc81u ||  // timeh
           csr_addr == 0xc02u ||  // instret
           csr_addr == 0xc82u;    // instreth
}

// Custom-0 encoding used by the CoreMark CRC accelerator:
//   scrc16 rd, rs1, rs2
//   rd = crcu16(rs1[15:0], rs2[15:0]), zero-extended to XLEN.
static bool is_scrc16_instruction(uint32_t inst)
{
    return (inst & 0xfe00707fu) == 0x0000000bu;
}

static uint16_t coremark_crc8_ref(uint8_t data, uint16_t crc)
{
    for (unsigned bit = 0; bit < 8; ++bit) {
        const bool mix = ((data >> bit) & 1u) ^ (crc & 1u);
        crc >>= 1;
        if (mix) crc ^= 0xa001u;
    }
    return crc;
}

static uint32_t scrc16_ref(uint32_t newval, uint32_t old_crc)
{
    uint16_t crc = coremark_crc8_ref(
        static_cast<uint8_t>(newval),
        static_cast<uint16_t>(old_crc)
    );
    crc = coremark_crc8_ref(static_cast<uint8_t>(newval >> 8), crc);
    return static_cast<uint32_t>(crc);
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

    const double elapsed_us = static_cast<double>(cycle_count) / cpu_freq_mhz;
    const double estimated_mips = ratio_or_zero(committed, cycles) * cpu_freq_mhz;
    std::cout << "[FREQ-STATS] cpu_mhz=" << cpu_freq_mhz
              << " elapsed_us=" << elapsed_us
              << " mips=" << estimated_mips
              << "\n";

    std::cout << "[CUSTOM-STATS] scrc16=" << scrc16_commit_total << "\n";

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

    std::cout << "[STALL-STATS] raw=" << stall_raw_total
              << " load_wait=" << stall_load_wait_total
              << " mul=" << stall_mul_wait_total
              << " div=" << stall_div_wait_total
              << " branch_flush=" << stall_branch_flush_total
              << " trap_flush=" << stall_trap_flush_total
              << " committed=" << stall_committed_total
              << "\n";
    std::cout << "[RAW-STATS] id_ex=" << raw_id_ex_total
              << " id_ex_load=" << raw_id_ex_load_total
              << " id_ex_mul=" << raw_id_ex_mul_total
              << " id_ex_div=" << raw_id_ex_div_total
              << " id_ex_csr=" << raw_id_ex_csr_total
              << " id_ex_forwardable=" << raw_id_ex_forwardable_total
              << " ex1_ex2_load=" << raw_ex1_ex2_load_total
              << "\n";
    std::cout << "[LOAD-POT-STATS] total=" << load_pot_total
              << " dram=" << load_pot_dram
              << " mmio=" << load_pot_mmio
              << " consecutive=" << load_pot_consecutive
              << " repeat_addr=" << load_pot_repeat_addr
              << " stride4=" << load_pot_stride4
              << " stride8=" << load_pot_stride8
              << " stride16=" << load_pot_stride16
              << " same_stride=" << load_pot_same_stride
              << " store_same_prev_load_word=" << load_pot_store_same_prev_load_word
              << "\n";
    const uint64_t dcache_load_total = dcache_load_hit_total + dcache_load_miss_total;
    std::cout << "[DCACHE-STATS] load_hit=" << dcache_load_hit_total
              << " load_miss=" << dcache_load_miss_total
              << " load_hit_rate=" << ratio_or_zero(dcache_load_hit_total * 100,
                                                       dcache_load_total)
              << "% store_hit=" << dcache_store_hit_total
              << " store_miss=" << dcache_store_miss_total
              << " refill_wait_cycles=" << dcache_refill_wait_cycles
              << " mmio_bypass=" << dcache_mmio_bypass_total
              << "\n";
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
        // 兼容极少数带逗号/分号的输入，但正常应为 prepare.py 生成的纯十六进制文本。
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

    if (pc >= DATASET_IROM_BASE) {
        uint32_t index = (pc - DATASET_IROM_BASE) >> 2;
        if (index < irom_words.size()) {
            return irom_words[index];
        }
    }

    if (pc >= DATASET_DRAM_BASE) {
        uint32_t index = (pc - DATASET_DRAM_BASE) >> 2;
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

static void print_difftest_context()
{
    // fail_and_exit() appends the mismatching commit first, so only print the
    // records before its final entry.  This is an instruction predecessor
    // window, not an additional CPU operation.
    if (difftest_context_count == 0 || history.size() <= 1) return;

    const size_t available = history.size() - 1;
    const size_t count = (difftest_context_count < available)
                           ? difftest_context_count
                           : available;
    const size_t begin = available - count;

    std::cerr << "\n========== Difftest predecessor context: "
              << count << " commits before first mismatch ==========\n";
    for (size_t index = begin; index < available; ++index) {
        const CommitRecord& rec = history[index];
        std::cerr << "#" << std::dec << rec.commit_id
                  << " cycle=" << rec.cycle
                  << " PC=" << hex32(rec.rtl_pc)
                  << " INST=" << hex32(rec.rtl_inst)
                  << " rd=x" << std::dec << rec.waddr
                  << " wen=" << (rec.wen ? 1 : 0)
                  << " wdata=" << hex32(rec.rtl_wdata)
                  << "\n";
    }
    std::cerr << "===============================================================\n";
}

[[noreturn]] static void fail_and_exit(const std::string& reason, const CommitRecord& current)
{
    push_history(current);

    std::cerr << "\n[Difftest Error] " << reason << "\n";
    print_difftest_context();
    print_history();
    print_sim_stats(current_cycle + 1, commit_count);

    close_wave();
    std::exit(1);
}

static void maybe_print_progress(const CommitRecord& rec)
{
    if (!dataset_mode) return;

    if (current_cycle >= next_progress_cycle) {
        std::cout << "[DATASET-PROGRESS] ";
        print_commit_line(rec, "");
        std::cout.flush();

        while (next_progress_cycle <= current_cycle) {
            next_progress_cycle += progress_interval;
        }
    }
}

static void check_dataset_final_idle_loop(const CommitRecord& rec)
{
    if (!dataset_mode || dataset_finish_requested) {
        return;
    }

    bool is_final_idle_pc = is_dataset_final_idle_pc(rec.rtl_pc);
    bool is_final_idle = is_final_idle_pc &&
                         (rec.rtl_inst == DATASET_FINAL_IDLE_INST);

    if (is_final_idle) {
        if (dataset_final_idle_seen != 0 &&
            dataset_final_idle_pc_seen != rec.rtl_pc) {
            dataset_final_idle_seen = 0;
        }

        dataset_final_idle_pc_seen = rec.rtl_pc;
        dataset_final_idle_seen++;

        if (dataset_final_idle_seen == 1) {
            std::cout << "[DATASET] Final idle loop observed first time at cycle="
                      << std::dec << rec.cycle
                      << ", commit=" << rec.commit_id
                      << ", PC=" << hex32(rec.rtl_pc)
                      << ", INST=" << hex32(rec.rtl_inst) << "\n";
        }

        if (dataset_final_idle_seen >= DATASET_FINAL_IDLE_STABLE_COUNT) {
            std::cout << "\n======================================\n";
            std::cout << "[DATASET REACHED FINAL IDLE LOOP]\n";
            std::cout << "PC=" << hex32(rec.rtl_pc)
                      << " INST=" << hex32(rec.rtl_inst) << "\n";
            std::cout << "accepted_final_idle_pcs="
                      << hex32(DATASET_FINAL_IDLE_PC_SRC2) << ","
                      << hex32(DATASET_FINAL_IDLE_PC_OLD) << ","
                      << hex32(DATASET_FINAL_IDLE_PC_COE) << "\n";
            std::cout << "stable_count=" << std::dec << dataset_final_idle_seen << "\n";
            std::cout << "cycle=" << rec.cycle << "\n";
            std::cout << "commit_count=" << rec.commit_id << "\n";
            std::cout << "dataset_flat_mmio="
                      << (dataset_flat_mmio ? "enabled" : "disabled") << "\n";
            std::cout << "======================================\n";

            dataset_finish_requested = true;
        }
    } else {
        dataset_final_idle_seen = 0;
        dataset_final_idle_pc_seen = 0;
    }
}

// ============================================================
// 差分接口 DPI-C 回调：RTL 每提交一条指令会调用一次
// ============================================================

extern "C" void stall_stat_step(char raw_stall,
                                char load_wait_stall,
                                char mul_wait_stall,
                                char div_wait_stall,
                                char branch_flush,
                                char trap_flush,
                                char committed,
                                char raw_id_ex,
                                char raw_id_ex_load,
                                char raw_id_ex_mul,
                                char raw_id_ex_div,
                                char raw_id_ex_csr,
                                char raw_id_ex_forwardable,
                                char raw_ex1_ex2_load)
{
    if (raw_stall != 0)       stall_raw_total++;
    if (load_wait_stall != 0) stall_load_wait_total++;
    if (mul_wait_stall != 0)  stall_mul_wait_total++;
    if (div_wait_stall != 0)  stall_div_wait_total++;
    if (branch_flush != 0)    stall_branch_flush_total++;
    if (trap_flush != 0)      stall_trap_flush_total++;
    if (committed != 0)       stall_committed_total++;
    if (raw_id_ex != 0)              raw_id_ex_total++;
    if (raw_id_ex_load != 0)         raw_id_ex_load_total++;
    if (raw_id_ex_mul != 0)          raw_id_ex_mul_total++;
    if (raw_id_ex_div != 0)          raw_id_ex_div_total++;
    if (raw_id_ex_csr != 0)          raw_id_ex_csr_total++;
    if (raw_id_ex_forwardable != 0)  raw_id_ex_forwardable_total++;
    if (raw_ex1_ex2_load != 0)       raw_ex1_ex2_load_total++;
}

extern "C" void load_potential_stat_step(char load_event,
                                         char dram_load,
                                         char mmio_load,
                                         char consecutive_load,
                                         char repeat_addr,
                                         char stride4,
                                         char stride8,
                                         char stride16,
                                         char same_stride,
                                         char store_same_prev_load_word)
{
    if (load_event != 0) load_pot_total++;
    if (dram_load != 0) load_pot_dram++;
    if (mmio_load != 0) load_pot_mmio++;
    if (consecutive_load != 0) load_pot_consecutive++;
    if (repeat_addr != 0) load_pot_repeat_addr++;
    if (stride4 != 0) load_pot_stride4++;
    if (stride8 != 0) load_pot_stride8++;
    if (stride16 != 0) load_pot_stride16++;
    if (same_stride != 0) load_pot_same_stride++;
    if (store_same_prev_load_word != 0) load_pot_store_same_prev_load_word++;
}

extern "C" void dcache_stat_step(char load_hit,
                                  char load_miss,
                                  char store_hit,
                                  char store_miss,
                                  char refill_wait,
                                  char mmio_bypass)
{
    if (load_hit != 0) dcache_load_hit_total++;
    if (load_miss != 0) dcache_load_miss_total++;
    if (store_hit != 0) dcache_store_hit_total++;
    if (store_miss != 0) dcache_store_miss_total++;
    if (refill_wait != 0) dcache_refill_wait_cycles++;
    if (mmio_bypass != 0) dcache_mmio_bypass_total++;
}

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

    if (is_scrc16_instruction(u_inst)) {
        scrc16_commit_total++;
    }

    // ------------------------------------------------------------
    // 1. 逐条提交记录默认关闭；仅在 +trace 时打印。
    //    稀疏进度、失败尾迹和最终统计不受此开关影响。
    // ------------------------------------------------------------
    if (detailed_commit_trace) {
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
        } else if (reg_waddr == 11) {
            last_a1 = reg_wdata;   // x11 (a1)
        } else if (reg_waddr == 12) {
            last_a2 = reg_wdata;   // x12 (a2)
        } else if (reg_waddr == 13) {
            last_a3 = reg_wdata;   // x13 (a3)
        } else if (reg_waddr == 14) {
            last_a4 = reg_wdata;   // x14 (a4)
        } else if (reg_waddr == 15) {
            last_a5 = reg_wdata;   // x15 (a5)
        } else if (reg_waddr == 16) {
            last_a6 = reg_wdata;   // x16 (a6)
        } else if (reg_waddr == 17) {
            last_a7 = reg_wdata;   // x17 (a7)
        } else if (reg_waddr == 31) {
            last_t6 = reg_wdata;   // x31 (t6)
        }
    }

    // ------------------------------------------------------------
    // 3. ECALL 退出只用于 tests 下的 C 单测。
    //    数据集目标不会传 +ecall_exit，因此官方程序内部的 ecall/mret
    //    不会被误认为仿真结束。
    // ------------------------------------------------------------
    if (ecall_exit && u_inst == 0x00000073u) {
        if (last_a7 == 93) {
            std::cout << "\n======================================\n";
            std::cout << "[ECALL DETECTED!] PC = "
                      << hex32(u_pc) << "\n";

            if (last_t6 == 0x434d4b31u) {
                std::cout << "[COREMARK-RESULT]"
                          << " iterations=" << std::dec << last_a1
                          << " elapsed_ticks=" << last_a0
                          << " seedcrc=" << hex32(last_a2 & 0xffffu)
                          << " crclist=" << hex32(last_a3 & 0xffffu)
                          << " crcmatrix=" << hex32(last_a4 & 0xffffu)
                          << " crcstate=" << hex32(last_a5 & 0xffffu)
                          << " crcfinal=" << hex32(last_a6 & 0xffffu)
                          << " validation=" << (last_gp == 1 ? "PASS" : "FAIL")
                          << "\n";
            }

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
            } else if ((last_gp & 1u) != 0u) {
                std::cerr << "[TEST FAILED] riscv-tests gp="
                          << hex32(last_gp)
                          << ", testnum=" << std::dec << (last_gp >> 1)
                          << ", a0=" << hex32(last_a0) << "\n";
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
    // 4. 形成本条提交记录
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
    // 5. 仅 RTL 模式
    // ------------------------------------------------------------
    if (no_difftest) {
        rec.spike_pc = 0;
        rec.spike_inst_valid = false;
        push_history(rec);
        maybe_print_progress(rec);
        check_dataset_final_idle_loop(rec);

        commit_count++;

        if (!ignore_x31_fail && wen && reg_waddr == 31) {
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

    // 当前 Spike PC，也就是“正确差分模型下一条应该提交的 PC”。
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
    // 7. 让 Spike 执行一条指令，然后比较写回寄存器。
    //    本地 Spike 不认识 custom-0，因此 SCRC16 由测试平台按完全
    //    相同的语义执行；其他指令仍交给 Spike。
    // ------------------------------------------------------------
    if (is_scrc16_instruction(u_inst)) {
        const uint32_t rd  = (u_inst >> 7) & 0x1fu;
        const uint32_t rs1 = (u_inst >> 15) & 0x1fu;
        const uint32_t rs2 = (u_inst >> 20) & 0x1fu;
        const uint32_t rs1_value = static_cast<uint32_t>(
            spike_cpu->get_state()->XPR[rs1]
        );
        const uint32_t rs2_value = static_cast<uint32_t>(
            spike_cpu->get_state()->XPR[rs2]
        );
        const uint32_t result = scrc16_ref(rs1_value, rs2_value);

        if (rd != 0) {
            spike_cpu->get_state()->XPR.write(rd, static_cast<reg_t>(result));
        }
        spike_cpu->get_state()->pc = static_cast<reg_t>(spike_pc + 4u);
    } else {
        spike_cpu->step(1);
    }

    if (wen && reg_waddr != 0) {
        const bool skip_wdata_compare = is_counter_csr_read(u_inst);
        uint32_t spike_wdata =
            static_cast<uint32_t>(spike_cpu->get_state()->XPR[reg_waddr]);

        rec.spike_wdata = spike_wdata;
        rec.spike_wdata_valid = true;

        if (skip_wdata_compare) {
            spike_cpu->get_state()->XPR.write(
                reg_waddr,
                static_cast<reg_t>(reg_wdata)
            );
            rec.spike_wdata = reg_wdata;
        } else if (reg_wdata != spike_wdata) {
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
    check_dataset_final_idle_loop(rec);

    commit_count++;
}

// ============================================================
// 主函数
// ============================================================

int main(int argc, char** argv)
{
    Verilated::commandArgs(argc, argv);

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
        } else if (arg == "+ignore_x31_fail") {
            ignore_x31_fail = true;
        } else if (arg.rfind("+difftest_context=", 0) == 0) {
            std::string value = arg.substr(std::string("+difftest_context=").size());
            difftest_context_count = static_cast<size_t>(std::strtoull(value.c_str(), nullptr, 0));
        } else if (arg == "+dataset_mode") {
            dataset_mode = true;
        } else if (arg == "+dataset_flat_mmio") {
            dataset_flat_mmio = true;
        } else if (arg == "+no_wave") {
            no_wave = true;
        } else if (arg == "+vcd" || arg == "+wave") {
            wave_requested = true;
        } else if (arg == "+trace") {
            detailed_commit_trace = true;
        } else if (arg == "+uart_console") {
            uart_console_enabled = true;
        } else if (arg.rfind("+uart_command=", 0) == 0) {
            uart_console_command = arg.substr(std::string("+uart_command=").size());
            uart_console_enabled = true;
        } else if (arg.rfind("+max_cycles=", 0) == 0) {
            std::string value = arg.substr(std::string("+max_cycles=").size());
            max_cycles = std::strtoull(value.c_str(), nullptr, 0);
        } else if (arg.rfind("+cpu_freq_mhz=", 0) == 0) {
            std::string value = arg.substr(std::string("+cpu_freq_mhz=").size());
            cpu_freq_mhz = std::strtod(value.c_str(), nullptr);
            if (!(cpu_freq_mhz > 0.0)) cpu_freq_mhz = 350.0;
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
                  << "[+no_difftest] [+ecall_exit] [+ignore_x31_fail] [+difftest_context=N] "
                  << "[+dataset_mode] [+dataset_flat_mmio] "
                  << "[+vcd|+wave] [+no_wave] [+trace] [+uart_console] [+uart_command=CMD] "
                  << "[+max_cycles=N] [+cpu_freq_mhz=N] "
                  << "[+progress_interval=N] [+history_size=N]\n";
        return 1;
    }

    // 加载十六进制镜像，用于打印 Spike PC 对应的指令、以及检测取指不一致。
    // The RTL already uses +quiet_commit solely to gate its per-commit debug
    // displays.  Add that existing output-only control by default, before the
    // model is constructed.  An explicit +trace leaves those displays enabled.
    if (!detailed_commit_trace) {
        const char* quiet_commit_arg[] = {"+quiet_commit"};
        Verilated::commandArgsAdd(1, quiet_commit_arg);
    }

    // VCD creation and Verilator trace collection are opt-in.  +no_wave
    // retains its existing role as an explicit override for batch scripts.
    vcd_enabled = wave_requested && !no_wave;
    Verilated::traceEverOn(vcd_enabled);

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

    if (dataset_mode) {
        std::cout << "[DATASET] Long official test mode enabled\n";
        std::cout << "[DATASET] dataset_flat_mmio="
                  << (dataset_flat_mmio ? "enabled" : "disabled")
                  << "  (enabled=core_diff, disabled=dataset/real-MMIO)\n";
        std::cout << "[DATASET] max_cycles=" << std::dec << max_cycles
                  << ", progress_interval=" << progress_interval
                  << ", history_size=" << history_size << "\n";
    }

    if (no_difftest) {
        std::cout << "[Difftest] Disabled by +no_difftest\n";
    } else {
        std::cout << "[Spike] Loading ELF from: "
                  << elf_file_path << std::endl;
    }

    if (detailed_commit_trace) {
        std::cout << "[TRACE] Detailed per-commit PC/instruction trace enabled (+trace)\n";
    }
    if (uart_console_enabled) {
        std::cout << "[UART] Interactive console enabled; waiting for the MSH prompt.\n";
        if (!uart_console_command.empty()) {
            std::cout << "[UART] Command will be injected after the prompt: "
                      << uart_console_command << "\n";
        }
    }

    // ------------------------------------------------------------
    // 创建 RTL 顶层与 VCD 波形
    // ------------------------------------------------------------
    Vstudent_top* top = new Vstudent_top();
    top->cpu_uart_rx_valid = 0;
    top->cpu_uart_rx_data = 0;
    top->cpu_uart_tx_busy = 0;

    if (vcd_enabled) {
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
    } else if (no_wave) {
        std::cout << "[VCD] Disabled by +no_wave\n";
    } else {
        std::cout << "[VCD] Disabled by default; use +vcd or +wave to enable\n";
    }

    // ------------------------------------------------------------
    // 创建 Spike
    // ------------------------------------------------------------
    if (!no_difftest) {
        cfg_t cfg;
        cfg.isa = "rv32im_zicsr";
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

    while (!Verilated::gotFinish() &&
           !dataset_finish_requested &&
           !uart_console_input_closed &&
           ticks < max_cycles) {
        current_cycle = ticks;

        uart_console_drive(top);

        top->w_cpu_clk = 0;
        top->w_clk_50Mhz = 0;
        top->eval();
        if (tfp) tfp->dump(ticks * 10);

        top->w_cpu_clk = 1;
        top->w_clk_50Mhz = 1;
        top->eval();
        uart_console_observe(top);
        if (tfp) tfp->dump(ticks * 10 + 5);

        ticks++;
    }

    std::cout << "Simulation Finished. ticks="
              << std::dec << ticks
              << ", committed instructions="
              << commit_count << std::endl;

    if (dataset_finish_requested) {
        std::cout << "[SIM] Stopped because official dataset final idle loop was reached.\n";
    }

    if (uart_console_input_closed) {
        std::cout << "[UART] Standard input closed; stopping interactive simulation.\n";
    }

    if (ticks >= max_cycles) {
        std::cerr << "[SIM] Reached max_cycles without explicit PASS/FAIL.\n";
        if (dataset_mode) {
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
