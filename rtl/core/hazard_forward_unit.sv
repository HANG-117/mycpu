module hazard_forward_unit import cpu_ctrl_pkg::*;(
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd, EX_MEM_rd, MEM_WB_rd,
    input  ID_EX_MemRead, EX_MEM_RegWrite, MEM_WB_RegWrite,
    input  lsu_stall, if_stall,

    output fwd_ctrl_t fwd_ctrl_o,
    output stall_ctrl_t stall_ctrl_o,
    output flush_ctrl_t flush_ctrl_o
);
    always_comb begin 
        fwd_ctrl_o.ForwardA = 2'b00;
        fwd_ctrl_o.ForwardB = 2'b00;
        if(EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs1))
            fwd_ctrl_o.ForwardA = 2'b10;
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs1))
            fwd_ctrl_o.ForwardA = 2'b01;
        if(EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs2))
            fwd_ctrl_o.ForwardB = 2'b10;
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs2))
            fwd_ctrl_o.ForwardB = 2'b01;
    end

    // 经典停顿与冲刷控制逻辑
    always_comb begin
        stall_ctrl_o.PC_hold = 1'b0;
        stall_ctrl_o.IF_ID_hold = 1'b0;
        stall_ctrl_o.ID_EX_hold = 1'b0;
        stall_ctrl_o.EX_MEM_hold = 1'b0;
        flush_ctrl_o.IF_ID_flush = 1'b0;
        flush_ctrl_o.ID_EX_flush = 1'b0;
        flush_ctrl_o.MEM_WB_flush = 1'b0;
        // 优先级 1：LSU 访存停顿
        if (lsu_stall) begin
            stall_ctrl_o.PC_hold = 1'b1;
            stall_ctrl_o.IF_ID_hold = 1'b1;
            stall_ctrl_o.ID_EX_hold = 1'b1;
            stall_ctrl_o.EX_MEM_hold = 1'b1;
            flush_ctrl_o.MEM_WB_flush = 1'b1;
        end 
        // 优先级 3：取指总线停顿
        else if (if_stall) begin
            stall_ctrl_o.PC_hold = 1'b1;
            stall_ctrl_o.IF_ID_hold = 1'b1;
            flush_ctrl_o.ID_EX_flush = 1'b1;
        end
        //优先级 4：Load-Use 数据冒险
        else if (ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
                ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) begin
            stall_ctrl_o.PC_hold = 1'b1;
            stall_ctrl_o.IF_ID_hold = 1'b1;
            flush_ctrl_o.ID_EX_flush = 1'b1;
        end
    end





endmodule