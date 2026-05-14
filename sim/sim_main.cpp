/**
 * sim_main.cpp - Verilator仿真平台的C++顶层
 *
 * 功能：
 * 1. 提供时钟和复位
 * 2. 提供虚拟按键和开关输入
 * 3. 日志系统：
 *    - 每1000万周期输出一次PC执行位置
 *    - 外设写入时输出
 * 4. 周期限制：30亿周期
 *
 * 内存模型（IROM/BRAM）在RTL内部通过$readmemh初始化
 *
 * 编译：verilator --cc --exe -j6 -O2 sim_main.cpp ...
 */

#include <iostream>
#include <fstream>
#include <iomanip>
#include <string>
#include <sstream>
#include <cstdint>
#include <ctime>
#include <sys/time.h>
#include <verilated.h>
#include "Vstudent_top.h"             // 包含student_top模块

// ============================================================
// 全局配置
// ============================================================
#define MAX_CYCLES         3000000000ULL   // 30亿周期上限
#define LOG_INTERVAL       10000000ULL    // 每1000万周期输出一次PC
#define CLK_PERIOD_NS      10              // 时钟周期（ns）

// 地址定义（与perip_bridge.sv保持一致）
#define LED_ADDR           0x80200040U
#define SEG_ADDR           0x80200020U

// 程序结束指令：JAL x0, 0 (jal x0, 0 无限循环)
// 当CPU执行到此指令时，表示程序正常结束
#define HALT_INSTR         0x0000006fU

// 对比模式：启用 Spike trace 对比
#define ENABLE_SPIKE_COMPARE 1
#define SPIKE_TRACE_FILE    "spike_trace.txt"

// ============================================================
// 全局变量
// ============================================================
static vluint64_t g_cycle_count = 0;       // 全局周期计数
static std::ofstream g_log_file;          // 日志文件句柄
static std::string g_log_path;             // 日志文件路径
static time_t g_sim_start_time;            // 仿真开始时间

// 外设状态（用于日志）
static uint32_t g_led = 0;
static uint32_t g_seg_wdata = 0;
static uint64_t g_sw_input = 0;    // SW0[31:0] | SW1[63:32]
static uint8_t  g_key_input = 0;

// ============================================================
// 日志系统
// ============================================================
static std::string timestamp() {
    time_t now = time(nullptr);
    struct tm* t = localtime(&now);
    char buf[32];
    strftime(buf, sizeof(buf), "%Y-%m-%d %H:%M:%S", t);
    return std::string(buf);
}

static std::string hex8(uint32_t val) {
    std::ostringstream ss;
    ss << "0x" << std::uppercase << std::hex << std::setfill('0') << std::setw(8) << val;
    return ss.str();
}

static void init_log(const std::string& log_dir) {
    // 生成日志文件名
    time_t now = time(nullptr);
    struct tm* t = localtime(&now);
    char filename[64];
    strftime(filename, sizeof(filename), "sim_%Y%m%d_%H%M%S.log", t);
    g_log_path = log_dir + "/" + std::string(filename);

    g_log_file.open(g_log_path, std::ios::out | std::ios::trunc);
    if (!g_log_file.is_open()) {
        std::cerr << "[ERROR] Cannot open log file: " << g_log_path << std::endl;
        exit(1);
    }

    g_log_file << "==================================================" << std::endl;
    g_log_file << "  myCPU Verilator Simulation Log" << std::endl;
    g_log_file << "  Started: " << timestamp() << std::endl;
    g_log_file << "  Max Cycles: " << MAX_CYCLES << std::endl;
    g_log_file << "  Log Interval: " << LOG_INTERVAL << " cycles" << std::endl;
    g_log_file << "==================================================" << std::endl;
    g_log_file << std::endl;

    std::cout << "[LOG] Log file: " << g_log_path << std::endl;
}

