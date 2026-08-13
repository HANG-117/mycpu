module id_ex_reg import cpu_id_pkg::*;(
    input clk,
    input rst,
    input logic ex1_allowin_i,
    input logic redirect_i,
    input logic trap_flush_i,
    input logic valid_i,
    input logic wb_wen_i,
    input logic [4:0] wb_rd_i,
    input logic [31:0] wb_wdata_i,

    // The L0 load probe uses an address sampled from the ID operands.  If an
    // older producer still owns rs1, that sampled address is stale even when
    // EX1 can later forward the operand.  Capture this fact here so the
    // probe does not carry the rs1 register number through the DCache cone.
    input logic        early_load_dependency_i,

    input id_ex_data_t id_data_i,
    input id_ex_ctrl_t id_ctrl_i,

    output logic valid_o,
    output id_ex_data_t id_ex_data_o,
    output id_ex_ctrl_t id_ex_ctrl_o,
    output logic [31:0] early_load_addr_o,
    output logic        early_load_addr_valid_o
);
    always_ff @(posedge clk) begin
        if(rst) begin
            valid_o <= 1'b0;
            early_load_addr_valid_o <= 1'b0;
        end else begin
            // Standard one-entry ready/valid buffer.  A redirect kills the
            // younger token already resident in this bank; otherwise the bank
            // changes only when its downstream is ready to consume it.
            if (redirect_i || trap_flush_i) begin
                valid_o <= 1'b0;
                early_load_addr_valid_o <= 1'b0;
            end else if (ex1_allowin_i) begin
                valid_o <= valid_i;
            end

            // The payload may be overwritten whenever the bank is ready;
            // valid_o alone says whether that payload is architectural.  Do
            // not fold valid_i into the wide register CE, otherwise the ID
            // hazard cone becomes a high-fanout clock-enable path again.
            if (ex1_allowin_i) begin
                id_ex_data_o <= id_data_i;
                id_ex_ctrl_o <= id_ctrl_i;
                early_load_addr_o <= id_data_i.rs1_val + id_data_i.imm;
                early_load_addr_valid_o <= valid_i &&
                                            !early_load_dependency_i;

                // The register file writes on this same edge, so its
                // asynchronous ID read may still contain the old value.
                if (valid_i && wb_wen_i && (wb_rd_i != 5'd0) &&
                    (wb_rd_i == id_data_i.rs1)) begin
                    id_ex_data_o.rs1_val <= wb_wdata_i;
                    early_load_addr_valid_o <= 1'b0;
                end
                if (valid_i && wb_wen_i && (wb_rd_i != 5'd0) &&
                    (wb_rd_i == id_data_i.rs2))
                    id_ex_data_o.rs2_val <= wb_wdata_i;
            end else if (!ex1_allowin_i && valid_o && wb_wen_i &&
                         (wb_rd_i != 5'd0)) begin
                // Elastic buffering can keep this token resident after its
                // producer has left all forwarding stages.  Refresh captured
                // operands from architectural writeback while it waits.
                if (wb_rd_i == id_ex_data_o.rs1) begin
                    id_ex_data_o.rs1_val <= wb_wdata_i;
                    early_load_addr_valid_o <= 1'b0;
                end
                if (wb_rd_i == id_ex_data_o.rs2)
                    id_ex_data_o.rs2_val <= wb_wdata_i;
            end
        end
    end

endmodule
