module control import cpu_ctrl_pkg::*; (
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd, EX_MEM_rd, MEM_WB_rd,
    input  ID_EX_MemRead, EX_MEM_RegWrite, MEM_WB_RegWrite,
    input  EX_Mispredict, lsu_stall, if_stall,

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

    hazard_forward_unit u_hfu (
        .IF_ID_rs1(IF_ID_rs1), .IF_ID_rs2(IF_ID_rs2),
        .ID_EX_rs1(ID_EX_rs1), .ID_EX_rs2(ID_EX_rs2),
        .ID_EX_rd(ID_EX_rd), .EX_MEM_rd(EX_MEM_rd), .MEM_WB_rd(MEM_WB_rd),
        .ID_EX_MemRead(ID_EX_MemRead), .EX_MEM_RegWrite(EX_MEM_RegWrite), .MEM_WB_RegWrite(MEM_WB_RegWrite),
        .lsu_stall(lsu_stall), .if_stall(if_stall),
        .fwd_ctrl_o(fwd_ctrl),
        .stall_ctrl_o(stall_ctrl),
        .flush_ctrl_o(base_flush)
    );

    jump_unit u_ju (
        .EX_Mispredict_i(EX_Mispredict),
        .jump_flush_o(jump_flush)
    );

    always_comb begin
        // 转发控制信号直接来自 Hazard Unit
        ForwardA = fwd_ctrl.ForwardA;
        ForwardB = fwd_ctrl.ForwardB;

        // 停顿控制信号优先级：LSU 访存停顿 > 取指总线停顿 > Load-Use 数据冒险
        PC_hold     = stall_ctrl.PC_hold; 
        IF_ID_hold  = stall_ctrl.IF_ID_hold  & ~IF_ID_flush;
        ID_EX_hold  = stall_ctrl.ID_EX_hold  & ~ID_EX_flush;
        EX_MEM_hold = stall_ctrl.EX_MEM_hold;

        // 冲刷控制信号优先级：EX 级分支预测失败 > LSU 访存停顿 > 取指总线停顿 > Load-Use 数据冒险
        IF_ID_flush = jump_flush.IF_ID_flush | base_flush.IF_ID_flush;
        ID_EX_flush = jump_flush.ID_EX_flush | base_flush.ID_EX_flush;
        MEM_WB_flush = base_flush.MEM_WB_flush; // MEM/WB 只受 LSU 和取指总线停顿影响，不受分支预测失败影响
    end
endmodule