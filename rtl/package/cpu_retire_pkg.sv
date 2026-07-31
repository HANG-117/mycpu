package cpu_retire_pkg;

    // 只描述已经到达架构退休点的结果，不携带执行单元完成信号。
    // lane0 永远比 lane1 老；发生异常或 mret 的 lane0 必须独占退休周期。
    typedef struct packed {
        logic        valid;
        logic [31:0] pc;
        logic [31:0] instr;
        logic        rd_wen;
        logic [4:0]  rd;
        logic [31:0] rd_wdata;
        logic        trap;
    } retire_lane_t;

    typedef struct packed {
        retire_lane_t lane0;
        retire_lane_t lane1;
    } retire_bundle_t;

endpackage
