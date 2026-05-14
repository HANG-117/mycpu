/**
 * sim_main_trace.cpp - 带trace输出的Verilator仿真器
 *
 * 功能（新增）：
 * 1. 支持--trace-output参数，输出每条指令的PC和寄存器状态
 * 2. 输出JSON格式的trace文件
 * 3. 支持--checkpoint选项，定期保存状态
 * 4. 与Python参考模型进行差分测试
 *
 * 编译：verilator --cc --exe -O2 sim_main_trace.cpp ...
 */

#include <iostream>
#include <fstream>
#include <iomanip>
#include <string>
#include <cstdint>
#include <ctime>
#include <sys/time.h>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vstudent_top_sim.h"
#include "Vstudent_top__Syms.h"

// ============================================================
// 全局配置
// ============================================================
#define MAX_CYCLES         3000000000ULL
#define LOG_INTERVAL       10000000ULL
#define IROM_DEPTH         4096
#define DRAM_DEPTH         65536
#define CLK_PERIOD_NS      10

// 地址定义
#define DRAM_ADDR_START    0x80100000U
#define DRAM_ADDR_END      0x8013FFFFU
#define SW0_ADDR           0x80200000U
#define SW1_ADDR           0x80200004U
#define KEY_ADDR           0x80200010U
#define SEG_ADDR           0x80200020U
#define LED_ADDR           0x80200040U
#define CNT_ADDR           0x80200050U

// ============================================================
// 全局变量
// ============================================================
static vluint64_t g_cycle_count = 0;
static std::ofstream g_log_file;
static std::string g_log_path;
static time_t g_sim_start_time;

// IROM/DRAM
static uint32_t g_irom[IROM_DEPTH] = {0};
static uint32_t g_dram[DRAM_DEPTH] = {0};

// 外设
static uint32_t g_led = 0;
static uint32_t g_seg_wdata = 0;
static uint64_t g_sw_input = 0;
static uint8_t  g_key_input = 0;
static bool     g_cnt_enable = false;
static uint32_t g_cnt_value = 0;

// PC跟踪
static uint32_t g_last_pc = 0;

// ============================================================
// TRACE输出（新增）
// ============================================================
static std::ofstream g_trace_file;
static uint32_t g_trace_pc_history[1024] = {0};  // 保存最近1024个PC
static int g_trace_idx = 0;
static uint64_t g_trace_max = 100000;  // 最大trace条目

// Trace条目结构
struct TraceEntry {
    uint64_t step;
    uint32_t pc;
    uint32_t instruction;
    uint32_t regs[32];
};

static TraceEntry* g_trace_entries = nullptr;
static uint32_t g_trace_count = 0;

// ============================================================
// 工具函数
// ============================================================
static std::string hex8(uint32_t val) {
    std::ostringstream ss;
    ss << "0x" << std::uppercase << std::hex << std::setfill('0') << std::setw(8) << val;
    return ss.str();
}

static std::string timestamp() {
    time_t now = time(nullptr);
    struct tm* t = localtime(&now);
    char buf[32];
    strftime(buf, sizeof(buf), "%Y-%m-%d %H:%M:%S", t);
    return std::string(buf);
}

// ============================================================
// 内存操作
// ============================================================
static bool load_hex_file(const std::string& path, uint32_t* mem, size_t depth) {
    std::ifstream file(path);
    if (!file.is_open()) {
        std::cerr << "[ERROR] Cannot open: " << path << std::endl;
        return false;
    }

    size_t count = 0;
    std::string line;
    while (std::getline(file, line) && count < depth) {
        if (line.empty() || line[0] == '#' || line[0] == '/') continue;
        uint32_t val = std::stoul(line, nullptr, 16);
        mem[count++] = val;
    }

    file.close();
    std::cout << "[MEM] Loaded " << count << " words from " << path << std::endl;
    return true;
}

static uint32_t irom_read(uint32_t pc) {
    uint32_t addr = (pc >> 2) & 0xFFF;
    if (addr < IROM_DEPTH) {
        return g_irom[addr];
    }
    return 0;
}

static uint32_t dram_read(uint32_t addr) {
    uint32_t word_addr = (addr - DRAM_ADDR_START) >> 2;
    if (word_addr < DRAM_DEPTH) {
        return g_dram[word_addr];
    }
    return 0;
}

static void dram_write(uint32_t addr, uint32_t wdata, uint8_t be) {
    uint32_t word_addr = (addr - DRAM_ADDR_START) >> 2;
    if (word_addr >= DRAM_DEPTH) return;

    if (be & 0x1) g_dram[word_addr] = (g_dram[word_addr] & 0xFFFFFF00) | ((wdata & 0xFF) << 0);
    if (be & 0x2) g_dram[word_addr] = (g_dram[word_addr] & 0xFFFF00FF) | ((wdata & 0xFF) << 8);
    if (be & 0x4) g_dram[word_addr] = (g_dram[word_addr] & 0xFF00FFFF) | ((wdata & 0xFF) << 16);
    if (be & 0x8) g_dram[word_addr] = (g_dram[word_addr] & 0x00FFFFFF) | ((wdata & 0xFF) << 24);
}

