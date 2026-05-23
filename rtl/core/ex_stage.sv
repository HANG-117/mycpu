import cpu_id_pkg::*;
import cpu_ex_pkg::*;
import cpu_csr_pkg::*;
import cpu_ctrl_pkg::*;

module ex_stage(
    input clk,
    input rst,

    input id_ex_data_t data_i,
    input id_ex_ctrl_t ctrl_i,
    input valid_i,

    input logic [31:0] ex_rs1_val_i,
    input logic [31:0] ex_rs2_val_i,

    input fwd_ctrl_t    fwd_ctrl_i,
    input ex_mem_data_t fwd_ex_mem_data_i,
    input ex_mem_ctrl_t fwd_ex_mem_ctrl_i,
    input logic [31:0]  wb_wdata_i,

    // CSR 文件异步读结果；myCPU 顶层会做 CSR bypass
    input logic [31:0] csr_rdata_i,
    input logic        csr_illegal_i,

    output ex_mem_data_t data_o,
    output ex_mem_ctrl_t ctrl_o,

    input  logic ready_i,
    output logic mul_stall_o,
    output logic div_stall_o
);
    logic [31:0] ex_rs1_val;
    logic [31:0] ex_rs2_val;
    logic [31:0] ex_mem_forward_val;

    logic [31:0] ex_alu_rs1_o, ex_alu_rs2_o;
    logic        ex_mispredict;
    logic [31:0] ex_recovery_pc;

    always_comb begin
        unique case (fwd_ex_mem_ctrl_i.wb_sel)
            3'b000:  ex_mem_forward_val = fwd_ex_mem_data_i.alu_result;
            3'b010:  ex_mem_forward_val = fwd_ex_mem_data_i.pc_plus4;
            3'b011:  ex_mem_forward_val = fwd_ex_mem_data_i.mul_result;
            3'b100:  ex_mem_forward_val = fwd_ex_mem_data_i.div_result;
            3'b101:  ex_mem_forward_val = fwd_ex_mem_data_i.csr_rdata;
            default: ex_mem_forward_val = fwd_ex_mem_data_i.alu_result;
        endcase
    end

    always_comb begin
        ex_rs1_val = ex_rs1_val_i;
        ex_rs2_val = ex_rs2_val_i;

        unique case (fwd_ctrl_i.ForwardA)
            2'b10:   ex_rs1_val = ex_mem_forward_val;
            2'b01:   ex_rs1_val = wb_wdata_i;
            default: ex_rs1_val = ex_rs1_val_i;
        endcase

        unique case (fwd_ctrl_i.ForwardB)
            2'b10:   ex_rs2_val = ex_mem_forward_val;
            2'b01:   ex_rs2_val = wb_wdata_i;
            default: ex_rs2_val = ex_rs2_val_i;
        endcase
    end

    always_comb begin
        case (ctrl_i.alu_rs1_sel)
            1'b0: ex_alu_rs1_o = ex_rs1_val;
            1'b1: ex_alu_rs1_o = data_i.pc;
            default: ex_alu_rs1_o = 32'b0;
        endcase

        case (ctrl_i.alu_rs2_sel)
            1'b0: ex_alu_rs2_o = ex_rs2_val;
            1'b1: ex_alu_rs2_o = data_i.imm;
            default: ex_alu_rs2_o = 32'b0;
        endcase
    end

    alu u_alu(
        .alu_op     (ctrl_i.alu_op),
        .alu_a      (ex_alu_rs1_o),
        .alu_b      (ex_alu_rs2_o),
        .alu_result (data_o.alu_result)
    );

    logic mul_valid_in;
    logic mul_ready;
    logic mul_valid_out;

    assign mul_valid_in = valid_i && ctrl_i.mul;

    mul u_mul(
        .clk(clk),
        .rst(rst),
        .valid_i(mul_valid_in),
        .ready_i(ready_i),
        .rs1_val_i(ex_rs1_val),
        .rs2_val_i(ex_rs2_val),
        .rs1_signed_i(ctrl_i.mul_rs1_sign),
        .rs2_signed_i(ctrl_i.mul_rs2_sign),
        .sel_high_i(ctrl_i.mul_sel_hign),
        .valid_o(mul_valid_out),
        .ready_o(mul_ready),
        .result_o(data_o.mul_result)
    );

    assign data_o.mul_valid = mul_valid_out;
    assign mul_stall_o = mul_valid_in && !mul_valid_out;

    logic div_valid_in;
    logic div_ready;
    logic div_valid_out;

    assign div_valid_in = valid_i && ctrl_i.div;

    div u_div(
        .clk(clk),
        .rst(rst),
        .valid_i(div_valid_in),
        .ready_i(ready_i),
        .dividend_i(ex_rs1_val),
        .divisor_i(ex_rs2_val),
        .is_signed_i(ctrl_i.div_signed),
        .is_rem_i(ctrl_i.div_rem),
        .valid_o(div_valid_out),
        .ready_o(div_ready),
        .result_o(data_o.div_result)
    );

    assign data_o.div_valid = div_valid_out;
    assign div_stall_o = div_valid_in && !div_valid_out;

    jump_check u_jump_check(
        .valid_i       (valid_i),
        .data_i        (data_i),
        .ctrl_i        (ctrl_i),
        .rs1_val_i     (ex_alu_rs1_o),
        .rs2_val_i     (ex_alu_rs2_o),
        .mispredict    (ex_mispredict),
        .recovery_pc   (ex_recovery_pc),
        .actual_taken  (data_o.actual_taken),
        .actual_target (data_o.actual_target)
    );

    assign data_o.mispredict  = ex_mispredict;
    assign data_o.recovery_pc = ex_recovery_pc;

    logic [31:0] csr_src;
    logic [31:0] csr_wdata;
    logic        csr_write;

    always_comb begin
        csr_src = ctrl_i.csr_imm ? {27'b0, data_i.csr_zimm} : ex_rs1_val;
        csr_wdata = csr_rdata_i;
        csr_write = 1'b0;

        if (valid_i && ctrl_i.csr && !csr_illegal_i && !ctrl_i.exc_valid) begin
            unique case (ctrl_i.csr_op)
                CSR_OP_RW,
                CSR_OP_RWI: begin
                    csr_wdata = csr_src;
                    csr_write = 1'b1;
                end

                CSR_OP_RS,
                CSR_OP_RSI: begin
                    csr_wdata = csr_rdata_i | csr_src;
                    csr_write = (csr_src != 32'b0);
                end

                CSR_OP_RC,
                CSR_OP_RCI: begin
                    csr_wdata = csr_rdata_i & ~csr_src;
                    csr_write = (csr_src != 32'b0);
                end

                default: begin
                    csr_wdata = csr_rdata_i;
                    csr_write = 1'b0;
                end
            endcase
        end
    end

    assign data_o.pc        = data_i.pc;
    assign data_o.instr     = data_i.instr;
    assign data_o.rd        = data_i.rd;
    assign data_o.imm       = data_i.imm;
    assign data_o.rs2_val   = ex_rs2_val;
    assign data_o.rs1_val   = ex_rs1_val;
    assign data_o.pc_plus4  = data_i.pc_plus4;

    assign data_o.csr_addr  = data_i.csr_addr;
    assign data_o.csr_rdata = csr_rdata_i;
    assign data_o.csr_wdata = csr_wdata;

    assign ctrl_o.exec          = ctrl_i.exec;
    assign ctrl_o.load          = ctrl_i.load;
    assign ctrl_o.store         = ctrl_i.store;
    assign ctrl_o.branch        = ctrl_i.branch;
    assign ctrl_o.rd_valid      = ctrl_i.rd_valid;
    assign ctrl_o.jump          = ctrl_i.jump;
    assign ctrl_o.jump_base_rs1 = ctrl_i.jump_base_rs1;
    assign ctrl_o.mem_unsigned  = ctrl_i.mem_unsigned;
    assign ctrl_o.mem_size      = ctrl_i.mem_size;
    assign ctrl_o.br_type       = ctrl_i.br_type;
    assign ctrl_o.alu_op        = ctrl_i.alu_op;
    assign ctrl_o.wb_sel        = ctrl_i.wb_sel;
    assign ctrl_o.mul           = ctrl_i.mul;
    assign ctrl_o.div           = ctrl_i.div;

    assign ctrl_o.csr           = ctrl_i.csr;
    assign ctrl_o.csr_write     = csr_write;

    assign ctrl_o.sys_ecall     = ctrl_i.sys_ecall;
    assign ctrl_o.sys_ebreak    = ctrl_i.sys_ebreak;
    assign ctrl_o.sys_mret      = ctrl_i.sys_mret;
    assign ctrl_o.sys_wfi       = ctrl_i.sys_wfi;

    always_comb begin
        ctrl_o.exc_valid = ctrl_i.exc_valid;
        ctrl_o.exc_cause = ctrl_i.exc_cause;
        ctrl_o.exc_tval  = ctrl_i.exc_tval;

        if (!ctrl_i.exc_valid && valid_i && ctrl_i.csr && csr_illegal_i) begin
            ctrl_o.exc_valid = 1'b1;
            ctrl_o.exc_cause = CAUSE_ILLEGAL_INSN;
            ctrl_o.exc_tval  = data_i.instr;
        end
    end

endmodule
