module cpu_early_dcache_ctrl (
    input  logic                       clk_i,
    input  logic                       rst_i,
    input  logic                       redirect_valid_i,
    input  logic                       trap_flush_i,
    input  logic                       mem_allowin_i,
    input  logic                       ex2_result_valid_i,
    input  cpu_ex_pkg::ex_mem_data_t   ex_data_i,
    input  cpu_ex_pkg::ex_mem_ctrl_t   ex_ctrl_i,
    input  logic                       id_ex_valid_i,
    input  cpu_id_pkg::id_ex_data_t    id_ex_data_i,
    input  cpu_id_pkg::id_ex_ctrl_t    id_ex_ctrl_i,
    input  logic [31:0]                id_ex_early_load_addr_i,
    input  logic                       id_ex_early_load_addr_valid_i,
    input  logic                       ex1_ex2_valid_i,
    input  cpu_ex_pkg::ex1_ex2_data_t  ex1_ex2_data_i,
    input  cpu_ex_pkg::ex1_ex2_ctrl_t  ex1_ex2_ctrl_i,
    input  logic                       ex2_bypass_valid_i,
    input  logic                       ex2_bypass_safe_i,
    input  logic [31:0]                ex2_bypass_value_i,
    input  logic                       ex_mem_valid_i,
    input  cpu_ex_pkg::ex_mem_data_t   ex_mem_data_i,
    input  cpu_ex_pkg::ex_mem_ctrl_t   ex_mem_ctrl_i,
    input  logic                       ex_mem_bypass_safe_i,
    input  logic                       wb_wen_i,
    input  logic [4:0]                 wb_rd_i,
    input  logic [31:0]                wb_wdata_i,
    output logic                       early_probe_safe_o,
    output logic                       early_probe_candidate_o,
    output logic                       early_probe_blocked_dependency_o,
    output logic                       early_probe_valid_o,
    output logic [31:0]                early_probe_addr_o,
    output logic                       early_store_valid_o,
    output cpu_rob_pkg::rob_tag_t      early_store_tag_o,
    output logic [31:0]                early_store_addr_o,
    output logic [31:0]                early_store_wdata_o,
    output logic [3:0]                 early_store_be_o
);

    logic [31:0] ex2_store_wdata;
    logic [3:0]  ex2_store_be;
    logic        probe_dependency;
    logic        wb_base_forward;
    logic        ex_mem_base_match;
    logic        ex_mem_base_forward;
    logic        ex2_base_match;
    logic        ex2_base_forward;
    logic        older_base_valid;
    logic [31:0] older_base;

    always_comb begin
        unique case (ex_ctrl_i.mem_size)
            2'b00: begin
                ex2_store_be    = 4'b0001 << ex_data_i.lsu_addr[1:0];
                ex2_store_wdata = {4{ex_data_i.rs2_val[7:0]}};
            end
            2'b01: begin
                ex2_store_be = 4'b0011 <<
                               {ex_data_i.lsu_addr[1], 1'b0};
                ex2_store_wdata = {2{ex_data_i.rs2_val[15:0]}};
            end
            default: begin
                ex2_store_be    = 4'b1111;
                ex2_store_wdata = ex_data_i.rs2_val;
            end
        endcase
    end

    // This local replica avoids routing the broad EX/MEM payload through the
    // L0 probe path and back into EX1/EX2.
    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            early_store_valid_o <= 1'b0;
        end else if (redirect_valid_i || trap_flush_i) begin
            early_store_valid_o <= 1'b0;
        end else if (mem_allowin_i) begin
            early_store_valid_o <= ex2_result_valid_i && ex_ctrl_i.store &&
                                   !ex_ctrl_i.exc_valid;
            early_store_tag_o   <= ex_data_i.rob_tag;
            early_store_addr_o  <= ex_data_i.lsu_addr;
            early_store_wdata_o <= ex2_store_wdata;
            early_store_be_o    <= ex2_store_be;
        end
    end

    always_comb begin
        wb_base_forward = !id_ex_data_i.rs1_producer_valid &&
                          wb_wen_i && (wb_rd_i != 5'd0) &&
                          (wb_rd_i == id_ex_data_i.rs1);
        ex_mem_base_match = ex_mem_valid_i && ex_mem_ctrl_i.rd_valid &&
                            (ex_mem_data_i.rd != 5'd0) &&
                            (id_ex_data_i.rs1_producer_valid
                             ? (ex_mem_data_i.rob_tag ==
                                id_ex_data_i.rs1_producer_tag)
                             : (ex_mem_data_i.rd == id_ex_data_i.rs1));
        ex_mem_base_forward = ex_mem_base_match &&
                              ex_mem_data_i.bypass_valid &&
                              ex_mem_bypass_safe_i;
        ex2_base_match = ex1_ex2_valid_i && ex1_ex2_ctrl_i.rd_valid &&
                         (ex1_ex2_data_i.rd != 5'd0) &&
                         (id_ex_data_i.rs1_producer_valid
                          ? (ex1_ex2_data_i.rob_tag ==
                             id_ex_data_i.rs1_producer_tag)
                          : (ex1_ex2_data_i.rd == id_ex_data_i.rs1));
        ex2_base_forward = ex2_base_match && ex2_bypass_valid_i &&
                           ex2_bypass_safe_i;
        older_base_valid = ex_mem_base_forward || wb_base_forward;
        if (ex_mem_base_forward)
            older_base = ex_mem_data_i.bypass_value;
        else
            older_base = wb_wdata_i;

        // Keep the youngest EX2 producer on its direct carry chain.  Older
        // EX/MEM and WB sources share a second adder because they are lower
        // priority and never need to be evaluated simultaneously.
        if (ex2_base_forward)
            early_probe_addr_o = ex2_bypass_value_i + id_ex_data_i.imm;
        else if (older_base_valid)
            early_probe_addr_o = older_base + id_ex_data_i.imm;
        else
            early_probe_addr_o = id_ex_early_load_addr_i;
        probe_dependency =
            (ex2_base_match && !ex2_base_forward) ||
            (ex_mem_base_match && !ex_mem_base_forward);
        early_probe_candidate_o = id_ex_valid_i && id_ex_ctrl_i.load &&
                                  (id_ex_early_load_addr_valid_i ||
                                   ex2_base_forward || older_base_valid);
        early_probe_blocked_dependency_o = early_probe_candidate_o &&
                                           probe_dependency;
        early_probe_safe_o = early_probe_candidate_o &&
                             !probe_dependency &&
                             (early_probe_addr_o[31:18] == 14'h2004);
        early_probe_valid_o = early_probe_safe_o;
    end

endmodule
