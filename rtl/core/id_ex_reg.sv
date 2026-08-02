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
    input logic        rs1_tag_ready_i,
    input logic [31:0] rs1_tag_value_i,
    input logic        rs2_tag_ready_i,
    input logic [31:0] rs2_tag_value_i,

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
                                           (!id_ctrl_i.uses_rs1 ||
                                            id_data_i.rs1_ready);

                // The register file writes on this same edge, so its
                // asynchronous ID read may still contain the old value.
                if (valid_i && !id_data_i.rs1_producer_valid &&
                    wb_wen_i && (wb_rd_i != 5'd0) &&
                    (wb_rd_i == id_data_i.rs1)) begin
                    id_ex_data_o.rs1_val <= wb_wdata_i;
                    // WB data is already the architecturally selected value on
                    // this edge. Recompute the sideband instead of discarding
                    // it and forcing an avoidable main-DCache hit cycle.
                    early_load_addr_o <= wb_wdata_i + id_data_i.imm;
                    early_load_addr_valid_o <= valid_i;
                end
                if (valid_i && !id_data_i.rs2_producer_valid &&
                    wb_wen_i && (wb_rd_i != 5'd0) &&
                    (wb_rd_i == id_data_i.rs2))
                    id_ex_data_o.rs2_val <= wb_wdata_i;
            end else if (!ex1_allowin_i && valid_o) begin
                // A blocked consumer remembers an exact ROB result before the
                // producer can retire and its tag disappears from the live
                // window.  Once captured, *_ready remains sticky.
                if (id_ex_data_o.rs1_producer_valid &&
                    !id_ex_data_o.rs1_ready && rs1_tag_ready_i) begin
                    id_ex_data_o.rs1_val <= rs1_tag_value_i;
                    id_ex_data_o.rs1_ready <= 1'b1;
                    early_load_addr_o <= rs1_tag_value_i +
                                         id_ex_data_o.imm;
                    early_load_addr_valid_o <= 1'b1;
                end
                if (id_ex_data_o.rs2_producer_valid &&
                    !id_ex_data_o.rs2_ready && rs2_tag_ready_i) begin
                    id_ex_data_o.rs2_val <= rs2_tag_value_i;
                    id_ex_data_o.rs2_ready <= 1'b1;
                end

                // Elastic buffering can keep this token resident after its
                // producer has left all forwarding stages.  Refresh captured
                // operands from architectural writeback while it waits.
                if (!id_ex_data_o.rs1_producer_valid && wb_wen_i &&
                    (wb_rd_i != 5'd0) &&
                    (wb_rd_i == id_ex_data_o.rs1)) begin
                    id_ex_data_o.rs1_val <= wb_wdata_i;
                    early_load_addr_o <= wb_wdata_i + id_ex_data_o.imm;
                    early_load_addr_valid_o <= 1'b1;
                end
                if (!id_ex_data_o.rs2_producer_valid && wb_wen_i &&
                    (wb_rd_i != 5'd0) &&
                    (wb_rd_i == id_ex_data_o.rs2))
                    id_ex_data_o.rs2_val <= wb_wdata_i;
            end
        end
    end

endmodule