static void close_log() {
    if (g_log_file.is_open()) {
        g_log_file << std::endl;
        g_log_file << "==================================================" << std::endl;
        g_log_file << "  Simulation Ended: " << timestamp() << std::endl;
        g_log_file << "  Total Cycles: " << g_cycle_count << std::endl;
        g_log_file << "==================================================" << std::endl;
        g_log_file.close();
    }
}

static void log_print(const std::string& msg) {
    std::cout << msg << std::endl;
    if (g_log_file.is_open()) {
        g_log_file << msg << std::endl;
    }
}

// ============================================================
// Spike Trace 对比
// ============================================================
#if ENABLE_SPIKE_COMPARE
#include <vector>
static std::vector<uint32_t> g_spike_pc_trace;  // Spike 参考 PC 序列
static uint32_t g_wb_instruction_count = 0;      // WB 指令计数
static bool g_spike_compare_enabled = false;

// 加载 Spike trace 文件
// 格式：每行一个 PC 地址（十六进制）
static void load_spike_trace(const std::string& filename) {
    std::ifstream trace_file(filename);
    if (!trace_file.is_open()) {
        std::cerr << "[WARN] Spike trace file not found: " << filename << std::endl;
        std::cerr << "[WARN] Running without Spike comparison." << std::endl;
        g_spike_compare_enabled = false;
        return;
    }

    std::string line;
    while (std::getline(trace_file, line)) {
        // 跳过空行和注释
        if (line.empty() || line[0] == '#') continue;

        // 解析十六进制 PC 地址
        uint32_t pc = 0;
        std::stringstream ss;
        ss << std::hex << line;
        ss >> pc;

        g_spike_pc_trace.push_back(pc);
    }
    trace_file.close();

    g_spike_compare_enabled = true;
    log_print("[SPIKE] Loaded " + std::to_string(g_spike_pc_trace.size()) +
               " instructions from Spike trace.");
}

// 对比 myCPU 和 Spike 的 PC
static bool compare_with_spike(uint32_t cpu_pc, uint32_t cpu_instr) {
    // 无论是否启用对比，都增加计数
    g_wb_instruction_count++;

    if (!g_spike_compare_enabled) return true;

    if (g_wb_instruction_count > g_spike_pc_trace.size()) {
        log_print("[ERROR] Spike trace ended but CPU still running!");
        log_print("[ERROR] CPU instruction count: " + std::to_string(g_wb_instruction_count));
        log_print("[ERROR] Spike instruction count: " + std::to_string(g_spike_pc_trace.size()));
        return false;
    }

    // 索引从 0 开始，所以要 -1
    uint32_t spike_pc = g_spike_pc_trace[g_wb_instruction_count - 1];

    if (cpu_pc != spike_pc) {
        log_print("");
        log_print("[MISMATCH] PC mismatch detected!");
        log_print("  WB#:     " + std::to_string(g_wb_instruction_count));
        log_print("  CPU PC:  " + hex8(cpu_pc));
        log_print("  Spike PC: " + hex8(spike_pc));
        log_print("  Instruction: " + hex8(cpu_instr));
        return false;
    }

    return true;
}
#endif

// 周期日志：每LOG_INTERVAL周期输出一次
static void log_cycle_progress(uint32_t led, uint32_t seg) {
    g_log_file << "[" << timestamp() << "] "
               << "Cycle: " << std::dec << g_cycle_count
               << " | LED: " << hex8(led)
               << " | SEG: " << hex8(seg)
               << std::endl;

    // 同时输出到控制台（带进度指示）
    if ((g_cycle_count % (LOG_INTERVAL * 10)) == 0) {
        std::cout << "\r[CYCLE " << std::dec << (g_cycle_count / 1000000) << "M] "
                  << "LED=" << hex8(led)
                  << "          " << std::flush;
    }
}

