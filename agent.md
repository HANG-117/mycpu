你现在接手的是一个 RISC-V RV32IM_Zicsr 六级流水线 CPU 项目 myCPU，用 Verilator + Spike 做差分测试，用MMIO trace检查发送到外设的指令。同时需要最终上 FPGA 板验证官方 irom-v2 程序的 LED / SEG / CNT 外设结果。

============================================================
一、项目背景
============================================================

CPU 已支持：
- RV32I
- M 扩展 MUL/DIV
- CSR / trap / mret
- CLINT timer/software interrupt
- branch predictor
- ICache
- 外设桥接：DRAM / LED / SEG / SW / KEY / CNT

目前官方 v2 程序已经在 Verilator 中跑过两种模式：

1. run_v2_core_diff
   - 开 Spike 差分
   - 开 +v2_flat_mmio
   - 目的：验证 CPU 指令级行为与 Spike 一致
   - 因为 Spike 没有板级 LED/CNT/SEG 外设模型，所以在这个模式下把 0x8020_0000~0x8020_0fff 映射为 shadow RAM

2. run_v2_board_trace
   - 不开 Spike 差分，即 +no_difftest
   - 不开 +v2_flat_mmio
   - 目的：验证真实板级 MMIO 行为
   - 此时 0x8020_xxxx 必须是真实 LED / SEG / CNT / SW / KEY 外设

当前最新一次 run_v2_board_trace 已经正常完成，不是被 max_cycles 截断：
- Max cycles = 1050000000
- 实际停止 cycle = 1007622360
- 最终进入：
  PC   = 0x80000014
  INST = 0x0000006f
- 这是官方 v2 程序最终自旋点
- commit_count = 380344427
- v2_flat_mmio = disabled

这说明 Verilator 真实 MMIO 仿真中，程序能完整跑完。

============================================================
二、重要地址映射
============================================================

perip_bridge.sv 中应保持以下地址语义：

DRAM:
- 0x8010_0000 ~ 0x8013_FFFF 或建议统一成半开区间：
  [0x8010_0000, 0x8014_0000)

MMIO:
- 0x8020_0000 : SW0
- 0x8020_0004 : SW1
- 0x8020_0010 : KEY
- 0x8020_0020 : SEG
- 0x8020_0040 : LED
- 0x8020_0050 : CNT

v2 shadow RAM:
- 0x8020_0000 ~ 0x8020_0fff
- 只能在 Verilator 且 +v2_flat_mmio 时启用
- 绝对不能由 +v2_mode 自动启用
- 综合/上板不能启用 shadow RAM

正确逻辑应是：

    v2_flat_mmio_en = $test$plusargs("v2_flat_mmio");

而不是：

    v2_flat_mmio_en = $test$plusargs("v2_mode");

============================================================
三、当前 Makefile 目标要求
============================================================

Makefile 中必须区分两个官方 v2 目标：

1. make run_v2_core_diff
   目的：核心指令级差分
   参数必须包含：
   - +v2_mode
   - +v2_flat_mmio
   - +quiet_commit
   - +no_wave
   不应包含：
   - +no_difftest

2. make run_v2_board_trace
   目的：真实板级 MMIO trace
   参数必须包含：
   - +v2_mode
   - +no_difftest
   - +quiet_commit
   - +no_wave
   不应包含：
   - +v2_flat_mmio

3. make clean_v2
   应清除：
   - v2 生成的 hex/bin/elf
   - reports 目录

4. run_v2 可以作为兼容别名，等价于 run_v2_core_diff。

5. 注意：board_trace 模式下进度打印应显示 RTL_ONLY，而不是显示 SPIKE_PC=0x00000000 / SPIKE_INST=<unknown>。如果 sim_main.cpp 仍显示 Spike=0，那只是打印逻辑错误，不是硬件错误，应修改 print_commit_line / print_history 在 no_difftest 时不打印 Spike 字段。

============================================================
四、sim_main.cpp 要求
============================================================

sim_main.cpp 应支持这些参数：

- +no_difftest
- +ecall_exit
- +v2_mode
- +v2_flat_mmio
- +no_wave
- +max_cycles=N
- +progress_interval=N
- +history_size=N
- +hex_file=...
- +dram_file=...

行为要求：

1. no_difftest=false 时：
   - 创建 Spike
   - 与 Spike 做 PC / INST / register writeback 差分

2. no_difftest=true 时：
   - 不创建 Spike
   - 进度打印中明确显示 RTL_ONLY
   - 不显示 SPIKE_PC=0 和 SPIKE_INST=<unknown>，避免误判

3. v2_mode 下，应检测官方 v2 最终自旋点：
   - PC   = 0x80000014
   - INST = 0x0000006f

建议连续看到 16 次后认为正常结束，打印：

    [V2 REACHED FINAL IDLE LOOP]
    PC=0x80000014 INST=0x0000006f
    stable_count=16
    cycle=...
    commit_count=...
    v2_flat_mmio=...

然后让主循环退出，而不是一直跑到 max_cycles。

4. 主循环条件应类似：

    while (!Verilated::gotFinish() && !v2_finish_requested && ticks < max_cycles)

5. 如果是 board_trace 模式，看到 final idle loop 也是正常结束，不应视为失败。

