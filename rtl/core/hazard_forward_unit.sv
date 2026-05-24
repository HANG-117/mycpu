module hazard_forward_unit import cpu_ctrl_pkg::*;(
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd, EX_MEM_rd, MEM_WB_rd,

    input  ID_EX_MemRead, EX_MEM_RegWrite, MEM_WB_RegWrite,

    input  lsu_stall, if_stall,
    input  IF_ID_Valid, ID_EX_Valid, EX_MEM_Valid, MEM_WB_Valid,
    input  logic       mem_load,

    output fwd_ctrl_t fwd_ctrl_o,
    output stall_ctrl_t stall_ctrl_o,
    output flush_ctrl_t flush_ctrl_o
);
    always_comb begin 
        // 核心修复：整体赋 0，绝对不留死角
        fwd_ctrl_o = '0; 
        
        // 优先级 1：来自 MEM 阶段的前推 (增加 !mem_load 条件)
        if(EX_MEM_Valid && ID_EX_Valid && EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs1) && !mem_load)
            fwd_ctrl_o.ForwardA = 2'b10;
        // 优先级 2：来自 WB 阶段的前推
        else if (MEM_WB_Valid && ID_EX_Valid && MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs1))
            fwd_ctrl_o.ForwardA = 2'b01;
            
        // ==========================================
        // 操作数 B (rs2) 的前推选择
        // ==========================================
        // 优先级 1：来自 MEM 阶段的前推 (增加 !mem_load 条件)
        if(EX_MEM_Valid && ID_EX_Valid && EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs2) && !mem_load)
            fwd_ctrl_o.ForwardB = 2'b10;
        // 优先级 2：来自 WB 阶段的前推
        else if (MEM_WB_Valid && ID_EX_Valid && MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs2))
            fwd_ctrl_o.ForwardB = 2'b01;
    end

    // 经典停顿与冲刷控制逻辑
    always_comb begin
        // 核心修复：整体赋 0，消灭锁存器和 X 态
        stall_ctrl_o = '0;
        flush_ctrl_o = '0;
        
        if (if_stall) begin
            stall_ctrl_o.PC_hold = 1'b1;
            stall_ctrl_o.IF_ID_hold = 1'b1;
            flush_ctrl_o.ID_EX_flush = 1'b1;
        end
        else if (IF_ID_Valid && ID_EX_Valid && ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
                ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) begin
            stall_ctrl_o.PC_hold = 1'b1;
            stall_ctrl_o.IF_ID_hold = 1'b1;
            flush_ctrl_o.ID_EX_flush = 1'b1;
        end
    end




endmodule