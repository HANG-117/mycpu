import cpu_ex_pkg::*;
import cpu_csr_pkg::*;

module ex2_stage(
    input  logic clk,
    input  logic rst,

    input  ex1_ex2_data_t data_i,
    input  ex1_ex2_ctrl_t ctrl_i,
    input  logic          valid_i,

    // CSR 文件异步读结果；myCPU 顶层负责 CSR bypass
    input  logic [31:0] csr_rdata_i,
    input  logic        csr_illegal_i,

    // 来自 DCache 的只读提前探测，仅对当前 load 的 cache hit 有效。
    input  logic        early_load_hit_i,
    input  logic [31:0] early_load_rdata_i,

    output ex_mem_data_t data_o,
    output ex_mem_ctrl_t ctrl_o,

    // EX2 的结果由 EX/MEM 接收；该 ready 同时是 MUL/DIV DONE 状态的
    // 消费握手，避免结果尚未被寄存就离开 DONE。
    input  logic downstream_allowin_i,
    output logic allowin_o,
    output logic mul_stall_o,
    output logic div_stall_o
);

    logic [31:0] alu_result;

    logic        ex_mispredict;
    logic [31:0] ex_recovery_pc;
    logic        ex_actual_taken;
    logic [31:0] ex_actual_target;

    logic [31:0] mul_result;
    logic [31:0] div_result;
    logic        mul_valid_out;
    logic        div_valid_out;

    logic [31:0] csr_src;
    logic [31:0] csr_wdata;
    logic        csr_write;

    // ============================================================
    // ALU
    //
    // EX1 已经完成 alu_a / alu_b 选择。
    // EX2 只负责计算。
    // ============================================================

    alu u_alu(
        .alu_op     (ctrl_i.alu_op),
        .alu_a      (data_i.alu_a),
        .alu_b      (data_i.alu_b),
        .alu_result (alu_result)
    );


    // ============================================================
    // MUL
    //
    // MUL 输入必须使用 EX1 forwarding 后、EX1/EX2 reg 保存的 rs1/rs2。
    // ============================================================

    logic mul_valid_in;
    logic mul_ready;
    logic mul_busy;

    assign mul_valid_in = valid_i && ctrl_i.mul;
`ifndef SYNTHESIS
always @(posedge clk) begin
    if (!rst && !$test$plusargs("quiet_commit")) begin
        $display(
          "[EX2_ALIVE] pc=%h valid=%b mul=%b",
          data_i.pc,
          valid_i,
          ctrl_i.mul
        );
    end
end
`endif
    mul u_mul(
        .clk         (clk),
        .rst         (rst),
        .valid_i     (mul_valid_in),
        .ready_i     (downstream_allowin_i),
        .rs1_val_i   (data_i.rs1_val),
        .rs2_val_i   (data_i.rs2_val),
        .rs1_signed_i(ctrl_i.mul_rs1_sign),
        .rs2_signed_i(ctrl_i.mul_rs2_sign),
        .sel_high_i  (ctrl_i.mul_sel_hign),
        .valid_o     (mul_valid_out),
        .ready_o     (mul_ready),
        .busy_o      (mul_busy),
        .result_o    (mul_result)
    );

    assign mul_stall_o = !mul_valid_out &&
                         (mul_valid_in || mul_busy);

