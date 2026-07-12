// Redirect 是否发生是唯一需要跨模块传递的信息；哪些流水寄存器要失效
// 属于 control 的 ready/valid 仲裁职责，避免重复维护一份 flush 向量。
module jump_unit (
    input  logic EX_Mispredict_i,
    output logic jump_req_o
);

    assign jump_req_o = EX_Mispredict_i;

endmodule
