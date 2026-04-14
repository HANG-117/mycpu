module branch_predictor #(
    //Branch History Table Address Width 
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
    //让1向左移动BTB_AW位，右边自动补0，即2的BTB_AW次方
    localparam BTB_DEPTH = 1 << BTB_AW;
    
    // 2-bit 饱和计数器状态
    typedef enum logic [1:0] {
        Not_Taken_Strongly = 2'b00,
        Not_Taken_Weakly   = 2'b01,
        Taken_Weakly       = 2'b10,
        Taken_Strongly     = 2'b11
    } state_e;

    // ============================================================
    // 这里的修改：添加了 ram_style 属性并完善了复位初始化
    // ============================================================

    // 存储结构：强制使用分布式 RAM (LUTRAM) 降低组合逻辑读取延迟 [cite: 5-7]
    (* ram_style = "distributed" *) logic [31:0]  btb_target [BTB_DEPTH];
    (* ram_style = "distributed" *) logic [23:0]  btb_tag    [BTB_DEPTH];
    (* ram_style = "distributed" *) logic         btb_valid  [BTB_DEPTH];
    (* ram_style = "distributed" *) state_e       bht_state  [BTB_DEPTH];

    // --- IF 阶段：预测 (保持不变) ---
    wire [BTB_AW-1:0] if_idx = if_pc_i[BTB_AW+1:2];
    wire [23:0]       if_tag = if_pc_i[31:BTB_AW+2];
    assign pred_taken_o  = btb_valid[if_idx] && (btb_tag[if_idx] == if_tag) && (bht_state[if_idx][1]);
    assign pred_target_o = btb_target[if_idx];

    // --- EX 阶段：更新 ---
    wire [BTB_AW-1:0] ex_idx = ex_pc_i[BTB_AW+1:2];
    wire [23:0]       ex_tag = ex_pc_i[31:BTB_AW+2];

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 修改点：初始化所有内存单元，防止仿真出现红线 "X" [cite: 13-14]
            for (int i = 0; i < BTB_DEPTH; i++) begin
                btb_valid[i]  <= 1'b0;
                btb_tag[i]    <= 24'b0;
                btb_target[i] <= 32'b0;
                bht_state[i]  <= Not_Taken_Weakly;
            end
        end 
        else if (ex_is_branch_i) begin
            // 1. 更新 BTB 表项（标记有效、写入标签、写入目标地址）
            btb_valid[ex_idx] <= 1'b1;
            btb_tag[ex_idx]   <= ex_tag;
            if (ex_actual_taken_i) btb_target[ex_idx] <= ex_actual_target_i;

            // 2. 更新 BHT：2 位饱和计数器状态机（核心预测逻辑）
            case (bht_state[ex_idx])
                Not_Taken_Strongly: bht_state[ex_idx] <= ex_actual_taken_i ? Not_Taken_Weakly : Not_Taken_Strongly;
                Not_Taken_Weakly:   bht_state[ex_idx] <= ex_actual_taken_i ? Taken_Weakly     : Not_Taken_Strongly;
                Taken_Weakly:       bht_state[ex_idx] <= ex_actual_taken_i ? Taken_Strongly   : Not_Taken_Weakly;
                Taken_Strongly:     bht_state[ex_idx] <= ex_actual_taken_i ? Taken_Strongly   : Taken_Weakly;
            endcase
        end
    end
endmodule