============================================================
五、perip_bridge.sv 要求
============================================================

perip_bridge.sv 必须满足：

1. shadow RAM 只在以下条件同时满足时启用：
   - `ifdef VERILATOR
   - +v2_flat_mmio

2. board_trace 模式必须打印：

    [V2-MMIO] Flat shadow disabled, using real board MMIO

而不是：

    [V2-MMIO] Flat shadow enabled ...

3. core_diff 模式可以打印：

    [V2-MMIO] Flat shadow enabled for 0x80200000..0x80200fff

4. 普通 MMIO 写逻辑应有：

    else if (perip_wen && !v2_flat_mmio_hit)

以避免 shadow 模式下触发真实 LED/CNT 副作用。

5. 读 mux 优先级建议为：
   - v2_flat_mmio_hit -> v2_flat_mmio_rdata
   - clint_hit -> clint_rdata
   - dram_hit -> dram_rdata
   - CNT_ADDR -> cnt_rdata
   - 其他普通 MMIO -> mmio_rdata

6. 建议 mmio_rdata 支持 LED 读回：

    LED_ADDR: mmio_rdata = LED;

7. trace 必须区分 shadow 和 real：

shadow 模式：
    [BRIDGE-WR-SHADOW]

真实 MMIO 模式：
    [BRIDGE-WR-LED-REAL]
    [BRIDGE-WR-SEG-REAL]
    [BRIDGE-WR-CNT-REAL]
    [BRIDGE-RD-CNT-REAL]

不要在 shadow 模式下打印 [BRIDGE-WR-LED-REAL]，否则会误判真实 LED 被写。

============================================================
六、mem_stage.sv trace 要求
============================================================

mem_stage.sv 中应保留 Verilator-only trace，用于打印 MMIO load/store。

注意 byte enable 变量名是 perip_wea_o，不是 perip_be。

建议 trace：

    `ifdef VERILATOR
    always_ff @(posedge clk) begin
        if (!rst) begin
            if (perip_wen_o && perip_addr_o[31:12] == 20'h80200) begin
                $display("[MMIO-WR] time=%0t pc=0x%08h inst=0x%08h raw_addr=0x%08h addr=0x%08h wdata=0x%08h be=%b",
                         $time,
                         data_i.pc,
                         data_i.instr,
                         data_i.alu_result,
                         perip_addr_o,
                         perip_wdata_o,
                         perip_wea_o);
            end

            if (load_active &&
                load_wait_cnt == 2'd1 &&
                perip_addr_o[31:12] == 20'h80200) begin
                $display("[MMIO-RD] time=%0t pc=0x%08h inst=0x%08h raw_addr=0x%08h addr=0x%08h rdata=0x%08h",
                         $time,
                         data_i.pc,
                         data_i.instr,
                         data_i.alu_result,
                         perip_addr_o,
                         perip_rdata_i);
            end
        end
    end
    `endif

如果 $time 一直为 0，不代表全部事件发生在 0 时刻，这是因为 C++ testbench 未推进 Verilator time。可忽略，或在 sim_main.cpp 中增加 Verilated::timeInc。

============================================================
七、强制文档同步要求
============================================================

后续 AI 开始工作前必须同时阅读根目录 agent.md。agent.md 记录当前乱序单发射
任务方向、交接状态、验证基线和已知问题；本文件继续作为板级/仿真硬约束。

仓库中的以下三个文件是长期维护文档：

- docs/TASK_CHANGELOG.md：每次任务的修改内容、验证证据和遗留问题
- docs/SOC_ARCHITECTURE.md：当前实际 SoC/CPU/存储/外设架构
- docs/VERIFICATION_ARCHITECTURE.md：当前验证接口、模式、判定和报告架构

高性能 CPU 主线还必须按需维护：

- docs/HIGH_PERFORMANCE_CPU_PROCESS.md：持续设计流程和质量门禁
- docs/CPU_DESIGN_DECISIONS.md：架构决策、设计理由和关键问题
- docs/PERFORMANCE_OPTIMIZATION_LOG.md：每项性能优化的可重复 A/B 证据
- docs/ooo_single_issue_plan.md：当前乱序单发射分阶段路线
- docs/ooo_dual_issue_plan.md：已停止扩展的双发射历史路线

以后每次修改 RTL、仿真器、测试、Makefile、回归脚本、地址映射或报告策略时，必须：

1. 在 TASK_CHANGELOG.md 追加一条带日期的任务记录；
2. 同步检查并更新 SOC_ARCHITECTURE.md；
3. 同步检查并更新 VERIFICATION_ARCHITECTURE.md；
4. 如果某份架构没有变化，也要在该文件末尾的“文档维护记录”中注明“无架构变化”；
5. 记录实际执行的测试、结果和仍未解决的问题；
6. 文档未同步时，不得把任务标记为完成。

任何性能优化必须先保存基线、只验证一个主要假设、通过 Spike/定向回归，
再用相同测试镜像比较 cycles/commits/IPC/事件，并记录尚未验证的 FPGA
Fmax、面积和功耗风险。禁止只凭仿真 IPC 宣称最终性能提升。

文档必须描述当前已经实现的 RTL；16项ROB已经接入，但不能把路线图中的
重命名、PRF、IQ、LSQ或乱序单发射目标写成已经完成。
