import cpu_ex_pkg::*; // 必须引入我们刚刚定义的包

module ex_mem_reg(
    input  clk,
    input  rst,
    input  stall_i,
    input  flush_i,
    
    // ==========================================
    // 独立控制信号 (护照)
    // ==========================================
    input  valid_i,          // 输入指令是否有效（0 = NOP气泡）
    output logic valid_o,    // 输出指令是否有效

    // ==========================================
    // 打包后的输入 (来自 EX 阶段)
    // ==========================================
    input  ex_mem_data_t data_i,
    input  ex_mem_ctrl_t ctrl_i,

    // ==========================================
    // 打包后的输出 (发往 MEM 阶段)
    // ==========================================
    output ex_mem_data_t data_o,
    output ex_mem_ctrl_t ctrl_o
);

    always_ff @(posedge clk) begin
        if (rst) begin
            // 复位：只管有效位即可
            valid_o <= 1'b0;
        end 
        else if (!stall_i) begin
            // ----------------------------------------------------
            //  物理层极致解耦：数据和控制信号无脑打拍向下流
            // 彻底切断 flush_i 强加给它们的隐式 CE (Hold) 逻辑！
            // ----------------------------------------------------
            data_o <= data_i;
            ctrl_o <= ctrl_i;
            
            // ----------------------------------------------------
            // 唯一的冲刷拦截点：用 valid_o 作为后级所有破坏性动作的闸门
            // ----------------------------------------------------
            if (flush_i) begin
                valid_o <= 1'b0;
            end 
            else begin
                valid_o <= valid_i;
            end
        end
    end

endmodule