import cpu_mem_pkg::*;

module mem_wb_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        stall_i,
    input  wire        flush_i,
    
    // ==========================================
    // 独立控制信号 (护照)
    // ==========================================
    input  wire        valid_i,          // 输入指令是否有效
    output logic       valid_o,          // 输出指令是否有效

    // ==========================================
    // 打包的输入 (来自 MEM 阶段)
    // ==========================================
    input  mem_wb_data_t data_i,
    input  mem_wb_ctrl_t ctrl_i,

    // ==========================================
    // 打包的输出 (发往 WBU 阶段)
    // ==========================================
    output mem_wb_data_t data_o,
    output mem_wb_ctrl_t ctrl_o
);

    always_ff @(posedge clk) begin // 推荐移除 or posedge rst，采用同步复位更好，但如果你整个工程都是异步复位，可以保留。
        if (rst) begin
            valid_o <= 1'b0;
            ctrl_o.rd_valid <= 1'b0;
            ctrl_o.wb_sel   <= 2'b0;
            ctrl_o.load     <= 1'b0;
            // data_o 无需显式清零，节省资源
        end 
        else if (flush_i) begin
            // ----------------------------------------------------
            // 冲刷：清零有效位和核心写使能
            // ----------------------------------------------------
            valid_o <= 1'b0;
            ctrl_o.rd_valid <= 1'b0;
            
            // 【核心优化】：绝对不要碰 data_o 的内部信号 (pc, instr, alu_result 等)
        end 
        else if (!stall_i) begin
            valid_o <= valid_i;
            data_o  <= data_i;
            ctrl_o  <= ctrl_i;
        end
        // stall_i == 1 时，天然保持原值
    end

endmodule