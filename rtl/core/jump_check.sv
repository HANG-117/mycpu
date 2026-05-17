import cpu_id_pkg::*;
module jump_check(
    input valid_i,
    input id_ex_data_t data_i,
    input id_ex_ctrl_t ctrl_i,
    input [31:0]rs1_val_i,
    input [31:0]rs2_val_i,
    output mispredict,
    output logic [31:0] recovery_pc,
    output logic        actual_taken,
    output logic [31:0] actual_target
);
    logic codition_met;
    always_comb begin
        case(ctrl_i.br_type)
            3'b000: codition_met = (rs1_val_i == rs2_val_i);
            3'b001: codition_met = (rs1_val_i != rs2_val_i);
            3'b100: codition_met = ($signed(rs1_val_i) < $signed(rs2_val_i));
            3'b101: codition_met = ($signed(rs1_val_i) >= $signed(rs2_val_i));
            3'b110: codition_met = (rs1_val_i < rs2_val_i);
            3'b111: codition_met = (rs1_val_i >= rs2_val_i);
            default: codition_met = 1'b0;
        endcase 
    end
    assign actual_taken = valid_i && ((ctrl_i.branch & codition_met) | ctrl_i.jump);
    assign actual_target = (ctrl_i.jump & ctrl_i.jump_base_rs1) ? 
                            ((rs1_val_i + data_i.imm)& ~32'h1)  : data_i.branch_target;
    wire   target_is_matched = (actual_target == data_i.pred_target);
    assign mispredict = valid_i && (ctrl_i.branch || ctrl_i.jump) && 
                       ( (actual_taken != ctrl_i.pred_taken) || 
                         (actual_taken && !target_is_matched) );
    wire [31:0] real_target_pc = (ctrl_i.jump & ctrl_i.jump_base_rs1) ? actual_target : data_i.branch_target;
    assign recovery_pc = actual_taken ? real_target_pc : data_i.pc_plus4;


endmodule