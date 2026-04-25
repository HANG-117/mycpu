module branch_predictor #(
    // Branch History Table Address Width 
    parameter BTB_AW = 6  // 64个表项 (2^6)
)(
    input  logic        clk,
    input  logic        rst,

    // IF 阶段预测接口 (组合逻辑)
    input  logic [31:0] if_pc_i,          // 当前取指 PC
    output logic        pred_taken_o,     // 预测是否跳转
    output logic [31:0] pred_target_o,    // 预测跳转目标

    // 更新阶段接口 (时序逻辑，现在通常来自 MEM 级)
    input  logic [31:0] update_pc_i,        // 更新阶段指令 PC
    input  logic        update_is_branch_i, // 是否为分支/跳转指令
    input  logic        actual_taken_i,     // 实际是否跳转
    input  logic [31:0] actual_target_i     // 实际跳转目标
);

    // 将 1 左移 BTB_AW 位，计算深度
    localparam BTB_DEPTH = 1 << BTB_AW;

    // ==========================================================
    // 0. 状态机参数定义 (避免 enum 带来的 Vivado 综合 Bug)
    // ==========================================================
    localparam logic [1:0]
        Not_Taken_Strongly = 2'b00,
        Not_Taken_Weakly   = 2'b01,
        Taken_Weakly       = 2'b10,
        Taken_Strongly     = 2'b11;

    // ==========================================================
    // 1. 存储结构定义 (强制使用 RAM 节省资源和布线延迟)
    // ==========================================================
    
    // 目标地址和标签：强制使用分布式 RAM 
    (* ram_style = "distributed" *) logic [31:0] btb_target [BTB_DEPTH];
    (* ram_style = "distributed" *) logic [23:0] btb_tag    [BTB_DEPTH];

    // 有效位和状态机：通常会被综合成触发器 (Flip-Flops)
    logic       btb_valid [BTB_DEPTH];
    logic [1:0] bht_state [BTB_DEPTH]; 

    // ==========================================================
    // 2. 地址解析逻辑 (提取 Index 和 Tag)
    // ==========================================================
    // IF 阶段读取地址解析
    wire [BTB_AW-1:0] if_idx = if_pc_i[BTB_AW+1:2];
    wire [23:0]       if_tag = if_pc_i[31:BTB_AW+2];

    // 更新阶段写入地址解析
    wire [BTB_AW-1:0] update_idx = update_pc_i[BTB_AW+1:2];
    wire [23:0]       update_tag = update_pc_i[31:BTB_AW+2];

    // ==========================================================
    // 3. IF 阶段：预测逻辑 (组合逻辑)
    // ==========================================================
    assign pred_taken_o  = btb_valid[if_idx] && (btb_tag[if_idx] == if_tag) && (bht_state[if_idx][1]);
    
    // 如果预测不跳转，直接强行输出 0，绝对不允许未初始化的 BTB 吐出 X 态进入流水线！
    assign pred_target_o = pred_taken_o ? btb_target[if_idx] : 32'h0000_0000;
    // ==============================================

    // ==========================================================
    // 4. 更新阶段：状态写入逻辑 (时序逻辑)
    // ==========================================================
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < BTB_DEPTH; i++) begin
                // 复位有效位和状态，不复位目标地址RAM以节省资源
                btb_valid[i] <= 1'b0;
                bht_state[i] <= Not_Taken_Weakly; 
            end
        end
        else if (update_is_branch_i) begin
            // 1. 更新 BTB 表项（拉高有效位，写入标签和实际跳转目标）
            btb_valid[update_idx] <= 1'b1;
            btb_tag[update_idx]   <= update_tag;
            
            if (actual_taken_i) begin
                btb_target[update_idx] <= actual_target_i;
            end

            // 2. 更新 BHT 状态机（2位饱和计数器）
            case (bht_state[update_idx])
                Not_Taken_Strongly: begin
                    if (actual_taken_i) bht_state[update_idx] <= Not_Taken_Weakly;
                    else                bht_state[update_idx] <= Not_Taken_Strongly;
                end
                
                Not_Taken_Weakly: begin
                    if (actual_taken_i) bht_state[update_idx] <= Taken_Weakly;
                    else                bht_state[update_idx] <= Not_Taken_Strongly;
                end
                
                Taken_Weakly: begin
                    if (actual_taken_i) bht_state[update_idx] <= Taken_Strongly;
                    else                bht_state[update_idx] <= Not_Taken_Weakly;
                end
                
                Taken_Strongly: begin
                    if (actual_taken_i) bht_state[update_idx] <= Taken_Strongly;
                    else                bht_state[update_idx] <= Taken_Weakly;
                end
                
                default: begin
                    bht_state[update_idx] <= Not_Taken_Weakly;
                end
            endcase
        end
    end

endmodule
