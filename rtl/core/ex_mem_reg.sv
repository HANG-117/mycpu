import cpu_ex_pkg::*; // 必须引入我们刚刚定义的包

module ex_mem_reg(
    input  clk,
    input  rst,
    input  ex2_allowin_i,
    input  redirect_i,
    input  trap_flush_i,
    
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
    (* max_fanout = "32" *) logic       ex_mem_update_en;
    logic ex_mem_flush;

    // EX/MEM owns the CE for its data, control, and shadow register bank.
    always_comb begin
        ex_mem_update_en = ex2_allowin_i;
        ex_mem_flush     = 1'b0;

        if (redirect_i) begin
            ex_mem_update_en = 1'b1;
            ex_mem_flush     = 1'b1;
        end
        if (trap_flush_i) begin
            ex_mem_update_en = 1'b1;
            ex_mem_flush     = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            valid_o <= 1'b0;
        end else begin
            // ------------------------------------------------
            // 路径 A：数据包和控制包，只受本级 update enable 管控
            // ------------------------------------------------
            if (ex_mem_update_en) begin
                data_o <= data_i;
                ctrl_o <= ctrl_i;
                shadow_ex_mem_rd <= data_i.rd;
                shadow_ex_mem_rd_valid <= ctrl_i.rd_valid; // 只有当要写
            end
            
            // ------------------------------------------------
            // 路径 B：Valid 标签，flush 一票否决撕掉标签
            // ------------------------------------------------
            if (ex_mem_flush) begin
                valid_o <= 1'b0;
            end else if (ex_mem_update_en) begin
                valid_o <= valid_i;
            end
        end
    end
    
    assign shadow_ex_mem_rd_o = shadow_ex_mem_rd;
    assign shadow_ex_mem_rd_valid_o = shadow_ex_mem_rd_valid;

endmodule
