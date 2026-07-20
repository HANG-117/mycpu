import cpu_ex_pkg::*;

module ex_mem_reg(
    input  logic clk,
    input  logic rst,
    input  logic stall_i,
    input  logic flush_i,

    input  logic valid_i,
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

    function automatic ex_mem_data_t bubble_data();
        begin
            bubble_data = '0;
            bubble_data.instr = 32'h0000_0013;
        end
    endfunction

    always_ff @(posedge clk) begin
        if (rst) begin
            data_o                 <= bubble_data();
            ctrl_o                 <= '0;
            shadow_ex_mem_rd       <= 5'd0;
            shadow_ex_mem_rd_valid <= 1'b0;
            valid_o                <= 1'b0;
        end else if (flush_i) begin
            data_o                 <= bubble_data();
            ctrl_o                 <= '0;
            shadow_ex_mem_rd       <= 5'd0;
            shadow_ex_mem_rd_valid <= 1'b0;
            valid_o                <= 1'b0;
        end else if (!stall_i) begin
            data_o                 <= data_i;
            ctrl_o                 <= ctrl_i;
            shadow_ex_mem_rd       <= data_i.rd;
            shadow_ex_mem_rd_valid <= ctrl_i.rd_valid;
            valid_o                <= valid_i;
        end
    end

    assign shadow_ex_mem_rd_o = shadow_ex_mem_rd;
    assign shadow_ex_mem_rd_valid_o = shadow_ex_mem_rd_valid;

endmodule
