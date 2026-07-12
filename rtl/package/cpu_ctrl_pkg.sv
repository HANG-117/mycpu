package cpu_ctrl_pkg;

    localparam logic [2:0] FWD_NONE     = 3'b000;
    localparam logic [2:0] FWD_MEM_WB   = 3'b001;
    localparam logic [2:0] FWD_EX_MEM   = 3'b010;
    localparam logic [2:0] FWD_EX2      = 3'b011;
    localparam logic [2:0] FWD_MEM_LOAD = 3'b100;

    typedef struct packed {
        logic [2:0] ForwardA;
        logic [2:0] ForwardB;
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

