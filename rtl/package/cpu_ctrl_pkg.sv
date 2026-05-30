package cpu_ctrl_pkg;

    typedef struct packed {
        logic [1:0] ForwardA;
        logic [1:0] ForwardB;
    } fwd_ctrl_t;

    typedef struct packed {
        logic PC_hold;
        logic IF_ID_hold;
        logic ID_EX_hold;
        logic EX1_EX2_hold;
        logic EX_MEM_hold;
        logic MEM_WB_hold;
    } stall_ctrl_t;

    typedef struct packed {
        logic IF_ID_flush;
        logic ID_EX_flush;
        logic EX1_EX2_flush;
        logic EX_MEM_flush;
        logic MEM_WB_flush;
    } flush_ctrl_t;

endpackage

