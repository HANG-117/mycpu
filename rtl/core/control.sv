module control(
    // 输入：寄存器编号（用于数据前递和 Load-Use 冲突检测）
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd,
    input  [4:0] EX_MEM_rd,
    input  [4:0] MEM_WB_rd,

    // 输入：必要的控制信号
    input  ID_EX_MemRead,
    input  EX_MEM_RegWrite,
    input  MEM_WB_RegWrite,
    
    // 输入：跳转与停顿信号
    input  EX_Mispredict,    // 分支预测失败
    input  lsu_stall,        // MEM 阶段 BRAM 读延迟停顿
    input  if_stall,         // IF 阶段 BRAM 读延迟停顿

    // 输出：数据前递信号 (00:来自寄存器, 10:来自EX/MEM, 01:来自MEM/WB)
    output reg [1:0] ForwardA, ForwardB,

    // 输出：流水线寄存器控制信号
    output reg PC_hold,
    output reg IF_ID_hold,
    output reg ID_EX_hold,
    output reg EX_MEM_hold,
    output reg IF_ID_flush,
    output reg ID_EX_flush,
    output reg MEM_WB_flush
);

    // ==========================================
    // 1. 数据前递 (Forwarding Unit)
    // ==========================================
    always @(*) begin
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // 转发来自 EX/MEM 级的结果
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs1))
            ForwardA = 2'b10;
        // 转发来自 MEM/WB 级的结果
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs1))
            ForwardA = 2'b01;

        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs2))
            ForwardB = 2'b10;
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs2))
            ForwardB = 2'b01;
    end

    // ==========================================
    // 2. 停顿与冲刷控制 (Hazard Detection Unit)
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

        // --- 优先级 1：LSU 访存停顿 (BRAM 模式核心) ---
        // 当 MEM 阶段正在等待 BRAM 返回 Load 数据时
        if (lsu_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1; 
            ID_EX_hold   = 1'b1; 
            EX_MEM_hold  = 1'b1; 
            // 关键：给 WB 级发 Flush，产生一个气泡，防止在这一拍写入无效的 0
            MEM_WB_flush = 1'b1; 
        end
        
        // --- 优先级 2：取指停顿 ---
        else if (if_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1;
            ID_EX_flush  = 1'b1; // 给 ID/EX 发气泡
            if (EX_Mispredict) IF_ID_flush = 1'b1;
        end

        // --- 优先级 3：分支预测失败纠错 ---
        else if (EX_Mispredict) begin
            IF_ID_flush  = 1'b1;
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