module branch_predictor #(
    // Branch History Table Address Width 
    parameter BTB_AW = 6  // 64项表项 (2^6)
)(
    input  logic        clk,
    input  logic        rst,

    // IF 阶段预测接口 (组合逻辑)
    input  logic [31:0] if_pc_i,          // 当前取指 PC
    output logic        pred_taken_o,     // 预测是否跳转
    output logic [31:0] pred_target_o,    // 预测的跳转目标

    // EX 阶段更新接口 (时序逻辑)
    input  logic [31:0] ex_pc_i,          // EX 阶段指令的 PC
    input  logic        ex_is_branch_i,   // EX 阶段是否为分支/跳转指令
    input  logic        ex_actual_taken_i,// 实际是否跳转
    input  logic [31:0] ex_actual_target_i// 实际跳转目标
);

    // 让 1 向左移动 BTB_AW 位，右边自动补 0，即 2 的 BTB_AW 次方
    localparam BTB_DEPTH = 1 << BTB_AW;

    // ==========================================================
    // 0. 状态机常量定义 (替代 enum，彻底消灭 Vivado 解析 Bug)
    // ==========================================================
    localparam logic [1:0]
        Not_Taken_Strongly = 2'b00,
        Not_Taken_Weakly   = 2'b01,
        Taken_Weakly       = 2'b10,
        Taken_Strongly     = 2'b11;

    // ==========================================================
    // 1. 存储结构定义 (严格区分 RAM 和 触发器)
    // ==========================================================
    
    // 【数据体】：强制用 RAM，省资源，解决 -1.4ns 时序违例
    (* ram_style = "distributed" *) logic [31:0] btb_target [BTB_DEPTH];
    (* ram_style = "distributed" *) logic [23:0] btb_tag    [BTB_DEPTH];

    // 【控制位】：无 RAM 属性，综合成纯触发器 (Flip-Flops)
    // 只有触发器才能在复位时一拍清零，防止上板子时 PC 被劫持到 0 空间
    logic       btb_valid [BTB_DEPTH];
    logic [1:0] bht_state [BTB_DEPTH]; // 直接使用 logic [1:0] 数组

    // ==========================================================
    // 2. 地址解析逻辑 (提取 Index 和 Tag)
    // ==========================================================
    // IF 阶段读取地址解析
    wire [BTB_AW-1:0] if_idx = if_pc_i[BTB_AW+1:2];
    wire [23:0]       if_tag = if_pc_i[31:BTB_AW+2];

    // EX 阶段更新地址解析
    wire [BTB_AW-1:0] ex_idx = ex_pc_i[BTB_AW+1:2];
    wire [23:0]       ex_tag = ex_pc_i[31:BTB_AW+2];

    // ==========================================================
    // 3. IF 阶段：预测逻辑 (组合逻辑)
    // ==========================================================
    // 预测跳转条件：有效位为1 && 标签匹配 && BHT状态最高位为1 (即 Taken_Weakly 或 Taken_Strongly)
    assign pred_taken_o  = btb_valid[if_idx] && (btb_tag[if_idx] == if_tag) && (bht_state[if_idx][1]);
    assign pred_target_o = btb_target[if_idx];

    // ==========================================================
    // 4. EX 阶段：复位与更新逻辑 (时序逻辑)
    // ==========================================================
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < BTB_DEPTH; i++) begin
                // 仅复位控制位触发器，保证上电绝对安静。绝对不复位 RAM！
                btb_valid[i] <= 1'b0;
                bht_state[i] <= Not_Taken_Weakly; 
            end
        end
        else if (ex_is_branch_i) begin
            // 1. 更新 BTB 表项（标记有效、写入标签、写入目标地址）
            btb_valid[ex_idx] <= 1'b1;
            btb_tag[ex_idx]   <= ex_tag;
            
            if (ex_actual_taken_i) begin
                btb_target[ex_idx] <= ex_actual_target_i;
            end

            // 2. 更新 BHT：2 位饱和计数器状态机
            // 展开为纯正的 if-else 块，不使用 (? :) 三目运算符，防止 Vivado 解析冒号时崩溃
            case (bht_state[ex_idx])
                Not_Taken_Strongly: begin
                    if (ex_actual_taken_i) bht_state[ex_idx] <= Not_Taken_Weakly;
                    else                   bht_state[ex_idx] <= Not_Taken_Strongly;
                end
                
                Not_Taken_Weakly: begin
                    if (ex_actual_taken_i) bht_state[ex_idx] <= Taken_Weakly;
                    else                   bht_state[ex_idx] <= Not_Taken_Strongly;
                end
                
                Taken_Weakly: begin
                    if (ex_actual_taken_i) bht_state[ex_idx] <= Taken_Strongly;
                    else                   bht_state[ex_idx] <= Not_Taken_Weakly;
                end
                
                Taken_Strongly: begin
                    if (ex_actual_taken_i) bht_state[ex_idx] <= Taken_Strongly;
                    else                   bht_state[ex_idx] <= Taken_Weakly;
                end
                
                default: begin
                    bht_state[ex_idx] <= Not_Taken_Weakly;
                end
            endcase
        end
    end

endmodule