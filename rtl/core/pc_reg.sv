module pc_reg(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,

    // 统一重定向接口：trap/mret/分支恢复都走这里
    input  logic        redirect_valid_i,
    input  logic [31:0] redirect_target_i,

    // 分支预测接口
    input  logic        if_pred_taken_i,
    input  logic [31:0] if_pred_target_i,

    output logic [31:0] pc_curr_o
);

    logic [31:0] next_pc_val;

    always_comb begin
        if (redirect_valid_i) begin
            next_pc_val = redirect_target_i;
        end else if (if_pred_taken_i) begin
            next_pc_val = if_pred_target_i;
        end else begin
            next_pc_val = pc_curr_o + 32'd4;
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= 32'h8000_0000;
        end 
        else if(redirect_valid_i) begin
            pc_curr_o <= redirect_target_i;
        end
        else if (!stall_i) begin
            pc_curr_o <= next_pc_val;
        end
    end

endmodule
