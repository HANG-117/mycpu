module jump_unit import cpu_ctrl_pkg::*; (
    input logic EX_Mispredict_i,        
    output logic jump_req_o,             // 【新增】告诉顶层：EX级请求纠错跳转
    output flush_ctrl_t jump_flush_o     
);
    always_comb begin
        jump_req_o = EX_Mispredict_i; 

        jump_flush_o.IF_ID_flush = EX_Mispredict_i;
        jump_flush_o.ID_EX_flush = EX_Mispredict_i;
        jump_flush_o.MEM_WB_flush = 1'b0; 
    end
endmodule