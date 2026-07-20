module if_id_reg import cpu_if_pkg::*;(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,
    input  logic        flush_i,
    input  if_id_data_t if_data_i,
    input  logic        if_pred_taken_i,
    output logic        if_id_valid_o,
    output if_id_data_t if_id_data_o,
    output logic        if_pred_taken_o
);

    function automatic if_id_data_t bubble_data();
        begin
            bubble_data = '0;
            bubble_data.instr = 32'h0000_0013;
        end
    endfunction

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            if_id_data_o    <= bubble_data();
            if_pred_taken_o <= 1'b0;
            if_id_valid_o   <= 1'b0;
        end else if (flush_i) begin
            if_id_data_o    <= bubble_data();
            if_pred_taken_o <= 1'b0;
            if_id_valid_o   <= 1'b0;
        end else if (!stall_i) begin
            if_id_data_o    <= if_data_i;
            if_pred_taken_o <= if_pred_taken_i;
            if_id_valid_o   <= 1'b1;
        end
    end

endmodule
