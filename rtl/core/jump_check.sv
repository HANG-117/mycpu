import cpu_ex_pkg::*;

module jump_check(
    input  logic          valid_i,
    input  ex1_ex2_data_t data_i,
    input  ex1_ex2_ctrl_t ctrl_i,

    output logic          mispredict,
    output logic [31:0]   recovery_pc,
    output logic          actual_taken,
    output logic [31:0]   actual_target
);

    logic condition_met;

    always_comb begin
        unique case (ctrl_i.br_type)
            3'b000: condition_met = (data_i.rs1_val == data_i.rs2_val);                         // BEQ
            3'b001: condition_met = (data_i.rs1_val != data_i.rs2_val);                         // BNE
            3'b100: condition_met = ($signed(data_i.rs1_val) <  $signed(data_i.rs2_val));        // BLT
            3'b101: condition_met = ($signed(data_i.rs1_val) >= $signed(data_i.rs2_val));        // BGE
            3'b110: condition_met = (data_i.rs1_val <  data_i.rs2_val);                         // BLTU
            3'b111: condition_met = (data_i.rs1_val >= data_i.rs2_val);                         // BGEU
            default: condition_met = 1'b0;
        endcase
    end

    assign actual_taken =
        valid_i &&
        ((ctrl_i.branch && condition_met) || ctrl_i.jump);

    // JALR: target = (rs1 + imm) & ~1
    // JAL / branch: target = branch_target
    assign actual_target =
        (ctrl_i.jump && ctrl_i.jump_base_rs1) ?
        ((data_i.rs1_val + data_i.imm) & 32'hffff_fffe) :
        data_i.branch_target;

    wire target_is_matched = (actual_target == data_i.pred_target);

    assign mispredict =
        valid_i &&
        (ctrl_i.branch || ctrl_i.jump) &&
        (
            (actual_taken != ctrl_i.pred_taken) ||
            (actual_taken && !target_is_matched)
        );

    assign recovery_pc =
        actual_taken ? actual_target : data_i.pc_plus4;

endmodule