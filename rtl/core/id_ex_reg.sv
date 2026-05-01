module id_ex_reg import cpu_id_pkg::*;(
    input clk,
    input rst,
    input logic stall_i,            // 流水线暂停信号
    input logic flush_i,
    input logic valid_i,

    input id_ex_data_t id_data_i,
    input id_ex_ctrl_t id_ctrl_i,

    output logic valid_o,
    output id_ex_data_t id_ex_data_o,
    output id_ex_ctrl_t id_ex_ctrl_o
);  
    always_ff @(posedge clk)begin
        if(rst) begin
            valid_o <= 1'b0;
            id_ex_ctrl_o <= '0;
            id_ex_data_o <= '0;
            id_ex_data_o.instr <= 32'h0000_0013;        
        end
        else if(!stall_i)begin 
            id_ex_data_o <= id_data_i;
            if(flush_i)begin
                valid_o <= 1'b0;
                id_ex_ctrl_o <= '0;
            end
            else begin
                valid_o <= valid_i;
                id_ex_ctrl_o <= valid_i ? id_ctrl_i : '0;
            end

        end
    end

endmodule