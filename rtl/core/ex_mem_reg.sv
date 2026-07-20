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
    (* keep = "true", max_fanout = "32" *) logic ex_mem_update_en;
    (* keep = "true", max_fanout = "32" *) logic metadata_update_en;
    (* keep = "true", max_fanout = "32" *) logic payload_update_en;
    (* keep = "true", max_fanout = "32" *) logic control_update_en;
    (* keep = "true", max_fanout = "4"  *) logic shadow_update_en;
    (* keep = "true", max_fanout = "32" *) logic valid_update_en;
    (* keep = "true", max_fanout = "4"  *) logic [4:0] shadow_ex_mem_rd;
    (* keep = "true", max_fanout = "4"  *) logic       shadow_ex_mem_rd_valid;
    logic ex_mem_flush;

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

    assign metadata_update_en = ex_mem_update_en;
    assign payload_update_en  = ex_mem_update_en;
    assign control_update_en  = ex_mem_update_en;
    assign shadow_update_en   = ex_mem_update_en;
    assign valid_update_en    = ex_mem_update_en;

    always_ff @(posedge clk) begin
        if (rst) begin
            valid_o <= 1'b0;
        end else begin
            // ------------------------------------------------
            // 路径 A：数据包和控制包，只受本级 update enable 管控
            // ------------------------------------------------
            if (metadata_update_en) begin
                data_o.pc               <= data_i.pc;
                data_o.instr            <= data_i.instr;
                data_o.rd               <= data_i.rd;
                data_o.imm              <= data_i.imm;
                data_o.pc_plus4         <= data_i.pc_plus4;
                data_o.actual_taken     <= data_i.actual_taken;
                data_o.actual_target    <= data_i.actual_target;
                data_o.mispredict       <= data_i.mispredict;
                data_o.recovery_pc      <= data_i.recovery_pc;
            end

            if (payload_update_en) begin
                data_o.alu_result       <= data_i.alu_result;
                data_o.dram_hit         <= data_i.dram_hit;
                data_o.rs2_val          <= data_i.rs2_val;
                data_o.rs1_val          <= data_i.rs1_val;
                data_o.mul_result       <= data_i.mul_result;
                data_o.div_result       <= data_i.div_result;
                data_o.mul_valid        <= data_i.mul_valid;
                data_o.div_valid        <= data_i.div_valid;
                data_o.csr_addr         <= data_i.csr_addr;
                data_o.csr_rdata        <= data_i.csr_rdata;
                data_o.csr_wdata        <= data_i.csr_wdata;
            end

            if (control_update_en) begin
                ctrl_o <= ctrl_i;
            end

            if (shadow_update_en) begin
                data_o.local_pht_state  <= data_i.local_pht_state;
                data_o.global_pht_state <= data_i.global_pht_state;
                data_o.chooser_state    <= data_i.chooser_state;
                data_o.local_pht_idx    <= data_i.local_pht_idx;
                data_o.global_pht_idx   <= data_i.global_pht_idx;
                data_o.chooser_idx      <= data_i.chooser_idx;
                shadow_ex_mem_rd <= data_i.rd;
                shadow_ex_mem_rd_valid <= ctrl_i.rd_valid; // 只有当要写
            end
            
            // ------------------------------------------------
            // 路径 B：Valid 标签，flush 一票否决撕掉标签
            // ------------------------------------------------
            if (ex_mem_flush) begin
                valid_o <= 1'b0;
            end else if (valid_update_en) begin
                valid_o <= valid_i;
            end
        end
    end
    
    assign shadow_ex_mem_rd_o = shadow_ex_mem_rd;
    assign shadow_ex_mem_rd_valid_o = shadow_ex_mem_rd_valid;

endmodule