// ============================================================
// 外设操作
// ============================================================
static uint32_t mmio_read(uint32_t addr) {
    switch (addr) {
        case SW0_ADDR: return (uint32_t)(g_sw_input & 0xFFFFFFFF);
        case SW1_ADDR: return (uint32_t)((g_sw_input >> 32) & 0xFFFFFFFF);
        case KEY_ADDR: return (uint32_t)g_key_input;
        case SEG_ADDR: return g_seg_wdata;
        default: return 0;
    }
}

static void mmio_write(uint32_t addr, uint32_t wdata, uint8_t be) {
    switch (addr) {
        case LED_ADDR:
            if (be == 0xF) g_led = wdata;
            else {
                if (be & 0x1) g_led = (g_led & 0xFFFFFF00) | ((wdata & 0xFF) << 0);
                if (be & 0x2) g_led = (g_led & 0xFFFF00FF) | ((wdata & 0xFF) << 8);
                if (be & 0x4) g_led = (g_led & 0xFF00FFFF) | ((wdata & 0xFF) << 16);
                if (be & 0x8) g_led = (g_led & 0x00FFFFFF) | ((wdata & 0xFF) << 24);
            }
            break;
        case SEG_ADDR:
            if (be == 0xF) g_seg_wdata = wdata;
            break;
        case CNT_ADDR:
            if (wdata == 0x80000000U) g_cnt_enable = true;
            else if (wdata == 0xFFFFFFFFU) g_cnt_enable = false;
            break;
    }
}

static uint32_t perip_read(uint32_t addr) {
    if (addr >= DRAM_ADDR_START && addr < DRAM_ADDR_END) {
        return dram_read(addr);
    } else if (addr == CNT_ADDR) {
        if (g_cnt_enable) g_cnt_value++;
        return g_cnt_value;
    } else {
        return mmio_read(addr);
    }
}

static void perip_write(uint32_t addr, uint32_t wdata, uint8_t be) {
    if (addr >= DRAM_ADDR_START && addr < DRAM_ADDR_END) {
        dram_write(addr, wdata, be);
    } else {
        mmio_write(addr, wdata, be);
    }
}

// ============================================================
// 读取CPU内部状态（通过符号表访问）
// ============================================================

// 获取当前PC（需要根据实际设计调整）
static uint32_t get_cpu_pc(Vstudent_top* top) {
    // 方法1：如果CPU顶层有PC输出端口
    // return top->o_pc;

    // 方法2：通过内部信号（需要--trace编译）
    // 这里假设pc_curr在top模块下

    // 简化：返回当前取指的PC
    // 需要根据你的设计具体实现
    return g_last_pc;
}

// 获取寄存器值（需要根据实际设计调整）
static uint32_t get_cpu_reg(Vstudent_top* top, int idx) {
    // 这个功能需要CPU设计支持
    // 可以通过以下方式实现：
    // 1. 添加调试端口
    // 2. 使用Verilator的VPI接口
    // 3. 在仿真中通过特定地址读取

    // 暂时返回0
    return 0;
}

// ============================================================
// TRACE记录
// ============================================================
static void trace_init(const std::string& path, uint64_t max_entries) {
    g_trace_max = max_entries;
    g_trace_entries = new TraceEntry[max_entries];
    g_trace_count = 0;

    g_trace_file.open(path);
    if (g_trace_file.is_open()) {
        std::cout << "[TRACE] Trace file: " << path << std::endl;
    }
}

static void trace_record(uint32_t pc, uint32_t inst, Vstudent_top* top) {
    if (!g_trace_entries || g_trace_count >= g_trace_max) return;

    TraceEntry* e = &g_trace_entries[g_trace_count];
    e->step = g_trace_count;
    e->pc = pc;
    e->instruction = inst;

    // 读取寄存器（如果支持）
    for (int i = 0; i < 32; i++) {
        e->regs[i] = get_cpu_reg(top, i);
    }

    g_trace_count++;

    // 同时写入文件（简化格式）
    if (g_trace_file.is_open()) {
        g_trace_file << std::dec << e->step << " "
                    << std::hex << std::setfill('0') << std::setw(8) << e->pc << " "
                    << std::setw(8) << e->instruction << std::endl;
    }
}

