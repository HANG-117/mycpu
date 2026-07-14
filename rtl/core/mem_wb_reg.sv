import cpu_mem_pkg::*;

module mem_wb_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        ex2_allowin_i,
    input  wire        redirect_i,
    input  wire        trap_flush_i,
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
    (* max_fanout = "32" *) logic mem_wb_update_en;
    logic mem_wb_flush;

    assign commit_pending_o = valid_o && !consumed_q;

    // MEM/WB has a private CE. A branch redirect opens this bank, matching
    // the old hold behavior, but only a trap flushes the older WB token.
    always_comb begin
        mem_wb_update_en = ex2_allowin_i;
        mem_wb_flush     = trap_flush_i;

        if (redirect_i)
            mem_wb_update_en = 1'b1;
        if (trap_flush_i)
            mem_wb_update_en = 1'b1;
    end

    always_ff @(posedge clk) begin 
        if (rst) begin
            valid_o <= 1'b0;
            consumed_q <= 1'b0;
        end else begin
            // ------------------------------------------------
            // 路径 A：数据包和控制包，只受本级 update enable 管控
            // ------------------------------------------------
            if (mem_wb_update_en) begin
                data_o  <= data_i;
                ctrl_o  <= ctrl_i;
                shadow_mem_wb_rd <= data_i.rd;
                shadow_mem_wb_rd_valid <= ctrl_i.rd_valid; // 只有当要写回寄存器时才有效
            end
            
            // ------------------------------------------------
            // 路径 B：Valid 标签，flush 一票否决撕掉标签
            // ------------------------------------------------
            if (mem_wb_flush) begin
                valid_o <= 1'b0;
                consumed_q <= 1'b0;
            end else if (mem_wb_update_en) begin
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
