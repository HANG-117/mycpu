// ============================================================
// sim_main.cpp  —  Verilator C++ harness for myCPU
// ============================================================
// 用法（由 Makefile 自动调用）:
//   ./obj_dir/VmyCPU  --test 0  [--irom-mode 0]  [--timeout 5000000]
//                                         ↑ 0/1/2 对应 coe/src0~src2
//
// 功能：
//   1. 从 .mem 文件加载 IROM / DRAM
//   2. 驱动复位序列（20 个时钟周期高电平）
//   3. 模拟异步 IROM 和同步 DRAM
//   4. 模拟 LED / SEG MMIO 寄存器（实时打印）
//   5. 监视 dbg_wb_* 端口，维护影子寄存器
//   6. 仿真结束后打印寄存器快照
// ============================================================

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cstdint>
#include <cassert>
#include <string>
#include <vector>
#include <fstream>
#include <sstream>
#include <iomanip>

#include "VmyCPU.h"
#include "verilated.h"

// ────────────────────────────────────────────────────────────
// 常量
// ────────────────────────────────────────────────────────────
static const uint32_t DRAM_BASE  = 0x80100000u;
static const uint32_t DRAM_END   = 0x80140000u;   // 256KB
static const uint32_t LED_ADDR   = 0x80200040u;
static const uint32_t SEG_ADDR   = 0x80200020u;
static const uint32_t CNT_ADDR   = 0x80200050u;
static const uint32_t SW0_ADDR   = 0x80200000u;
static const uint32_t SW1_ADDR   = 0x80200004u;
static const uint32_t KEY_ADDR   = 0x80200010u;

static const int IROM_WORDS = 4096;    // 16KB
static const int DRAM_WORDS = 65536;   // 256KB

// ────────────────────────────────────────────────────────────
// 工具：从 .mem 文件加载（$readmemh 格式，纯 hex，每行一个字）
// ────────────────────────────────────────────────────────────
static bool load_mem(const std::string &path, uint32_t *buf, int nwords, uint32_t fill)
{
    for (int i = 0; i < nwords; i++) buf[i] = fill;

    std::ifstream f(path);
    if (!f.is_open()) {
        fprintf(stderr, "[SIM] ERROR: cannot open '%s'\n", path.c_str());
        return false;
    }
    int idx = 0;
    std::string line;
    while (std::getline(f, line) && idx < nwords) {
        // 跳过空行和注释
        size_t p = line.find("//");
        if (p != std::string::npos) line = line.substr(0, p);
        // 处理 @地址 跳转（$readmemh 的 @addr 语法）
        if (!line.empty() && line[0] == '@') {
            uint32_t addr = (uint32_t)strtoul(line.c_str() + 1, nullptr, 16);
            idx = (int)addr;
            continue;
        }
        // 逐字段解析（一行可能有多个值）
        std::istringstream ss(line);
        std::string tok;
        while (ss >> tok && idx < nwords) {
            if (tok.empty()) continue;
            buf[idx++] = (uint32_t)strtoul(tok.c_str(), nullptr, 16);
        }
    }
    return true;
}

// ────────────────────────────────────────────────────────────
// 工具：打印寄存器快照
// ────────────────────────────────────────────────────────────
static const char *REG_NAMES[32] = {
    "zero","ra","sp","gp","tp","t0","t1","t2",
    "s0","s1","a0","a1","a2","a3","a4","a5",
    "a6","a7","s2","s3","s4","s5","s6","s7",
    "s8","s9","s10","s11","t3","t4","t5","t6"
};

static void print_regfile(const uint32_t rf[32])
{
    printf("\n==================================================\n");
    printf("[SIM] ===  Register File Snapshot  ===\n");
    printf("--------------------------------------------------\n");
    for (int i = 0; i < 32; i++) {
        printf("  x%-2d (%4s) = 0x%08X  (%d)\n",
               i, REG_NAMES[i], rf[i], (int32_t)rf[i]);
    }
    printf("==================================================\n");
}