// ============================================================
// 仿真主循环
// ============================================================
int main(int argc, char** argv) {
    std::cout << "==================================================" << std::endl;
    std::cout << "  myCPU Verilator Simulation Platform" << std::endl;
    std::cout << "==================================================" << std::endl;

    // 解析命令行参数
    std::string log_dir = "logs";
    bool enable_vcd = true;
    uint32_t sw_input = 0;
    uint8_t key_input = 0;

    for (int i = 1; i < argc; i++) {
        std::string arg = argv[i];
        if (arg == "--log-dir" && i + 1 < argc) {
            log_dir = argv[++i];
        } else if (arg == "--no-vcd") {
            enable_vcd = false;
        } else if (arg == "--sw" && i + 1 < argc) {
            sw_input = std::stoul(argv[++i], nullptr, 16);
        } else if (arg == "--key" && i + 1 < argc) {
            key_input = std::stoi(argv[++i], nullptr, 16) & 0xFF;
        } else if (arg == "-h" || arg == "--help") {
            std::cout << "Usage: " << argv[0] << " [options]" << std::endl;
            std::cout << "  --log-dir <path> Log directory (default: logs)" << std::endl;
            std::cout << "  --no-vcd         Disable VCD waveform generation" << std::endl;
            std::cout << "  --sw <hex>       Set SW input value (default: 0)" << std::endl;
            std::cout << "  --key <hex>      Set KEY input value (default: 0)" << std::endl;
            return 0;
        }
    }

    // 创建日志目录
    std::string mkdir_cmd = "mkdir -p " + log_dir;
    system(mkdir_cmd.c_str());

    // 初始化日志
    init_log(log_dir);
    g_sim_start_time = time(nullptr);

    log_print("[INIT] Starting simulation...");
    log_print("[INIT] SW input: " + hex8(sw_input));
    log_print("[INIT] KEY input: 0x" + std::to_string(key_input));

#if ENABLE_SPIKE_COMPARE
    // 加载 Spike 参考 trace
    std::string trace_path = log_dir + "/../" + SPIKE_TRACE_FILE;
    log_print("[SPIKE] Loading reference trace from: " + trace_path);
    load_spike_trace(trace_path);
#endif

    // 初始化Verilator
    Verilated::commandArgs(argc, argv);

    // 创建顶层模块
    Vstudent_top* top = new Vstudent_top;

    log_print("[INIT] Reset sequence starting...");

    // ============================================================
    // 复位序列
    // ============================================================
    top->w_clk_rst = 1;    // 复位有效（高电平）
    top->w_cpu_clk = 0;
    top->w_clk_50Mhz = 0;
    top->virtual_sw = sw_input;
    top->virtual_key = key_input;

    // 执行5个时钟周期复位
    for (int i = 0; i < 5; i++) {
        top->w_cpu_clk = 0;
        top->eval();
        
        top->w_cpu_clk = 1;
        top->eval();
    }

    top->w_clk_rst = 0;    // 释放复位
    log_print("[RST] Reset released, simulation started.");
    log_print("==================================================");

    // ============================================================
    // 主仿真循环
    // ============================================================
    while (!Verilated::gotFinish() && g_cycle_count < MAX_CYCLES) {
        // 时钟低电平
        top->w_cpu_clk = 0;
        top->w_clk_50Mhz = (g_cycle_count % 5 == 0) ? 1 : 0;  // 50MHz时钟
        top->eval();

        // 时钟高电平
        top->w_cpu_clk = 1;
        top->eval();

        // 周期计数
        g_cycle_count++;

        // 读取外设输出（用于日志）
        g_led = top->virtual_led;
        g_seg_wdata = top->virtual_seg;

        // ============================================================
        // 调试输出：WB_VALID=1 时输出指令执行信息（用于对比 Spike）
        // ============================================================
        if (top->virtual_wb_valid) {
            uint32_t wb_pc = top->virtual_wb_pc;
            uint32_t wb_inst = top->virtual_wb_instr;

            std::string wb_msg = "[WB] #" + std::to_string(g_wb_instruction_count + 1)
                               + " | Cycle " + std::to_string(g_cycle_count)
                               + " | PC: " + hex8(wb_pc)
                               + " | INST: " + hex8(wb_inst);
            log_print(wb_msg);

#if ENABLE_SPIKE_COMPARE
            // 对比 myCPU 和 Spike
            if (!compare_with_spike(wb_pc, wb_inst)) {
                log_print("");
                log_print("[FAIL] Spike comparison FAILED!");
                log_print("[FAIL] Stopping simulation.");
                log_print("");
                break;
            }
#endif
        }

        // 检测程序结束指令（0x0000006f = JAL x0, 0 → 无限循环）
        // 当CPU执行到这条指令时，程序正常结束
        uint32_t curr_instr = top->virtual_wb_valid ? top->virtual_wb_instr : top->virtual_instr;
        bool halt_instr = (curr_instr == HALT_INSTR);

        if (halt_instr && top->virtual_wb_valid) {
            // 停止仿真：输出最终结果
            log_print("");
            log_print("[HALT] Halt instruction (0x0000006f) detected!");
            log_print("[HALT] Program terminated normally.");
            log_print("[HALT] Cycle: " + std::to_string(g_cycle_count));
            log_print("[HALT] LED: " + hex8(g_led));
            log_print("[HALT] SEG: " + hex8(g_seg_wdata));
            log_print("[HALT] PC:  " + hex8(top->virtual_pc));
            break;
        }

        // 每LOG_INTERVAL周期输出一次
        if ((g_cycle_count % LOG_INTERVAL) == 0) {
            log_cycle_progress(g_led, g_seg_wdata);
        }

        // 检测程序终止（通过LED输出稳定判断）
        // 或者可以通过其他方式判断（如UART输出）
    }

    // ============================================================
    // 仿真结束
    // ============================================================
    log_print("");
    log_print("==================================================");
    log_print("[END] Simulation completed.");

    // 统计信息
    time_t sim_end_time = time(nullptr);
    double sim_duration = difftime(sim_end_time, g_sim_start_time);

    log_print("[STATS] Total cycles: " + std::to_string(g_cycle_count));
    log_print("[STATS] Simulation time: " + std::to_string((int)sim_duration) + " seconds");
    log_print("[STATS] Cycles per second: " + std::to_string((int)(g_cycle_count / sim_duration)));
    log_print("[STATS] Final LED: " + hex8(g_led));
    log_print("[STATS] Final SEG: " + hex8(g_seg_wdata));

#if ENABLE_SPIKE_COMPARE
    if (g_spike_compare_enabled) {
        log_print("");
        log_print("==================================================");
        log_print("[SPIKE] Comparison Summary:");
        log_print("[SPIKE] Instructions compared: " + std::to_string(g_wb_instruction_count));
        log_print("[SPIKE] Reference instructions: " + std::to_string(g_spike_pc_trace.size()));

        if (g_wb_instruction_count < g_spike_pc_trace.size()) {
            log_print("[WARN] Spike trace has more instructions than CPU executed!");
            log_print("[WARN] Possible issue: CPU stopped early or trace mismatch");
        } else if (g_wb_instruction_count > g_spike_pc_trace.size()) {
            log_print("[WARN] CPU executed more instructions than Spike trace!");
            log_print("[WARN] Possible issue: Extra loop or incorrect termination");
        } else {
            log_print("[PASS] All instructions match Spike reference!");
        }
        log_print("==================================================");
    }
#endif

    if (g_cycle_count >= MAX_CYCLES) {
        log_print("[WARN] Simulation terminated due to cycle limit!");
    }

    // 清理
    delete top;

    close_log();

    std::cout << std::endl;
    std::cout << "[DONE] Simulation finished. See log: " << g_log_path << std::endl;

    return 0;
}
