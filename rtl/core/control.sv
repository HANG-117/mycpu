module control(
    // 输入：流水线各级寄存器源/目的操作数编号
    input  [4:0] IF_ID_rs1, IF_ID_rs2,       // IF/ID 级源寄存器
    input  [4:0] ID_EX_rs1, ID_EX_rs2,       // ID/EX 级源寄存器
    input  [4:0] ID_EX_rd,                   // ID/EX 级目的寄存器
    input  [4:0] EX_MEM_rd,                  // EX/MEM 级目的寄存器
    input  [4:0] MEM_WB_rd,                  // MEM/WB 级目的寄存器

    // 输入：控制信号
    input  ID_EX_MemRead,                    // ID/EX 级是否为 Load 指令
    input  EX_MEM_RegWrite,                  // EX/MEM 级是否写寄存器
    input  MEM_WB_RegWrite,                  // MEM/WB 级是否写寄存器
    
    // 分支预测错误信号
    input  EX_Mispredict,                    // EX阶段发现的预测失败信号

    // 新增：全局停顿请求信号
    input lsu_stall,                         // 访存阶段的BRAM等待停顿请求
    input if_stall,                          // 取指阶段的BRAM等待停顿请求

    // 输出：数据前递选择
    output reg [1:0] ForwardA, ForwardB,     // 00=寄存器堆，10=EX/MEM前递，01=MEM/WB前递

    // 输出：停顿与冲刷控制
    output reg PC_hold,                      // PC 暂停
    output reg IF_ID_hold,                   // IF/ID 寄存器暂停
    output reg ID_EX_hold,                   // ID/EX 寄存器暂停
    output reg EX_MEM_hold,                  // EX/MEM 寄存器暂停
        
    output reg ID_EX_flush,                  // 冲刷 ID/EX 寄存器
    output reg IF_ID_flush,                  // 冲刷 IF/ID 寄存器
    output reg MEM_WB_flush                  // 冲刷 MEM/WB 寄存器
);

    // ==========================================
    // 1. 数据前递逻辑 (Forwarding Unit)
    // ==========================================
    always @(*) begin
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // --- Forward A (rs1) ---
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs1)) begin
            ForwardA = 2'b10;
        end else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs1)) begin
            ForwardA = 2'b01;
        end

        // --- Forward B (rs2) ---
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs2)) begin
            ForwardB = 2'b10;
        end else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs2)) begin
            ForwardB = 2'b01;
        end
    end

    // ==========================================
    // 2. 停顿与冲刷逻辑 (Hazard Detection Unit)
    // ==========================================
    always @(*) begin
        // 初始默认值
        PC_hold      = 1'b0;
        IF_ID_hold   = 1'b0;
        ID_EX_hold   = 1'b0;
        EX_MEM_hold  = 1'b0;
        IF_ID_flush  = 1'b0;
        ID_EX_flush  = 1'b0;
        MEM_WB_flush = 1'b0;

        // 优先级 1：结构冒险（LSU 访存停顿）
        if (lsu_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1; 
            ID_EX_hold   = 1'b1; 
            EX_MEM_hold  = 1'b1; 
            // 【关键修复】：必须加回来！强行给 WB 塞入气泡，防止写回垃圾数据
            MEM_WB_flush = 1'b1; 
        end
        // 优先级 2：结构冒险（IF 取指停顿）
        else if (if_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1;
            
            if (EX_Mispredict) begin
                // 如果恰好遇到分支预测失败，优先冲刷
                IF_ID_flush  = 1'b1;
                ID_EX_flush  = 1'b1;
            end else begin
                // 【关键修复】：必须冲刷后级！给 EX 塞入气泡，防止同一条指令连续两拍重复执行
                ID_EX_flush  = 1'b1; 
            end
        end
        // 优先级 3：控制冒险（分支预测错误）
        else if (EX_Mispredict) begin
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
        end
        // 优先级 4：数据冒险（load-use 冒险，需插入气泡）
        else if (ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
           ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) begin
            PC_hold     = 1'b1;
            IF_ID_hold  = 1'b1;
            ID_EX_flush = 1'b1;
        end
    end

endmodule