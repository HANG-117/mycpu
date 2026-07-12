import cpu_mem_pkg::*;

module mem_wb_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        stall_i,
    input  wire        flush_i,
    // WB 已在本拍退休当前 token。即使上游 MEM 因 miss 停住，也必须
    // 清除 valid，防止 CSR/寄存器堆在后续周期重复提交同一条指令。
    input  wire        consume_i,
    
    // ==========================================
    // 独立控制信号 (护照)
    // ==========================================
    input  wire        valid_i,          // 输入指令是否有效
    output logic       valid_o,          // 输出指令是否有效
    // token 尚未退休。valid_o 在停顿期间保留，供 EX1 的 WB 前递使用；
    // consume_i 仅关闭该 token 的一次性架构提交。
    output logic       commit_pending_o,

    // ==========================================
    // 打包的输入 (来自 MEM 阶段)
    // ==========================================
    input  mem_wb_data_t data_i,
    input  mem_wb_ctrl_t ctrl_i,

    // ==========================================
    // 打包的输出 (发往 WBU 阶段)
    // ==========================================
    output mem_wb_data_t data_o,
    output mem_wb_ctrl_t ctrl_o,
    output logic         shadow_mem_wb_rd_valid_o,
    output logic [4:0]   shadow_mem_wb_rd_o
);
    
    (* max_fanout = "4" *) logic [4:0] shadow_mem_wb_rd;
    (* max_fanout = "4" *) logic       shadow_mem_wb_rd_valid;
    logic consumed_q;

    assign commit_pending_o = valid_o && !consumed_q;

    always_ff @(posedge clk) begin 
        if (rst) begin
            valid_o <= 1'b0;
            consumed_q <= 1'b0;
        end else begin
            // ------------------------------------------------
            // 路径 A：数据包和控制包，只受 stall 管控无脑流
            // ------------------------------------------------
            if (!stall_i) begin
                data_o  <= data_i;
                ctrl_o  <= ctrl_i;
                shadow_mem_wb_rd <= data_i.rd;
                shadow_mem_wb_rd_valid <= ctrl_i.rd_valid; // 只有当要写回寄存器时才有效
            end
            
            // ------------------------------------------------
            // 路径 B：Valid 标签，flush 一票否决撕掉标签
            // ------------------------------------------------
            if (flush_i) begin
                valid_o <= 1'b0;
                consumed_q <= 1'b0;
            end else if (!stall_i) begin
                valid_o <= valid_i;
                consumed_q <= 1'b0;
            end else if (consume_i) begin
                // 保留 data/ctrl/valid，直到上游能送来下一包；EX1 仍可
                // 从该已提交结果前递，但 WBU/CSR 不会再次写入。
                consumed_q <= 1'b1;
            end
        end
    end
    assign shadow_mem_wb_rd_valid_o = shadow_mem_wb_rd_valid;
    assign shadow_mem_wb_rd_o = shadow_mem_wb_rd;

endmodule