`ifndef SYNTHESIS
    integer mul_ex2_debug_fd;

    initial begin
        mul_ex2_debug_fd = $fopen("regression/suites/coremark_port/mul_debug.log", "w");
    end

    always @(posedge clk) begin
        if (!rst && (data_i.pc == 32'h8000_09e0) &&
            (mul_valid_in || mul_valid_out)) begin
            $fdisplay(mul_ex2_debug_fd,
                      "[MUL_EX2_DEBUG] pc=%h in=%b out=%b stall=%b rs1_val_i=%h rs2_val_i=%h result=%h",
                      data_i.pc,
                      mul_valid_in,
                      mul_valid_out,
                      mul_stall_o,
                      data_i.rs1_val,
                      data_i.rs2_val,
                      mul_result);
        end
    end
`endif


    // ============================================================
    // DIV
    //
    // DIV 输入同样使用 EX1 forwarding 后的 rs1/rs2。
    // ============================================================

    logic div_valid_in;
    logic div_ready;
    logic div_busy;

    assign div_valid_in = valid_i && ctrl_i.div;

    div u_div(
        .clk        (clk),
        .rst        (rst),
        .valid_i    (div_valid_in),
        .ready_i    (downstream_allowin_i),
        .dividend_i (data_i.rs1_val),
        .divisor_i  (data_i.rs2_val),
        .is_signed_i(ctrl_i.div_signed),
        .is_rem_i   (ctrl_i.div_rem),
        .valid_o    (div_valid_out),
        .ready_o    (div_ready),
        .busy_o     (div_busy),
        .result_o   (div_result)
    );

    assign div_stall_o = !div_valid_out &&
                         (div_valid_in || div_busy);
    assign allowin_o   = downstream_allowin_i && !mul_stall_o && !div_stall_o;


    // ============================================================
    // Branch / Jump check
    //
    // 注意：
    // redirect 仍然不要从这里直接回 PC。
    // mispredict/recovery_pc 进入 EX/MEM，之后由 MEM 侧 redirect。
    // ============================================================

    jump_check u_jump_check(
        .valid_i       (valid_i),
        .data_i        (data_i),
        .ctrl_i        (ctrl_i),
        .mispredict    (ex_mispredict),
        .recovery_pc   (ex_recovery_pc),
        .actual_taken  (ex_actual_taken),
        .actual_target (ex_actual_target)
    );


    // ============================================================
    // CSR write data
    //
    // CSR source 已经在 EX1 用 forwarding 后的 rs1 生成。
    // EX2 不再使用 csr_imm / csr_zimm。
    // ============================================================

    always_comb begin
        csr_src   = data_i.csr_src;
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


    // ============================================================
    // Data output to EX/MEM
    // ============================================================
    assign data_o.local_pht_state  = data_i.local_pht_state;
    assign data_o.global_pht_state = data_i.global_pht_state;
    assign data_o.chooser_state    = data_i.chooser_state;
    assign data_o.local_pht_idx    = data_i.local_pht_idx;
    assign data_o.global_pht_idx   = data_i.global_pht_idx;
    assign data_o.chooser_idx      = data_i.chooser_idx;
    
    assign data_o.pc            = data_i.pc;
    assign data_o.instr         = data_i.instr;
    assign data_o.rd            = data_i.rd;
    assign data_o.imm           = data_i.imm;

    assign data_o.alu_result    = alu_result;
    assign data_o.rs2_val       = data_i.rs2_val;
    assign data_o.rs1_val       = data_i.rs1_val;
    assign data_o.load_hit_early   = valid_i && ctrl_i.load && early_load_hit_i;
    assign data_o.load_rdata_early = early_load_rdata_i;
    assign data_o.pc_plus4      = data_i.pc_plus4;

    assign data_o.actual_taken  = ex_actual_taken;
    assign data_o.actual_target = ex_actual_target;

    assign data_o.mispredict    = ex_mispredict;
    assign data_o.recovery_pc   = ex_recovery_pc;

    assign data_o.mul_result    = mul_result;
    assign data_o.div_result    = div_result;
    assign data_o.mul_valid     = mul_valid_out;
    assign data_o.div_valid     = div_valid_out;

    assign data_o.csr_addr      = data_i.csr_addr;
    assign data_o.csr_rdata     = csr_rdata_i;
    assign data_o.csr_wdata     = csr_wdata;


    // ============================================================
    // Ctrl output to EX/MEM
    // ============================================================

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


    // ============================================================
    // Exception output
    //
    // 先保留前级异常。
    // 如果本条是 CSR 且 CSR illegal，则在 EX2 转成非法指令异常。
    // ============================================================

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
