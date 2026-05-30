module ex1_ex2_reg
    import cpu_ex_pkg::*;
(
    input  logic clk,
    input  logic rst,
    input  logic stall_i,
    input  logic flush_i,
    input  logic valid_i,

    input  ex1_ex2_data_t data_i,
    input  ex1_ex2_ctrl_t ctrl_i,

    output logic           valid_o,
    output ex1_ex2_data_t  data_o,
    output ex1_ex2_ctrl_t  ctrl_o
);

    always_ff @(posedge clk) begin
        if (rst) begin
            valid_o <= 1'b0;
        end else begin
            if (!stall_i) begin
                data_o <= data_i;
                ctrl_o <= ctrl_i;
            end

            if (flush_i) begin
                valid_o <= 1'b0;
            end else if (!stall_i) begin
                valid_o <= valid_i;
            end
        end
    end

endmodule