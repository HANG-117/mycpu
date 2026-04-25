module pc_reg(
    input clk,
    input rst,
    input stall_i,            // 流水线暂停信号
    input pc_sel_i,           // PC 来源选择
    input [31:0] pc_target_i, // 跳转目标地址
    output logic [31:0] pc_curr_o     // 当前 PC 值
);

    // 内部信号定义
    logic rst_done; 
    wire [31:0] next_pc_val = (pc_sel_i) ? pc_target_i : (pc_curr_o + 32'd4);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= 32'h8000_0000; // 复位回到入口地址
            rst_done  <= 1'b0;          // 复位期间标记为“未就绪”
        end else if (!stall_i) begin
            if (!rst_done) begin
                // 【核心逻辑】：复位释放后的第一个有效时钟沿，
                // 强制 PC 保持在 8000_0000 一拍。
                // 这一拍是给 BRAM 读指令用的（BRAM 需要一拍出数）。
                pc_curr_o <= 32'h8000_0000; 
                rst_done  <= 1'b1;      // 标记启动完成，下一拍开始加 4
            end else begin
                pc_curr_o <= next_pc_val;
            end
        end
    end

endmodule
