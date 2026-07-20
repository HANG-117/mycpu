module id_ex_reg import cpu_id_pkg::*;(
    input logic clk,
    input logic rst,
    input logic stall_i,
    input logic flush_i,
    input logic valid_i,

    input id_ex_data_t id_data_i,
    input id_ex_ctrl_t id_ctrl_i,

    input logic        wb_refresh_valid_i,
    input logic [4:0]  wb_refresh_rd_i,
    input logic [31:0] wb_refresh_data_i,

    output logic valid_o,
    output id_ex_data_t id_ex_data_o,
    output id_ex_ctrl_t id_ex_ctrl_o
);

    logic wb_hits_rs1;
    logic wb_hits_rs2;

    function automatic id_ex_data_t bubble_data();
        begin
            bubble_data = '0;
            bubble_data.instr = 32'h0000_0013;
        end
    endfunction

    always_comb begin
        wb_hits_rs1 =
            valid_o &&
            wb_refresh_valid_i &&
            (wb_refresh_rd_i != 5'd0) &&
            id_ex_ctrl_o.rs1_used &&
            (wb_refresh_rd_i == id_ex_data_o.rs1);

        wb_hits_rs2 =
            valid_o &&
            wb_refresh_valid_i &&
            (wb_refresh_rd_i != 5'd0) &&
            id_ex_ctrl_o.rs2_used &&
            (wb_refresh_rd_i == id_ex_data_o.rs2);
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            id_ex_data_o <= bubble_data();
            id_ex_ctrl_o <= '0;
            valid_o      <= 1'b0;
        end else if (flush_i) begin
            id_ex_data_o <= bubble_data();
            id_ex_ctrl_o <= '0;
            valid_o      <= 1'b0;
        end else if (!stall_i) begin
            id_ex_data_o <= id_data_i;
            id_ex_ctrl_o <= id_ctrl_i;
            valid_o      <= valid_i;
        end else begin
            if (wb_hits_rs1) begin
                id_ex_data_o.rs1_val <= wb_refresh_data_i;
            end

            if (wb_hits_rs2) begin
                id_ex_data_o.rs2_val <= wb_refresh_data_i;
            end
        end
    end

endmodule
