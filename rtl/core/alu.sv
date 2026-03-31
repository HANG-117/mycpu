`include "core_defs.sv"

module alu(
    input  wire [3:0]  alu_op,
    input  wire [31:0] alu_a,
    input  wire [31:0] alu_b,
    output reg  [31:0] alu_result,
    output wire        alu_zero
);


assign alu_zero = (alu_result == 32'b0);

    always @(*) begin
        case(alu_op)
            // --- 算术运算 ---
            `ALU_ADD: alu_result = alu_a + alu_b;
            `ALU_SUB: alu_result = alu_a - alu_b;

            // --- 逻辑运算 ---
            `ALU_AND: alu_result = alu_a & alu_b;
            `ALU_OR : alu_result = alu_a | alu_b;
            `ALU_XOR: alu_result = alu_a ^ alu_b;

            // --- 移位运算 ---
            // 逻辑左移 (SLL/SLLI)
            `ALU_SLL: alu_result = alu_a << alu_b[4:0];
            // 逻辑右移 (SRL/SRLI)
            `ALU_SRL: alu_result = alu_a >> alu_b[4:0];
            // 算术右移 (SRA/SRAI)：需保持符号位，使用 $signed 强制转换
            `ALU_SRA: alu_result = $signed(alu_a) >>> alu_b[4:0];

            // --- 比较运算 ---
            // 无符号比较 (SLTU/SLTIU)
            `ALU_SLTU: alu_result = (alu_a < alu_b) ? 32'd1 : 32'd0;
            // 有符号比较 (SLT/SLTI)
            `ALU_SLT: alu_result = ($signed(alu_a) < $signed(alu_b)) ? 32'd1 : 32'd0;

            // --- 特殊处理 (LUI) ---
            // LUI 实际上是把立即数直接给到 rd，可以复用 ALU 把 alu_b 直接输出
            `ALU_LUI: alu_result = alu_b;

            default: alu_result = 32'b0;
        endcase
    end

endmodule
