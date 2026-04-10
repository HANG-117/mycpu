module if_id_reg(
    input clk,
    input rst,
    input stall_i,           // 暂停信号（1 = 保持当前值）
    input flush_i,           // 冲刷信号（1 = 插入 NOP）
    input valid_i,           // 输入指令是否有效（0 = NOP）
    
    input [31:0] if_pc_i,
    output logic [31:0] if_id_pc_o,

    input [31:0] if_instr_i,
    output logic [31:0] if_id_instr_o,
    output logic if_id_valid_o  // 当前输出指令是否有效（0 = NOP）
);
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 复位：PC 回到启动地址，指令清零
            if_id_pc_o <= 32'h8000_0000;
            if_id_instr_o <= 32'h0000_0000;
            if_id_valid_o <= 1'b0;
        end else if (flush_i) begin
            // 冲刷：插入 NOP，清除错误取指
            if_id_pc_o <= 32'h0000_0000;
            if_id_instr_o <= 32'h0000_0013;
            if_id_valid_o <= 1'b0;
        end else if (!stall_i) begin
            // 正常流动：锁存 IF 阶段输出
            if_id_pc_o <= if_pc_i;
            if_id_instr_o <= if_instr_i;
            if_id_valid_o <= valid_i;
        end
        // stall_i == 1 时保持原值（暂停）
    end

endmodule
