`include "../global/core_defs.sv"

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
            // --- �������� ---
            `ALU_ADD: alu_result = alu_a + alu_b;
            `ALU_SUB: alu_result = alu_a - alu_b;

            // --- �߼����� ---
            `ALU_AND: alu_result = alu_a & alu_b;
            `ALU_OR : alu_result = alu_a | alu_b;
            `ALU_XOR: alu_result = alu_a ^ alu_b;

            // --- ��λ���� ---
            // �߼����� (SLL/SLLI)
            `ALU_SLL: alu_result = alu_a << alu_b[4:0];
            // �߼����� (SRL/SRLI)
            `ALU_SRL: alu_result = alu_a >> alu_b[4:0];
            // �������� (SRA/SRAI)���豣�ַ���λ��ʹ�� $signed ǿ��ת��
            `ALU_SRA: alu_result = $signed(alu_a) >>> alu_b[4:0];

            // --- �Ƚ����� ---
            // �޷��űȽ� (SLTU/SLTIU)
            `ALU_SLTU: alu_result = (alu_a < alu_b) ? 32'd1 : 32'd0;
            // �з��űȽ� (SLT/SLTI)
            `ALU_SLT: alu_result = ($signed(alu_a) < $signed(alu_b)) ? 32'd1 : 32'd0;

            // --- ���⴦�� (LUI) ---
            // LUI ʵ�����ǰ�������ֱ�Ӹ��� rd�����Ը��� ALU �� alu_b ֱ�����
            `ALU_LUI: alu_result = alu_b;

            default: alu_result = 32'b0;
        endcase
    end

endmodule
