module ex1_ex2_reg
    import cpu_ex_pkg::*;
(
    input  logic clk,
    input  logic rst,
    input  logic ex2_allowin_i,
    input  logic redirect_i,
    input  logic trap_flush_i,
    input  logic valid_i,

    input  ex1_ex2_data_t data_i,
    input  ex1_ex2_ctrl_t ctrl_i,

    output logic           valid_o,
    output ex1_ex2_data_t  data_o,
    output ex1_ex2_ctrl_t  ctrl_o
);
    (* max_fanout = "32" *) logic ex1_ex2_update_en;
    logic ex1_ex2_flush;

    // EX1/EX2 derives and drives its own register-bank enable locally.
    always_comb begin
        ex1_ex2_update_en = ex2_allowin_i;
        ex1_ex2_flush     = 1'b0;

        if (redirect_i) begin
            ex1_ex2_update_en = 1'b1;
            ex1_ex2_flush     = 1'b1;
        end
        if (trap_flush_i) begin
            ex1_ex2_update_en = 1'b1;
            ex1_ex2_flush     = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            valid_o <= 1'b0;
        end else begin
            if (ex1_ex2_update_en) begin
                data_o <= data_i;
                ctrl_o <= ctrl_i;
            end

            if (ex1_ex2_flush) begin
                valid_o <= 1'b0;
            end else if (ex1_ex2_update_en) begin
                valid_o <= valid_i;
            end
        end
    end

endmodule