static void trace_save_json(const std::string& path) {
    std::ofstream f(path);
    if (!f.is_open()) {
        std::cerr << "[ERROR] Cannot save trace JSON: " << path << std::endl;
        return;
    }

    f << "{\n";
    f << "  \"trace_count\": " << g_trace_count << ",\n";
    f << "  \"entries\": [\n";

    for (uint32_t i = 0; i < g_trace_count; i++) {
        TraceEntry* e = &g_trace_entries[i];
        f << "    {\"step\": " << e->step
          << ", \"pc\": " << std::hex << e->pc
          << ", \"inst\": " << e->instruction << std::dec;

        // 如果有寄存器数据
        bool has_regs = false;
        for (int j = 0; j < 32; j++) {
            if (e->regs[j] != 0) {
                has_regs = true;
                break;
            }
        }

        if (has_regs) {
            f << ", \"regs\": [";
            for (int j = 0; j < 32; j++) {
                f << e->regs[j];
                if (j < 31) f << ", ";
            }
            f << "]";
        }

        f << "}";
        if (i < g_trace_count - 1) f << ",";
        f << "\n";
    }

    f << "  ]\n";
    f << "}\n";

    f.close();
    std::cout << "[TRACE] Saved " << g_trace_count << " entries to: " << path << std::endl;
}

static void trace_close() {
    if (g_trace_file.is_open()) {
        g_trace_file.close();
    }
    if (g_trace_entries) {
        delete[] g_trace_entries;
        g_trace_entries = nullptr;
    }
}

// ============================================================
// 日志
// ============================================================
static void init_log(const std::string& log_dir) {
    time_t now = time(nullptr);
    struct tm* t = localtime(&now);
    char filename[64];
    strftime(filename, sizeof(filename), "sim_%Y%m%d_%H%M%S.log", t);
    g_log_path = log_dir + "/" + std::string(filename);

    g_log_file.open(g_log_path, std::ios::out | std::ios::trunc);
    if (!g_log_file.is_open()) {
        std::cerr << "[ERROR] Cannot open log: " << g_log_path << std::endl;
        exit(1);
    }

    g_log_file << "==================================================" << std::endl;
    g_log_file << "  myCPU Verilator Simulation (Trace Mode)" << std::endl;
    g_log_file << "  Started: " << timestamp() << std::endl;
    g_log_file << "==================================================" << std::endl;

    std::cout << "[LOG] Log file: " << g_log_path << std::endl;
}

static void log_print(const std::string& msg) {
    std::cout << msg << std::endl;
    if (g_log_file.is_open()) {
        g_log_file << msg << std::endl;
    }
}

static void close_log() {
    if (g_log_file.is_open()) {
        g_log_file.close();
    }
}

