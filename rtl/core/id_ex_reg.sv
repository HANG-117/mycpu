module id_ex_reg import cpu_id_pkg::*;(
    input logic clk,
    input logic rst,
    input logic stall_i,
    input logic flush_i,
    input logic valid_i,

    input id_ex_data_t id_data_i,
    input id_ex_ctrl_t id_ctrl_i,

    // WB 写回监听。
    // 当 ID/EX 被 hold 时，用于刷新已经锁存但尚未消费的源操作数。
    input logic        wb_refresh_valid_i,
    input logic [4:0]  wb_refresh_rd_i,
    input logic [31:0] wb_refresh_data_i,

    output logic valid_o,
    output id_ex_data_t id_ex_data_o,
    output id_ex_ctrl_t id_ex_ctrl_o
);

    logic wb_hits_rs1;
    logic wb_hits_rs2;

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
            valid_o <= 1'b0;
        end else begin
            // 正常推进：更新整个 ID/EX payload。
            if (!stall_i) begin
                id_ex_data_o <= id_data_i;
                id_ex_ctrl_o <= id_ctrl_i;
            end else begin
                // ID/EX 被保持时，不能让已经退休的 WB 前递值丢失。
                // 只刷新源操作数，不修改 PC、指令、rd、控制字段等。
                if (wb_hits_rs1) begin
                    id_ex_data_o.rs1_val <= wb_refresh_data_i;
                end

                if (wb_hits_rs2) begin
                    id_ex_data_o.rs2_val <= wb_refresh_data_i;
                end
            end

            // flush 只销毁 valid。
            if (flush_i) begin
                valid_o <= 1'b0;
            end else if (!stall_i) begin
                valid_o <= valid_i;
            end
        end
    end

endmodule