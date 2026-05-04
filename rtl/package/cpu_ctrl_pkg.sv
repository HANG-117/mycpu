package cpu_ctrl_pkg;

    // 前递控制信号包
    typedef struct packed {
        logic [1:0] ForwardA;
        logic [1:0] ForwardB;
    } fwd_ctrl_t;

    // 停顿控制信号包
    typedef struct packed {
        logic PC_hold;
        logic IF_ID_hold;
        logic ID_EX_hold;
        logic EX_MEM_hold;
    } stall_ctrl_t;

    // 冲刷控制信号包
    typedef struct packed {
        logic IF_ID_flush;
        logic ID_EX_flush;
        logic MEM_WB_flush;
    } flush_ctrl_t;

endpackage