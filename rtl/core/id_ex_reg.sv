module id_ex_reg import cpu_id_pkg::*;(
    input clk,
    input rst,
    input logic ex1_allowin_i,
    input logic redirect_i,
    input logic trap_flush_i,
    input logic valid_i,

    input id_ex_data_t id_data_i,
    input id_ex_ctrl_t id_ctrl_i,

    output logic valid_o,
    output id_ex_data_t id_ex_data_o,
    output id_ex_ctrl_t id_ex_ctrl_o
);
    (* max_fanout = "32" *) logic id_ex_update_en;
    logic id_ex_flush;

    // ID/EX owns this enable. Only raw handshake/redirect causes cross the
    // module boundary; the high-fanout register CE stays local to this bank.
    always_comb begin
        id_ex_update_en = ex1_allowin_i;
        id_ex_flush     = 1'b0;

        if (redirect_i) begin
            id_ex_update_en = 1'b1;
            id_ex_flush     = 1'b1;
        end
        if (trap_flush_i) begin
            id_ex_update_en = 1'b1;
            id_ex_flush     = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if(rst) begin
            valid_o <= 1'b0;
        end else begin
            // ------------------------------------------------
            // 路径 A：数据包和控制包，只受本级 update enable 管控
            // ------------------------------------------------
            if(id_ex_update_en) begin
                id_ex_data_o <= id_data_i;
                id_ex_ctrl_o <= id_ctrl_i;
            end
            
            // ------------------------------------------------
            // 路径 B：Valid 标签，flush 一票否决撕掉标签
            // ------------------------------------------------
            if(id_ex_flush) begin
                valid_o <= 1'b0;
            end else if(id_ex_update_en) begin
                valid_o <= valid_i;
            end
        end
    end

endmodule
