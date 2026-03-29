module pc_reg(
    input clk,
    input rst,
    input stall_i,           //流水线暂停信号
    input pc_sel_i,          // 分支/跳转选择
    input [31:0] pc_target_i, // 分支/跳转目标地址
    output logic [31:0] pc_curr_o     
);

    wire [31:0] next_pc_val = (pc_sel_i) ? pc_target_i : (pc_curr_o + 32'd4);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= 32'h8000_0000; 
        end else if (!stall_i) begin
            pc_curr_o <= next_pc_val;
        end
    end

endmodule
