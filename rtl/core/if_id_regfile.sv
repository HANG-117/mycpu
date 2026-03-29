module if_id_reg(
    input clk,
    input rst,
    input stall_i,           
    input flush_i,
    
    input [31:0] if_pc_i,
    output logic [31:0] if_id_pc_o,

    input [31:0] if_instr_i,
    output logic [31:0] if_id_instr_o



);
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            if_id_pc_o <= 32'h8000_0000;
            if_id_instr_o <= 32'h0000_0000;
        end else if (flush_i) begin
            if_id_pc_o <= 32'h0000_0000;
            if_id_instr_o <= 32'h0000_0013;
        end else if (!stall_i) begin
            if_id_pc_o <= if_pc_i;
            if_id_instr_o <= if_instr_i;
        end
    end

endmodule
