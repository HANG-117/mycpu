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
    always_ff @(posedge clk) begin
        if(rst) begin
            valid_o <= 1'b0;
        end else begin
            // ------------------------------------------------
            // 路径 A：数据包和控制包，只受 stall 管控无脑流
            // ------------------------------------------------
            if(!stall_i) begin 
                id_ex_data_o <= id_data_i;
                id_ex_ctrl_o <= id_ctrl_i;
            end
            
            // ------------------------------------------------
            // 路径 B：Valid 标签，flush 一票否决撕掉标签
            // ------------------------------------------------
            if(flush_i) begin
                valid_o <= 1'b0;
            end else if(!stall_i) begin
                valid_o <= valid_i;
            end
        end
    end

endmodule