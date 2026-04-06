module pc_reg(
    input clk,
    input rst,
    input stall_i,            // 流水线暂停信号（1 = 保持 PC 不变）
    input pc_sel_i,           // PC 来源选择：0 = PC+4，1 = 跳转目标地址
    input [31:0] pc_target_i, // 分支/跳转目标地址
    output logic [31:0] pc_curr_o     // 当前 PC 值
);

    wire [31:0] next_pc_val = (pc_sel_i) ? pc_target_i : (pc_curr_o + 32'd4);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= 32'h8000_0000; // 复位后 PC 从 0x8000_0000 开始
        end else if (!stall_i) begin
            pc_curr_o <= next_pc_val;
        end
        // stall_i == 1 时保持当前 PC（流水线暂停）
    end

endmodule
