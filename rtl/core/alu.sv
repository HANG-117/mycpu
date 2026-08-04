`include "core_defs.sv"

module alu(
    input  logic [3:0]  alu_op,
    input  logic [31:0] alu_a,
    input  logic [31:0] alu_b,
    output logic [31:0] alu_result,

    // Direct result channels for the EX2 -> EX1 zero-bubble bypass.  The
    // architectural result below still uses the generic operation mux, but
    // adjacent consumers select one of these channels with registered
    // fwd_kind instead of traversing that mux first.
    output logic [31:0] addsub_result,
    output logic [31:0] compare_result,
    output logic [31:0] logic_result,
    output logic [31:0] shift_result
);

    // ADD and SUB encodings differ in alu_op[3].  Expressing both through one
    // carry chain avoids a decoder in front of the fast arithmetic channel.
    always_comb begin
        addsub_result = alu_a + (alu_b ^ {32{alu_op[3]}}) + alu_op[3];
    end

    always_comb begin
        unique case (alu_op)
            `ALU_SLT:  compare_result =
                              ($signed(alu_a) < $signed(alu_b)) ? 32'd1 : 32'd0;
            `ALU_SLTU: compare_result = (alu_a < alu_b) ? 32'd1 : 32'd0;
            default:   compare_result = 32'd0;
        endcase
    end

    always_comb begin
        unique case (alu_op)
            `ALU_AND: logic_result = alu_a & alu_b;
            `ALU_OR:  logic_result = alu_a | alu_b;
            `ALU_XOR: logic_result = alu_a ^ alu_b;
            default:  logic_result = 32'd0;
        endcase
    end

    always_comb begin
        unique case (alu_op)
            `ALU_SLL: shift_result = alu_a << alu_b[4:0];
            `ALU_SRL: shift_result = alu_a >> alu_b[4:0];
            `ALU_SRA: shift_result = $signed(alu_a) >>> alu_b[4:0];
            default:  shift_result = 32'd0;
        endcase
    end

    // Generic architectural result.  It remains available for EX/MEM, while
    // the timing-critical adjacent bypass uses the direct channels above.
    always_comb begin
        unique case (alu_op)
            `ALU_ADD,
            `ALU_SUB:  alu_result = addsub_result;
            `ALU_SLT,
            `ALU_SLTU: alu_result = compare_result;
            `ALU_AND,
            `ALU_OR,
            `ALU_XOR:  alu_result = logic_result;
            `ALU_SLL,
            `ALU_SRL,
            `ALU_SRA:  alu_result = shift_result;
            `ALU_LUI:  alu_result = alu_b;
            default:   alu_result = 32'd0;
        endcase
    end

endmodule
