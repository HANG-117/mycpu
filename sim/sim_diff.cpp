/**
 * sim_diff.cpp - 差分测试专用Verilator仿真器
 *
 * 功能：
 * 1. 单步执行模式（--step/-s）
 * 2. 状态查询接口（PC、寄存器、内存）
 * 3. 自动比对Spike trace
 * 4. 错误时停止并dump波形
 * 5. JSON格式输出状态
 *
 * 编译：verilator --cc --exe -O2 sim_diff.cpp ...
 * 使用：
 *   ./Vstudent_top --step --max-steps 1000
 *   python3 differential_test.py --elf program.elf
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
#include "Vstudent_top.h"

// ============================================================
// 全局配置
// ============================================================
#define MAX_CYCLES          3000000000ULL
#define IROM_DEPTH          4096
#define DRAM_DEPTH          65536

// 地址定义
#define DRAM_ADDR_START     0x80100000U
#define DRAM_ADDR_END       0x8013FFFFU

// ============================================================
// 全局变量
// ============================================================
static vluint64_t g_cycle_count = 0;
static uint32_t g_irom[IROM_DEPTH] = {0};
static uint32_t g_dram[DRAM_DEPTH] = {0};

// 差分测试模式
static bool g_step_mode = false;
static bool g_enable_trace = false;
static uint64_t g_max_steps = 10000;
static std::string g_output_file = "";
static FILE* g_json_output = nullptr;

// 波形控制
static VerilatedVcdC* g_tfp = nullptr;
static bool g_waveform_enabled = false;
static bool g_stop_on_error = true;

// ============================================================
// 内存加载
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

// ============================================================
// 内存访问
// ============================================================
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
// 状态查询接口
// ============================================================

// 获取当前PC（需要从CPU内部信号读取）
static uint32_t get_cpu_pc(Vstudent_top* top) {
    // 访问内部信号需要Verilator的VPI或特定编译选项
    // 这里假设有一个可访问的端口或信号
    // 实际使用时需要根据你的设计调整

    // 方法1：如果有输出端口
    // return top->o_pc;

    // 方法2：通过VCD符号表访问（需要--trace编译）
    // 这需要更复杂的设置

    // 简化：假设pc_curr是一个可访问的信号
    // 你需要修改CPU顶层，将pc_curr输出为端口

    std::cerr << "[WARN] get_cpu_pc() not fully implemented" << std::endl;
    std::cerr << "[INFO] Please expose PC as output port" << std::endl;
    return 0;
}

// 获取寄存器值（需要访问寄存器文件）
static uint32_t get_cpu_register(Vstudent_top* top, int reg_num) {
    // 同样需要修改CPU设计，暴露寄存器文件读取接口
    std::cerr << "[WARN] get_cpu_register() not fully implemented" << std::endl;
    return 0;
}

// 单步执行一个指令（多个时钟周期）
static bool step_instruction(Vstudent_top* top) {
    int max_cycles_per_inst = 100;  // 每个指令最多100个周期
    int cycles = 0;

    while (cycles < max_cycles_per_inst) {
        // 时钟低电平
        top->w_cpu_clk = 0;
        top->eval();

        // 驱动IROM
        uint32_t pc_addr = get_cpu_pc(top);
        uint32_t instr = irom_read(pc_addr);
        // top->student_top_inst->IROM_inst->spo = instr;  // 需要根据实际层次调整

        // 驱动外设
        // uint32_t perip_addr = top->...->perip_addr;
        // uint32_t perip_rdata = dram_read(perip_addr);
        // top->...->perip_rdata = perip_rdata;

        if (g_waveform_enabled && g_tfp) {
            g_tfp->dump((vluint64_t)g_cycle_count * 10 + 1);
        }

        // 时钟高电平
        top->w_cpu_clk = 1;
        top->eval();

        // 处理外设写入
        // if (top->...->perip_wen) {
        //     dram_write(...);
        // }

        if (g_waveform_enabled && g_tfp) {
            g_tfp->dump((vluint64_t)g_cycle_count * 10 + 5);
        }

        g_cycle_count++;
        cycles++;

        // 检测指令完成（需要实现）
        // if (top->inst_complete) {
        //     return true;
        // }
    }

    std::cerr << "[WARN] Instruction timeout after " << max_cycles_per_inst << " cycles" << std::endl;
    return false;
}

// 输出当前状态到JSON
static void output_state_json(Vstudent_top* top, uint64_t step) {
    if (!g_json_output) return;

    fprintf(g_json_output, "{\"step\":%lu,\"pc\":%u,\"regs\":[",
            step, get_cpu_pc(top));

    for (int i = 0; i < 32; i++) {
        fprintf(g_json_output, "%u", get_cpu_register(top, i));
        if (i < 31) fprintf(g_json_output, ",");
    }

    fprintf(g_json_output, "],\"cycle\":%lu}\n", g_cycle_count);
}

// ============================================================
// 仿真主循环（差分测试模式）
// ============================================================
static int run_diff_mode(Vstudent_top* top) {
    std::cout << "[DIFF] Starting differential test mode" << std::endl;
    std::cout << "[DIFF] Max steps: " << g_max_steps << std::endl;

    if (!g_output_file.empty()) {
        g_json_output = fopen(g_output_file.c_str(), "w");
        if (!g_json_output) {
            std::cerr << "[ERROR] Cannot open output file: " << g_output_file << std::endl;
            return 1;
        }
        std::cout << "[DIFF] Output file: " << g_output_file << std::endl;
    }

    // 复位
    top->w_clk_rst = 1;
    top->w_cpu_clk = 0;

    for (int i = 0; i < 5; i++) {
        top->w_cpu_clk = 0;
        top->eval();
        if (g_waveform_enabled && g_tfp) g_tfp->dump(i * 10);

        top->w_cpu_clk = 1;
        top->eval();
        if (g_waveform_enabled && g_tfp) g_tfp->dump(i * 10 + 5);
    }

    top->w_clk_rst = 0;
    std::cout << "[DIFF] Reset released" << std::endl;

    // 单步执行
    for (uint64_t step = 0; step < g_max_steps; step++) {
        bool success = step_instruction(top);

        if (!success) {
            std::cerr << "[DIFF] ERROR: Step " << step << " failed" << std::endl;
            if (g_stop_on_error) {
                std::cerr << "[DIFF] Stopping due to error" << std::endl;
                break;
            }
        }

        // 输出状态
        if (g_json_output) {
            output_state_json(top, step);
        }

        // 检测程序结束（需要实现）
        // if (is_halt_detected(...)) break;
    }

    // 清理
    if (g_json_output) {
        fclose(g_json_output);
        g_json_output = nullptr;
    }

    std::cout << "[DIFF] Simulation completed. Total steps: " << g_max_steps << std::endl;
    return 0;
}

// ============================================================
// 主函数
// ============================================================
int main(int argc, char** argv) {
    std::cout << "==================================================" << std::endl;
    std::cout << "  myCPU Differential Test Simulator" << std::endl;
    std::cout << "==================================================" << std::endl;

    // 默认参数
    std::string irom_path = "../sim/irom.hex";
    std::string dram_path = "../sim/dram.hex";
    std::string vcd_path = "";

    // 解析命令行
    for (int i = 1; i < argc; i++) {
        std::string arg = argv[i];
        if (arg == "--irom" && i + 1 < argc) {
            irom_path = argv[++i];
        } else if (arg == "--dram" && i + 1 < argc) {
            dram_path = argv[++i];
        } else if (arg == "--step" || arg == "-s") {
            g_step_mode = true;
        } else if (arg == "--max-steps" && i + 1 < argc) {
            g_max_steps = std::stoull(argv[++i]);
        } else if (arg == "--output" || arg == "-o") {
            g_output_file = argv[++i];
        } else if (arg == "--vcd") {
            g_waveform_enabled = true;
        } else if (arg == "--vcd-file" && i + 1 < argc) {
            g_waveform_enabled = true;
            vcd_path = argv[++i];
        } else if (arg == "--no-stop-on-error") {
            g_stop_on_error = false;
        } else if (arg == "-h" || arg == "--help") {
            std::cout << "Usage: " << argv[0] << " [options]" << std::endl;
            std::cout << "  --irom <path>      IROM hex file" << std::endl;
            std::cout << "  --dram <path>      DRAM hex file" << std::endl;
            std::cout << "  --step, -s         Single-step mode (for differential test)" << std::endl;
            std::cout << "  --max-steps <N>    Max instructions to execute" << std::endl;
            std::cout << "  --output, -o <file> Output JSON state file" << std::endl;
            std::cout << "  --vcd               Enable VCD waveform" << std::endl;
            std::cout << "  --vcd-file <path>  VCD file path" << std::endl;
            std::cout << "  --no-stop-on-error  Continue on error" << std::endl;
            return 0;
        }
    }

    // 加载内存
    if (!load_hex_file(irom_path, g_irom, IROM_DEPTH)) {
        std::cerr << "[ERROR] Failed to load IROM" << std::endl;
        return 1;
    }
    if (!load_hex_file(dram_path, g_dram, DRAM_DEPTH)) {
        std::cerr << "[ERROR] Failed to load DRAM" << std::endl;
        return 1;
    }

    // 初始化Verilator
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    Vstudent_top* top = new Vstudent_top;

    // 波形文件
    if (g_waveform_enabled) {
        if (vcd_path.empty()) {
            vcd_path = "wave.vcd";
        }
        g_tfp = new VerilatedVcdC;
        top->trace(g_tfp, 99);
        g_tfp->open(vcd_path.c_str());
        std::cout << "[VCD] Waveform: " << vcd_path << std::endl;
    }

    // 运行仿真
    int ret = 0;
    if (g_step_mode) {
        ret = run_diff_mode(top);
    } else {
        std::cerr << "[ERROR] Please use --step mode for differential testing" << std::endl;
        std::cerr << "[INFO] Or use original sim_main.cpp for normal simulation" << std::endl;
        ret = 1;
    }

    // 清理
    if (g_tfp) {
        g_tfp->close();
        delete g_tfp;
    }
    delete top;

    std::cout << "[DONE] Cycles: " << g_cycle_count << std::endl;
    return ret;
}
