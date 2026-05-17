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
    output ex_mem_ctrl_t ctrl_o,
    output logic         shadow_ex_mem_rd_valid_o,
    output logic [4:0]   shadow_ex_mem_rd_o
);
    (* max_fanout = "4" *) logic [4:0] shadow_ex_mem_rd;
    (* max_fanout = "4" *) logic       shadow_ex_mem_rd_valid;
    
    always_ff @(posedge clk) begin
        if (rst) begin
            valid_o <= 1'b0;
        end else begin
            // ------------------------------------------------
            // 路径 A：数据包和控制包，只受 stall 管控无脑流
            // ------------------------------------------------
            if (!stall_i) begin
                data_o <= data_i;
                ctrl_o <= ctrl_i;
                shadow_ex_mem_rd <= data_i.rd;
                shadow_ex_mem_rd_valid <= ctrl_i.rd_valid; // 只有当要写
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
    
    assign shadow_ex_mem_rd_o = shadow_ex_mem_rd;
    assign shadow_ex_mem_rd_valid_o = shadow_ex_mem_rd_valid;

endmodule