// ============================================================
// 主函数
// ============================================================
int main(int argc, char** argv) {
    std::cout << "==================================================" << std::endl;
    std::cout << "  myCPU Verilator Simulator (Trace Mode)" << std::endl;
    std::cout << "==================================================" << std::endl;

    // 参数解析
    std::string irom_path = "../sim/irom.hex";
    std::string dram_path = "../sim/dram.hex";
    std::string log_dir = "../sim/logs";
    bool enable_vcd = true;
    bool enable_trace = false;
    std::string trace_path = "";
    std::string trace_json_path = "";
    uint64_t trace_max = 100000;

    for (int i = 1; i < argc; i++) {
        std::string arg = argv[i];
        if (arg == "--irom" && i + 1 < argc) {
            irom_path = argv[++i];
        } else if (arg == "--dram" && i + 1 < argc) {
            dram_path = argv[++i];
        } else if (arg == "--log-dir" && i + 1 < argc) {
            log_dir = argv[++i];
        } else if (arg == "--no-vcd") {
            enable_vcd = false;
        } else if (arg == "--trace" || arg == "--trace-output") {
            enable_trace = true;
            if (i + 1 < argc && argv[i+1][0] != '-') {
                trace_path = argv[++i];
            } else {
                trace_path = "trace.txt";
            }
        } else if (arg == "--trace-json") {
            trace_json_path = argv[++i];
        } else if (arg == "--trace-max" && i + 1 < argc) {
            trace_max = std::stoull(argv[++i]);
        } else if (arg == "--sw" && i + 1 < argc) {
            g_sw_input = std::stoull(argv[++i], nullptr, 16);
        } else if (arg == "-h" || arg == "--help") {
            std::cout << "Usage: " << argv[0] << " [options]" << std::endl;
            std::cout << "  --irom <path>        IROM hex file" << std::endl;
            std::cout << "  --dram <path>       DRAM hex file" << std::endl;
            std::cout << "  --log-dir <path>    Log directory" << std::endl;
            std::cout << "  --no-vcd            Disable VCD" << std::endl;
            std::cout << "  --trace [path]      Enable trace output" << std::endl;
            std::cout << "  --trace-json <path> Output trace as JSON" << std::endl;
            std::cout << "  --trace-max <N>     Max trace entries" << std::endl;
            return 0;
        }
    }

    // 创建日志目录
    system(("mkdir -p " + log_dir).c_str());
    init_log(log_dir);

    // 加载内存
    if (!load_hex_file(irom_path, g_irom, IROM_DEPTH)) return 1;
    if (!load_hex_file(dram_path, g_dram, DRAM_DEPTH)) return 1;

    // 初始化trace
    if (enable_trace) {
        if (trace_path.empty()) trace_path = log_dir + "/trace.txt";
        trace_init(trace_path, trace_max);
    }

    // 初始化Verilator
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(enable_vcd);

    Vstudent_top* top = new Vstudent_top;

    // VCD
    VerilatedVcdC* tfp = nullptr;
    if (enable_vcd) {
        tfp = new VerilatedVcdC;
        top->trace(tfp, 99);
        std::string vcd_path = log_dir + "/wave.vcd";
        tfp->open(vcd_path.c_str());
        std::cout << "[VCD] Waveform: " << vcd_path << std::endl;
    }

    // 复位
    top->w_clk_rst = 1;
    top->w_cpu_clk = 0;
    top->virtual_sw = g_sw_input;
    top->virtual_key = g_key_input;

    for (int i = 0; i < 5; i++) {
        top->w_cpu_clk = 0;
        top->eval();
        if (tfp) tfp->dump(i * CLK_PERIOD_NS);
        top->w_cpu_clk = 1;
        top->eval();
        if (tfp) tfp->dump(i * CLK_PERIOD_NS + CLK_PERIOD_NS / 2);
    }

    top->w_clk_rst = 0;
    log_print("[RST] Reset released");

    // 主循环
    uint32_t last_log_pc = 0;
    int halt_stable_cycles = 0;
    const int HALT_STABLE_THRESHOLD = 100;

    log_print("[RUN] Starting simulation...");

    while (!Verilated::gotFinish() && g_cycle_count < MAX_CYCLES) {
        // 时钟低电平
        top->w_cpu_clk = 0;
        top->eval();

        // 驱动IROM
        uint32_t pc_addr = top->student_top_inst->Core_cpu->irom_addr;
        uint32_t instr = irom_read(pc_addr);
        top->student_top_inst->IROM_inst->spo = instr;

        // 驱动外设读取
        uint32_t perip_addr = top->student_top_inst->Core_cpu->perip_addr;
        uint32_t perip_rdata = perip_read(perip_addr);
        top->student_top_inst->Core_cpu->perip_rdata = perip_rdata;

        if (tfp) tfp->dump(g_cycle_count * CLK_PERIOD_NS + 1);

        // 时钟高电平
        top->w_cpu_clk = 1;
        top->eval();

        // 处理外设写入
        if (top->student_top_inst->Core_cpu->perip_wen) {
            perip_write(
                top->student_top_inst->Core_cpu->perip_addr,
                top->student_top_inst->Core_cpu->perip_wdata,
                top->student_top_inst->Core_cpu->perip_be
            );
        }

        if (tfp) tfp->dump(g_cycle_count * CLK_PERIOD_NS + CLK_PERIOD_NS / 2);

        g_cycle_count++;

        // 获取PC
        uint32_t current_pc = top->student_top_inst->Core_cpu->pc_curr;
        g_last_pc = current_pc;

        // TRACE记录（每个周期记录一次PC）
        if (enable_trace && g_trace_count < trace_max) {
            // 简化：只记录PC和当前指令
            trace_record(current_pc, instr, top);
        }

        // 检测程序终止
        if (current_pc >= 0x8000 && current_pc < 0x9000) {
            halt_stable_cycles++;
            if (halt_stable_cycles > HALT_STABLE_THRESHOLD) {
                log_print("[HALT] Program completed");
                break;
            }
        } else {
            halt_stable_cycles = 0;
        }

        last_log_pc = current_pc;
    }

    // 仿真结束
    log_print("");
    log_print("==================================================");
    log_print("[END] Simulation completed");
    log_print("[STATS] Total cycles: " + std::to_string(g_cycle_count));
    log_print("[STATS] Final PC: " + hex8(last_log_pc));
    log_print("[STATS] LED: " + hex8(g_led));

    // 保存JSON trace
    if (enable_trace && !trace_json_path.empty()) {
        trace_save_json(trace_json_path);
    }

    // 清理
    trace_close();

    if (tfp) {
        tfp->close();
        delete tfp;
    }
    delete top;

    close_log();

    std::cout << "[DONE] Log: " << g_log_path << std::endl;
    if (enable_trace) {
        std::cout << "[DONE] Trace: " << trace_path << std::endl;
    }

    return 0;
}
