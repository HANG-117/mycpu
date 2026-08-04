import cpu_mem_pkg::*;

module mem_wb_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        ex2_allowin_i,
    input  wire        redirect_i,
    input  wire        trap_flush_i,
    // Kept for source compatibility.  In the elastic pipeline consume_i is
    // also the downstream-ready indication for this one-entry WB buffer.
    input  wire        consume_i,

    // ==========================================
    // 独立控制信号 (护照)
    // ==========================================
    input  wire        valid_i,          // 输入指令是否有效
    output logic       valid_o,          // 输出指令是否有效
    // token 尚未向 ROB 报告完成。valid_o 在停顿期间保留，供 EX1 的 WB
    // 前递使用；consume_i 只关闭该 token 的一次性 completion 脉冲。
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
    (* keep = "true", max_fanout = "32" *) logic metadata_update_en;
    (* keep = "true", max_fanout = "32" *) logic result_update_en;
    (* keep = "true", max_fanout = "32" *) logic control_update_en;
    (* keep = "true", max_fanout = "16" *) logic shadow_update_en;

    assign commit_pending_o = valid_o;
    assign metadata_update_en = ex2_allowin_i;
    assign result_update_en   = ex2_allowin_i;
    assign control_update_en  = ex2_allowin_i;
    assign shadow_update_en   = ex2_allowin_i;

    always_ff @(posedge clk) begin 
        if (rst) begin
            valid_o <= 1'b0;
        end else begin
            if (metadata_update_en) begin
                data_o.pc       <= data_i.pc;
                data_o.instr    <= data_i.instr;
                data_o.rob_tag  <= data_i.rob_tag;
                data_o.rd       <= data_i.rd;
                data_o.dst_phy  <= data_i.dst_phy;
                data_o.pc_plus4 <= data_i.pc_plus4;
                data_o.next_pc  <= data_i.next_pc;
                data_o.csr_addr <= data_i.csr_addr;
            end

            if (result_update_en) begin
                data_o.alu_result  <= data_i.alu_result;
                data_o.store_addr  <= data_i.store_addr;
                data_o.store_wdata <= data_i.store_wdata;
                data_o.store_be    <= data_i.store_be;
                data_o.store_is_mmio <= data_i.store_is_mmio;
                data_o.dram_rdata  <= data_i.dram_rdata;
                data_o.perip_rdata <= data_i.perip_rdata;
                data_o.mul_result  <= data_i.mul_result;
                data_o.div_result  <= data_i.div_result;
                data_o.mul_valid   <= data_i.mul_valid;
                data_o.div_valid   <= data_i.div_valid;
                data_o.csr_rdata   <= data_i.csr_rdata;
                data_o.csr_wdata   <= data_i.csr_wdata;
            end

            if (control_update_en) begin
                ctrl_o <= ctrl_i;
            end

            if (shadow_update_en) begin
                shadow_mem_wb_rd <= data_i.rd;
                shadow_mem_wb_rd_valid <= ctrl_i.rd_valid;
            end

            // Branch redirect keeps the resolving branch.  A terminal WB
            // completion consumes the old token and kills the younger MEM
            // result before the ROB-head trap transition on the next edge.
            if (trap_flush_i) begin
                valid_o <= 1'b0;
            end else if (ex2_allowin_i) begin
                valid_o <= valid_i;
            end
        end
    end
    assign shadow_mem_wb_rd_valid_o = shadow_mem_wb_rd_valid;
    assign shadow_mem_wb_rd_o = shadow_mem_wb_rd;

endmodule
