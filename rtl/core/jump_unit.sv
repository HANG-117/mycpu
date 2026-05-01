module jump_unit import cpu_ctrl_pkg::*; (
    input logic EX_Mispredict_i,         // 来自 EX 级的预测失败信号
    output flush_ctrl_t jump_flush_o         // 发送给各级寄存器的冲刷控制信号
);
    always_comb begin
        jump_flush_o.IF_ID_flush = 1'b0;
        jump_flush_o.ID_EX_flush = 1'b0;
        jump_flush_o.MEM_WB_flush = 1'b0;
        if (EX_Mispredict_i) begin
            // 只要 EX 级发出预测失败信号，就必须冲刷 IF/ID 和 ID/EX 寄存器
            jump_flush_o.IF_ID_flush = 1'b1;
            jump_flush_o.ID_EX_flush = 1'b1;
            jump_flush_o.MEM_WB_flush = 1'b0; // MEM/WB 不需要冲刷
        end 
    end
endmodule
