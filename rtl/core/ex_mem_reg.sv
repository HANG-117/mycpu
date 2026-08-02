import cpu_ex_pkg::*;

module ex_mem_reg(
    input  clk,
    input  rst,
    input  ex2_allowin_i,
    input  redirect_i,
    input  trap_flush_i,

    input  valid_i,
    output logic valid_o,

    input  ex_mem_data_t data_i,
    input  ex_mem_ctrl_t ctrl_i,

    output ex_mem_data_t data_o,
    output ex_mem_ctrl_t ctrl_o,
    output logic         shadow_ex_mem_rd_valid_o,
    output logic [4:0]   shadow_ex_mem_rd_o
);
    (* max_fanout = "4" *) logic [4:0] shadow_ex_mem_rd;
    (* max_fanout = "4" *) logic       shadow_ex_mem_rd_valid;
    (* keep = "true", max_fanout = "16" *) logic metadata_update_en;
    (* keep = "true", max_fanout = "16" *) logic payload_update_en;
    (* keep = "true", max_fanout = "16" *) logic sideband_update_en;
    (* keep = "true", max_fanout = "16" *) logic control_update_en;
    (* keep = "true", max_fanout = "16" *) logic shadow_update_en;
    (* keep = "true", max_fanout = "16" *) logic valid_update_en;
    // Replicate the local ready into small register groups.  Keeping the
    // aliases separate prevents a single several-hundred-load CE net after
    // placement while preserving identical ready/valid semantics.
    assign metadata_update_en = ex2_allowin_i;
    assign payload_update_en  = ex2_allowin_i;
    assign sideband_update_en = ex2_allowin_i;
    assign control_update_en  = ex2_allowin_i;
    assign shadow_update_en   = ex2_allowin_i;
    assign valid_update_en    = ex2_allowin_i;

    always_ff @(posedge clk) begin
        if (rst) begin
            valid_o <= 1'b0;
        end else begin
            if (metadata_update_en) begin
                data_o.pc            <= data_i.pc;
                data_o.instr         <= data_i.instr;
                data_o.rob_tag       <= data_i.rob_tag;
                data_o.rd            <= data_i.rd;
                data_o.imm           <= data_i.imm;
                data_o.pc_plus4      <= data_i.pc_plus4;
                data_o.actual_taken  <= data_i.actual_taken;
                data_o.actual_target <= data_i.actual_target;
                data_o.mispredict    <= data_i.mispredict;
                data_o.recovery_pc   <= data_i.recovery_pc;
            end

            if (payload_update_en) begin
                data_o.alu_result       <= data_i.alu_result;
                data_o.lsu_addr         <= data_i.lsu_addr;
                data_o.rs2_val          <= data_i.rs2_val;
                data_o.rs1_val          <= data_i.rs1_val;
                data_o.load_rdata_early <= data_i.load_rdata_early;
                data_o.load_store_epoch <= data_i.load_store_epoch;
                data_o.bypass_value     <= data_i.bypass_value;
                data_o.mul_result       <= data_i.mul_result;
                data_o.div_result       <= data_i.div_result;
                data_o.mul_valid        <= data_i.mul_valid;
                data_o.div_valid        <= data_i.div_valid;
                data_o.csr_addr         <= data_i.csr_addr;
                data_o.csr_rdata        <= data_i.csr_rdata;
                data_o.csr_wdata        <= data_i.csr_wdata;
            end

            if (sideband_update_en) begin
                data_o.addr_offset  <= data_i.addr_offset;
                data_o.dcache_index <= data_i.dcache_index;
                data_o.dcache_tag   <= data_i.dcache_tag;
                data_o.dcache_word  <= data_i.dcache_word;
                data_o.l0_index     <= data_i.l0_index;
                data_o.l0_tag       <= data_i.l0_tag;
            end

            if (control_update_en) begin
                ctrl_o <= ctrl_i;
            end

            if (shadow_update_en) begin
                data_o.load_hit_early   <= data_i.load_hit_early;
                data_o.bypass_valid     <= data_i.bypass_valid;
                data_o.is_dram          <= data_i.is_dram;
                data_o.local_pht_state  <= data_i.local_pht_state;
                data_o.global_pht_state <= data_i.global_pht_state;
                data_o.chooser_state    <= data_i.chooser_state;
                data_o.local_pht_idx    <= data_i.local_pht_idx;
                data_o.global_pht_idx   <= data_i.global_pht_idx;
                data_o.chooser_idx      <= data_i.chooser_idx;
                shadow_ex_mem_rd        <= data_i.rd;
                shadow_ex_mem_rd_valid  <= ctrl_i.rd_valid;
            end

            if (redirect_i || trap_flush_i) begin
                valid_o <= 1'b0;
            end else if (valid_update_en) begin
                valid_o <= valid_i;
            end
        end
    end

    assign shadow_ex_mem_rd_o = shadow_ex_mem_rd;
    assign shadow_ex_mem_rd_valid_o = shadow_ex_mem_rd_valid;

endmodule
