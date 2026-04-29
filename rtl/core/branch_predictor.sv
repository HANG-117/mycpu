module branch_predictor #(
    parameter BTB_AW = 6  // 64项 (2^6)
)(
    input  logic        clk,
    input  logic        rst,

    // IF级预测接口 (组合逻辑)
    input  logic [31:0] if_pc_i,          
    output logic        pred_taken_o,     
    output logic [31:0] pred_target_o,    

    // EX级更新接口 (时序逻辑)
    input  logic [31:0] ex_pc_i,          
    input  logic        ex_is_branch_i,   
    input  logic        ex_actual_taken_i,
    input  logic [31:0] ex_actual_target_i
);

    localparam BTB_DEPTH = 1 << BTB_AW;

    localparam logic [1:0]
        Not_Taken_Strongly = 2'b00,
        Not_Taken_Weakly   = 2'b01,
        Taken_Weakly       = 2'b10,
        Taken_Strongly     = 2'b11;

    // ==========================================================
    // 1. 存储结构定义 
    // ==========================================================
    (* ram_style = "distributed" *) logic [31:0] btb_target [BTB_DEPTH];
    // 【优化1】Tag 位宽砍到 8 位，极大地缩短 IF 阶段的比较器延迟
    (* ram_style = "distributed" *) logic [7:0]  btb_tag    [BTB_DEPTH];

    logic       btb_valid [BTB_DEPTH];
    logic [1:0] bht_state [BTB_DEPTH]; 

    // ==========================================================
    // 2. 地址计算逻辑
    // ==========================================================
    wire [BTB_AW-1:0] if_idx = if_pc_i[BTB_AW+1:2];
    wire [7:0]        if_tag = if_pc_i[BTB_AW+9:BTB_AW+2]; // 只取8位

    wire [BTB_AW-1:0] ex_idx = ex_pc_i[BTB_AW+1:2];
    wire [7:0]        ex_tag = ex_pc_i[BTB_AW+9:BTB_AW+2]; // 只取8位

    // ==========================================================
    // 3. IF级：预测逻辑 (组合逻辑)
    // ==========================================================
    assign pred_taken_o  = btb_valid[if_idx] && (btb_tag[if_idx] == if_tag) && (bht_state[if_idx][1]);
    assign pred_target_o = pred_taken_o ? btb_target[if_idx] : 32'h0000_0000;

    // ==========================================================
    // 4. EX级：更新逻辑 (拆分为两个独立的块，拯救 Vivado 综合！)
    // ==========================================================
    
    // 【优化2 - 模块A】：带复位的状态与标志寄存器
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < BTB_DEPTH; i++) begin
                btb_valid[i] <= 1'b0;
                bht_state[i] <= Not_Taken_Weakly; 
            end
        end else if (ex_is_branch_i) begin
            btb_valid[ex_idx] <= 1'b1;
            case (bht_state[ex_idx])
                Not_Taken_Strongly: bht_state[ex_idx] <= ex_actual_taken_i ? Not_Taken_Weakly : Not_Taken_Strongly;
                Not_Taken_Weakly:   bht_state[ex_idx] <= ex_actual_taken_i ? Taken_Weakly     : Not_Taken_Strongly;
                Taken_Weakly:       bht_state[ex_idx] <= ex_actual_taken_i ? Taken_Strongly   : Not_Taken_Weakly;
                Taken_Strongly:     bht_state[ex_idx] <= ex_actual_taken_i ? Taken_Strongly   : Taken_Weakly;
                default:            bht_state[ex_idx] <= Not_Taken_Weakly;
            endcase
        end
    end

    // 【优化2 - 模块B】：绝对不能带复位的 RAM 阵列 (保证综合成 LUTRAM)
    always_ff @(posedge clk) begin 
        if (ex_is_branch_i) begin
            btb_tag[ex_idx] <= ex_tag;
            if (ex_actual_taken_i) begin
                btb_target[ex_idx] <= ex_actual_target_i;
            end
        end
    end

endmodule