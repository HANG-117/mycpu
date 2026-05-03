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

    always_ff @(posedge clk) begin 
        if (rst) begin
            valid_o <= 1'b0;
        end else begin
            // ------------------------------------------------
            // 路径 A：数据包和控制包，只受 stall 管控无脑流
            // ------------------------------------------------
            if (!stall_i) begin
                data_o  <= data_i;
                ctrl_o  <= ctrl_i;
            end
            
            // ------------------------------------------------
            // 路径 B：Valid 标签，flush 一票否决撕掉标签
            // ------------------------------------------------
            if (flush_i) begin
                valid_o <= 1'b0;
            end else if (!stall_i) begin
                valid_o <= valid_i;
            end
        end
    end

endmodule