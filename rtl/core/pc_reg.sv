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
    input  logic [31:0] if_sequential_step_i,

    output logic [31:0] pc_curr_o
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= 32'h8000_0000;
        end else if (redirect_valid_i) begin
            // redirect 优先级必须高于 stall
            // trap/mret/branch recovery 不能被 icache stall 卡住
            pc_curr_o <= redirect_target_i;
        end else if (!stall_i) begin
            if (if_pred_taken_i) begin
                pc_curr_o <= if_pred_target_i;
            end else begin
                pc_curr_o <= pc_curr_o + if_sequential_step_i;
            end
        end
        // stall_i == 1 时不写 pc_curr_o
        // 让 Vivado 推断成 CE，而不是 D 端自反馈 mux
    end

endmodule