// ────────────────────────────────────────────────────────────
// main
// ────────────────────────────────────────────────────────────
int main(int argc, char **argv)
{
    // ── 参数解析 ──────────────────────────────────────────
    int         test_case  = 0;
    int         irom_mode  = 0;     // 0=async, 1=sync BRAM (+1 cycle)
    uint64_t    timeout_ns = 50000000000ULL;  // 50s @ 1ns 步进

    // mem 文件搜索根目录（默认为本脚本同级的 ../coe/）
    std::string mem_root   = "";

    for (int i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "--test") && i + 1 < argc)
            test_case = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--irom-mode") && i + 1 < argc)
            irom_mode = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--timeout") && i + 1 < argc)
            timeout_ns = (uint64_t)atoll(argv[++i]);
        else if (!strcmp(argv[i], "--mem-root") && i + 1 < argc)
            mem_root = std::string(argv[++i]);
        else if (!strcmp(argv[i], "--help")) {
            printf("Usage: VmyCPU [--test 0|1|2] [--irom-mode 0|1]\n"
                   "                  [--timeout NS] [--mem-root DIR]\n");
            return 0;
        }
    }

    // ── mem 文件路径 ─────────────────────────────────────
    // 如果未指定 --mem-root，默认使用可执行文件所在目录旁的 coe/
    // （Makefile 会把 obj_dir/ 放在 tb/ 里，所以 ../coe/ 就是工程 coe/）
    if (mem_root.empty()) {
        // 尝试可执行文件所在目录
        std::string exe = argv[0];
        size_t sl = exe.rfind('/');
        if (sl != std::string::npos)
            mem_root = exe.substr(0, sl + 1) + "../coe/";
        else
            mem_root = "../coe/";
    }
    // 末尾确保有 /
    if (!mem_root.empty() && mem_root.back() != '/')
        mem_root += '/';

    std::string src_dir  = mem_root + "src" + std::to_string(test_case) + "/";
    std::string irom_file = src_dir + "irom.mem";
    std::string dram_file = src_dir + "dram.mem";

    // ── 加载存储器 ────────────────────────────────────────
    static uint32_t irom_mem[IROM_WORDS];
    static uint32_t dram_mem[DRAM_WORDS];

    if (!load_mem(irom_file, irom_mem, IROM_WORDS, 0x00000013u)) {  // 默认 NOP
        fprintf(stderr, "[SIM] IROM load failed. Aborting.\n");
        return 1;
    }
    if (!load_mem(dram_file, dram_mem, DRAM_WORDS, 0x0u)) {
        fprintf(stderr, "[SIM] DRAM load failed (continuing with zeros).\n");
    }

    printf("==================================================\n");
    printf("[SIM] ===  myCPU Verilator Simulation  ===\n");
    printf("[SIM] Test Case : src%d\n", test_case);
    printf("[SIM] IROM Mode : %s\n", irom_mode ? "Sync BRAM (+1 cycle)" : "Async LUT-ROM");
    printf("[SIM] Timeout   : %llu us\n", (unsigned long long)(timeout_ns / 1000));
    printf("[SIM] IROM file : %s\n", irom_file.c_str());
    printf("[SIM] DRAM file : %s\n", dram_file.c_str());
    printf("==================================================\n");

    // ── Verilator DUT 初始化 ──────────────────────────────
    Verilated::commandArgs(argc, argv);
    VmyCPU *dut = new VmyCPU();

    // ── 仿真状态 ─────────────────────────────────────────
    uint32_t shadow_rf[32] = {};
    uint32_t led_reg = 0, seg_reg = 0;
    uint64_t sim_time  = 0;   // ns
    bool     rst_done  = false;
    bool     exit_ok   = false;  // true = 正常结束，false = 超时

    // 同步 IROM BRAM 模式需要 1 cycle 延迟
    uint32_t irom_data_q = 0;

    // DRAM 同步读（Read-First，1 cycle 延迟）
    uint32_t dram_rdata_q = 0;

    // 复位同步器模拟（与 student_top.sv 一致：2 级触发器）
    int rst_sync_d1 = 1, rst_sync_d0 = 1;

    // 初始化 DUT 信号
    dut->cpu_clk       = 0;
    dut->cpu_rst       = 1;
    dut->irom_data     = 0;
    dut->perip_rdata   = 0;
    dut->eval();

    // 用于检测复位释放
    bool reset_released = false;
    int  rst_cycle_cnt  = 0;

    // ── 主仿真循环（半周期 = 5 ns） ───────────────────────
    while (sim_time < timeout_ns * 2) {  // *2 因为半周期计数

        // --- 时钟翻转 ---
        dut->cpu_clk ^= 1;
        sim_time++;

        bool posedge = (dut->cpu_clk == 1);

        // --- 复位逻辑（高电平 20 个完整时钟周期）---
        if (posedge) {
            rst_cycle_cnt++;
            if (rst_cycle_cnt <= 20) {
                dut->cpu_rst = 1;
            } else {
                dut->cpu_rst = 0;
                if (!reset_released) {
                    reset_released = true;
                    printf("[SIM] Reset complete at t=%llu ns. CPU running...\n",
                           (unsigned long long)(sim_time / 2));
                    printf("--------------------------------------------------\n");
                }
            }

            // --- DRAM 同步读/写（在上升沿） ---
            uint32_t paddr = (uint32_t)dut->perip_addr;
            bool dram_sel = (paddr >= DRAM_BASE && paddr < DRAM_END);
            uint32_t dram_waddr = (paddr - DRAM_BASE) >> 2;

            if (dut->perip_wen && dram_sel) {
                uint8_t be = dut->perip_be;
                uint32_t wdata = (uint32_t)dut->perip_wdata;
                if (be & 0x1) dram_mem[dram_waddr] = (dram_mem[dram_waddr] & ~0x000000FFu) | (wdata & 0x000000FFu);
                if (be & 0x2) dram_mem[dram_waddr] = (dram_mem[dram_waddr] & ~0x0000FF00u) | (wdata & 0x0000FF00u);
                if (be & 0x4) dram_mem[dram_waddr] = (dram_mem[dram_waddr] & ~0x00FF0000u) | (wdata & 0x00FF0000u);
                if (be & 0x8) dram_mem[dram_waddr] = (dram_mem[dram_waddr] & ~0xFF000000u) | (wdata & 0xFF000000u);
            }
            // Read-First：先锁存旧值
            dram_rdata_q = dram_sel ? dram_mem[dram_waddr] : 0;

            // --- LED / SEG MMIO 写入 ---
            if (dut->perip_wen && !dram_sel) {
                if (paddr == LED_ADDR) {
                    led_reg = (uint32_t)dut->perip_wdata;
                    printf("[SIM] t=%llu ns | LED <= 0x%08X  (dec: %u)\n",
                           (unsigned long long)(sim_time / 2), led_reg, led_reg);
                } else if (paddr == SEG_ADDR) {
                    seg_reg = (uint32_t)dut->perip_wdata;
                    printf("[SIM] t=%llu ns | SEG <= 0x%08X  (dec: %u)\n",
                           (unsigned long long)(sim_time / 2), seg_reg, seg_reg);
                }
            }

            // --- 影子寄存器更新 ---
            uint8_t wb_wen  = dut->dbg_wb_wen;
            uint8_t wb_addr = dut->dbg_wb_addr;
            uint32_t wb_data = (uint32_t)dut->dbg_wb_wdata;
            if (wb_wen && wb_addr != 0) {
                shadow_rf[wb_addr] = wb_data;
            }

            // --- 同步 IROM 锁存（BRAM 模式，1 cycle 延迟） ---
            if (irom_mode == 1) {
                uint32_t iaddr = (uint32_t)dut->irom_addr;
                uint32_t iword = (iaddr >> 2) & (IROM_WORDS - 1);
                irom_data_q = irom_mem[iword];
            }

            // --- WB 阶段 PC == 0x80000010 时提前结束仿真 ---
            if (dut->dbg_wb_pc == 0x80000010u && dut->dbg_wb_valid) {
                printf("\n[SIM] WB PC reached 0x80000010 — ending simulation.\n");
                exit_ok = true;
                break;
            }
        }

        // --- 异步 IROM（组合逻辑，每次翻转后立即更新） ---
        if (irom_mode == 0) {
            uint32_t iaddr = (uint32_t)dut->irom_addr;
            uint32_t iword = (iaddr >> 2) & (IROM_WORDS - 1);
            dut->irom_data = irom_mem[iword];
        } else {
            // BRAM 模式：上升沿锁存后的值
            dut->irom_data = irom_data_q;
        }

        // --- perip_rdata 多路选择（组合） ---
        {
            uint32_t paddr = (uint32_t)dut->perip_addr;
            bool dram_sel = (paddr >= DRAM_BASE && paddr < DRAM_END);
            if (dram_sel) {
                dut->perip_rdata = dram_rdata_q;
            } else {
                switch (paddr) {
                    case SW0_ADDR: dut->perip_rdata = 0; break;
                    case SW1_ADDR: dut->perip_rdata = 0; break;
                    case KEY_ADDR: dut->perip_rdata = 0; break;
                    case SEG_ADDR: dut->perip_rdata = seg_reg; break;
                    case CNT_ADDR: dut->perip_rdata = 0; break;
                    default:       dut->perip_rdata = 0; break;
                }
            }
        }

        // --- eval ---
        dut->eval();

        // --- $finish 检测（Verilated::gotFinish()） ---
        if (Verilated::gotFinish()) {
            printf("\n[SIM] $finish called at t=%llu ns\n",
                   (unsigned long long)(sim_time / 2));
            break;
        }
    }

    // ── 超时或结束后打印 ──────────────────────────────────
    bool timed_out = !exit_ok && !Verilated::gotFinish();
    printf("\n==================================================\n");
    if (timed_out)
        printf("[SIM] SIMULATION TIMEOUT at %llu ns\n",
               (unsigned long long)(sim_time / 2));
    else
        printf("[SIM] Simulation finished at %llu ns\n",
               (unsigned long long)(sim_time / 2));

    printf("[SIM] Final PC  = 0x%08X\n", (uint32_t)dut->dbg_pc);
    printf("[SIM] Final LED = 0x%08X  (%u)\n", led_reg, led_reg);
    printf("[SIM] Final SEG = 0x%08X  (%u)\n", seg_reg, seg_reg);
    printf("==================================================\n");

    print_regfile(shadow_rf);

    dut->final();
    delete dut;

    return (exit_ok || Verilated::gotFinish()) ? 0 : 1;
}
