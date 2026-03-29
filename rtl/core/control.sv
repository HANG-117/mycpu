module control(
    // --- 输入：来自流水线寄存器的寄存器编号 ---
    input  [4:0] IF_ID_rs1, IF_ID_rs2,       // 译码阶段的源寄存器
    input  [4:0] ID_EX_rs1, ID_EX_rs2,       // 执行阶段的源寄存器
    input  [4:0] ID_EX_rd,                   // 执行阶段的目标寄存器
    input  [4:0] EX_MEM_rd,                  // 访存阶段的目标寄存器
    input  [4:0] MEM_WB_rd,                  // 写回阶段的目标寄存器

    // --- 输入：来自控制单元的信号 ---
    input  ID_EX_MemRead,                    // 上一条是 Load 指令
    input  EX_MEM_RegWrite,                  // MEM 级指令要写寄存器
    input  MEM_WB_RegWrite,                  // WB 级指令要写寄存器
    input  Branch_Taken,                     // 分支跳转成功（用于冲刷）

    // --- 输出：控制信号 ---
    output reg [1:0] ForwardA, ForwardB,     // 前递选择
    output reg PC_hold,                      // 停顿：保持 PC
    output reg IF_ID_hold,                   // 停顿：保持 IF/ID 寄存器
    output reg ID_EX_flush,                  // 冲刷：清空 ID/EX (插入气泡)
    output reg IF_ID_flush                   // 冲刷：清空 IF/ID (分支预测失败)
);

    // ==========================================
    // 1. 数据前递逻辑 (Forwarding Unit)
    // ==========================================
    always @(*) begin
        // 默认不前推（00：表示直接使用来自 ID/EX 寄存器里的原生读取数据）
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // --- Forward A (rs1) ---
        // 优先级 1：从 EX/MEM 级前推 (最新数据，覆盖旧数据)
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs1)) begin
            ForwardA = 2'b10;
        end
        // 优先级 2：从 MEM/WB 级前推
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs1)) begin
            ForwardA = 2'b01;
        end

        // --- Forward B (rs2) ---
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs2)) begin
            ForwardB = 2'b10;
        end
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs2)) begin
            ForwardB = 2'b01;
        end
    end

    // ==========================================
    // 2. 停顿与冲刷逻辑 (Hazard Detection Unit)
    // ==========================================
    always @(*) begin
        // 默认状态：流水线全速奔跑，不卡顿、不冲刷
        PC_hold     = 1'b0;
        IF_ID_hold  = 1'b0;
        ID_EX_flush = 1'b0;
        IF_ID_flush = 1'b0;

        // --- 情况 A: Load-Use 冒险检测 ---
        // 发现上一条指令是 Load，且 Load 的目标寄存器正好是当前 ID 阶段指令需要的源寄存器
        // 增加 (ID_EX_rd != 5'b0) 防止 load 到 x0 引起不必要的停顿
        if (ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
           ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) begin
            PC_hold     = 1'b1;     // PC 停住，下个周期重新取当前指令
            IF_ID_hold  = 1'b1;     // IF/ID 寄存器冻结
            ID_EX_flush = 1'b1;     // 往 EX 阶段塞入一个全 0 的气泡 (NOP)
        end

        // --- 情况 B: 控制冒险 (分支跳转) ---
        // 发生跳转时，必须无条件冲刷错误路径上的指令
        if (Branch_Taken) begin
            // 假设你的分支地址计算和判断是在 EX 阶段完成的：
            IF_ID_flush = 1'b1;     // 杀掉 IF 阶段刚刚盲猜取进来的指令
            ID_EX_flush = 1'b1;     // 杀掉 ID 阶段的指令（因为它属于错误的分支预测）
            
            // 关键修正：解除 Load-Use 可能带来的死锁
            // 如果跳转指令本身由于前面有 Load 而触发了 Hold，但它现在要跳转了，
            // 必须释放 PC 和 IF/ID，让 PC 去抓取正确的 target_address
            PC_hold     = 1'b0;
            IF_ID_hold  = 1'b0;
        end
    end

endmodule