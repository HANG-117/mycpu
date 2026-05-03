module control import cpu_ctrl_pkg::*; (
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd, EX_MEM_rd, MEM_WB_rd,
    input  ID_EX_MemRead, EX_MEM_RegWrite, MEM_WB_RegWrite,
    input  EX_Mispredict, lsu_stall, if_stall,
    input  IF_ID_Valid, ID_EX_Valid, EX_MEM_Valid, MEM_WB_Valid,
    output reg [1:0] ForwardA, ForwardB,
    output reg PC_hold, IF_ID_hold, ID_EX_hold, EX_MEM_hold,
    output reg IF_ID_flush, ID_EX_flush, MEM_WB_flush
);

    // ==========================================
    // 内部连线设计
    //===========================================
    fwd_ctrl_t fwd_ctrl;
    stall_ctrl_t stall_ctrl;
    flush_ctrl_t base_flush;
    flush_ctrl_t jump_flush;
    logic jump_req;

    hazard_forward_unit u_hfu (
        .IF_ID_rs1(IF_ID_rs1), .IF_ID_rs2(IF_ID_rs2),
        .ID_EX_rs1(ID_EX_rs1), .ID_EX_rs2(ID_EX_rs2),
        .ID_EX_rd(ID_EX_rd), .EX_MEM_rd(EX_MEM_rd), .MEM_WB_rd(MEM_WB_rd),
        .ID_EX_MemRead(ID_EX_MemRead), .EX_MEM_RegWrite(EX_MEM_RegWrite), .MEM_WB_RegWrite(MEM_WB_RegWrite),
        .lsu_stall(lsu_stall), .if_stall(if_stall),
        .IF_ID_Valid(IF_ID_Valid), .ID_EX_Valid(ID_EX_Valid), .EX_MEM_Valid(EX_MEM_Valid), .MEM_WB_Valid(MEM_WB_Valid),
        .fwd_ctrl_o(fwd_ctrl),
        .stall_ctrl_o(stall_ctrl),
        .flush_ctrl_o(base_flush)
    );

    jump_unit u_ju (
        .EX_Mispredict_i(EX_Mispredict),
        .jump_req_o(jump_req), // 【新增�?�顶层不�?要关心这个信号，直接丢弃
        .jump_flush_o(jump_flush)
    );

    always_comb begin
    ForwardA = fwd_ctrl.ForwardA;
    ForwardB = fwd_ctrl.ForwardB;

    // ==========================================
    // 1. 停顿逻辑 (Hold)：绝对不允许混入 jump_req！
    // ==========================================
    if (lsu_stall) begin
        {PC_hold, IF_ID_hold, ID_EX_hold, EX_MEM_hold} = 4'b1111;
    end 
    else if (if_stall || stall_ctrl.PC_hold) begin
        PC_hold      = stall_ctrl.PC_hold;
        IF_ID_hold   = stall_ctrl.IF_ID_hold;
        ID_EX_hold   = stall_ctrl.ID_EX_hold;
        EX_MEM_hold  = 1'b0;
    end 
    else begin
        {PC_hold, IF_ID_hold, ID_EX_hold, EX_MEM_hold} = 4'b0000;
    end

    // ==========================================
    // 2. 冲刷逻辑 (Flush)：独立结算
    // ==========================================
    if (lsu_stall) begin
        {IF_ID_flush, ID_EX_flush, MEM_WB_flush} = 3'b001;
    end 
    else if (jump_req) begin // 分支预测失败，冲刷前两级
        IF_ID_flush  = jump_flush.IF_ID_flush;
        ID_EX_flush  = jump_flush.ID_EX_flush;
        MEM_WB_flush = 1'b0;
    end 
    else if (if_stall || stall_ctrl.PC_hold) begin
        IF_ID_flush  = base_flush.IF_ID_flush;
        ID_EX_flush  = base_flush.ID_EX_flush;
        MEM_WB_flush = 1'b0;
    end 
    else begin
        {IF_ID_flush, ID_EX_flush, MEM_WB_flush} = 3'b000;
    end

end
endmodule
