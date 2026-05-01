module control(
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
    // 1. 数据前递逻辑 (保持完美的原版逻辑)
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
    // 2. 经典停顿与冲刷控制 (完美适配总线握手)
    // ==========================================
    always @(*) begin
        // 默认不暂停、不冲刷
        PC_hold      = 1'b0;
        IF_ID_hold   = 1'b0;
        ID_EX_hold   = 1'b0;
        EX_MEM_hold  = 1'b0;
        IF_ID_flush  = 1'b0;
        ID_EX_flush  = 1'b0;
        MEM_WB_flush = 1'b0;

        // --- 优先级 1：LSU 访存停顿 (最高优先级) ---
        if (lsu_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1; 
            ID_EX_hold   = 1'b1; 
            EX_MEM_hold  = 1'b1;
            MEM_WB_flush = 1'b1;
        end
        // --- 优先级 2：分支预测失败纠错 ---
        else if (EX_Mispredict) begin
            PC_hold      = 1'b0;
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
        end
        // --- 优先级 3：取指总线停顿 (就是这里被我之前坑了) ---
        else if (if_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1;
            ID_EX_flush  = 1'b1;
        end
        // --- 优先级 4：Load-Use 数据冒险 ---
        else if (ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
                ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) begin
            PC_hold     = 1'b1;
            IF_ID_hold  = 1'b1;
            ID_EX_flush = 1'b1;
        end
    end
endmodule