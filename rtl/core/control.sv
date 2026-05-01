module control(
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd, EX_MEM_rd, MEM_WB_rd,
    input  ID_EX_MemRead, EX_MEM_RegWrite, MEM_WB_RegWrite,
    input  EX_Mispredict, lsu_stall, if_stall,

    output reg [1:0] ForwardA, ForwardB,
    // 【核心修复】：注入物理克隆属性，强制打散 134 的高扇出！
    (* max_fanout = "16" *) output wire PC_hold,
    (* max_fanout = "16" *) output wire IF_ID_hold,
    (* max_fanout = "16" *) output wire ID_EX_hold,
    (* max_fanout = "16" *) output wire EX_MEM_hold,
    (* max_fanout = "16" *) output wire IF_ID_flush,
    (* max_fanout = "16" *) output wire ID_EX_flush,
    (* max_fanout = "16" *) output wire MEM_WB_flush
);

    // ==========================================
    // 1. 数据前递逻辑 (保持你原本完美的逻辑)
    // ==========================================
    always @(*) begin
        ForwardA = 2'b00; ForwardB = 2'b00;
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs1))
            ForwardA = 2'b10;
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs1))
            ForwardA = 2'b01;

        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs2))
            ForwardB = 2'b10;
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs2))
            ForwardB = 2'b01;
    end

    // ==========================================
    // 2. 扁平化停顿与冲刷控制 (终极时序优化版)
    // ==========================================
    
    // 提取 Load-Use 冒险条件
    wire load_use_hazard = ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
                           ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2));

    // 【核心解耦1】：Hold 信号完全独立，绝对不再受 Mispredict 拖累！
    assign EX_MEM_hold = lsu_stall;
    assign ID_EX_hold  = lsu_stall;
    assign IF_ID_hold  = lsu_stall | if_stall | load_use_hazard;
    
    // PC_hold 比较特殊：如果有停顿请求，PC必须停。
    // 但是！如果同时发生了分支预测失败，PC_hold 必须被强制拉低（放行），以便写入恢复地址。
    assign PC_hold     = (lsu_stall | if_stall | load_use_hazard) & (~EX_Mispredict);

    // 【核心解耦2】：Flush 信号专门处理异常情况
    // 1. 发生预测失败时，清洗 ID 和 EX 级
    // 2. 发生 Load-Use 冒险时，清洗 EX 级（插入气泡）
    // 3. LSU停顿且IF停顿时，不冲刷，而是让流水线自然保持
    assign IF_ID_flush  = EX_Mispredict;
    assign ID_EX_flush  = EX_Mispredict | load_use_hazard | if_stall;
    assign MEM_WB_flush = lsu_stall;

endmodule