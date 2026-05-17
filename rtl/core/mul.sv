module mul(
    input        clk,          // 单周期下其实不需要时钟，但保留端口适配你的例化
    input        rst,
    input        valid_i,
    input        ready_i,
    input [31:0] rs1_val_i,
    input [31:0] rs2_val_i,
    input        rs1_signed_i,
    input        rs2_signed_i,
    input        sel_high_i,
    output       valid_o,
    output       ready_o,
    output [31:0] result_o
);

    // 操作数符号扩展 (拼接出第 33 位符号位)
    wire [32:0] ext_rs1 = rs1_signed_i ? {rs1_val_i[31], rs1_val_i} : {1'b0, rs1_val_i};
    wire [32:0] ext_rs2 = rs2_signed_i ? {rs2_val_i[31], rs2_val_i} : {1'b0, rs2_val_i};
    wire signed [65:0] mul_result = $signed(ext_rs1) * $signed(ext_rs2);

    // 根据指令截取高 32 位或低 32 位
    assign result_o = sel_high_i ? mul_result[63:32] : mul_result[31:0];

    // 握手信号直接穿透
    assign valid_o = valid_i;
    assign ready_o = 1'b1;     // 单周期瞬间完成，永远准备好，不阻塞流水线

endmodule