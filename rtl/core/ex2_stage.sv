import cpu_ex_pkg::*;
import cpu_csr_pkg::*;

module ex2_stage(
    input  logic clk,
    input  logic rst,
    input  logic flush_i,

    input  ex1_ex2_data_t data_i,
    input  ex1_ex2_ctrl_t ctrl_i,
    input  logic          valid_i,

    // CSR 文件异步读结果；myCPU 顶层负责 CSR bypass
    input  logic [31:0] csr_rdata_i,
    input  logic        csr_illegal_i,

    output ex_mem_data_t data_o,
    output ex_mem_ctrl_t ctrl_o,

    // Minimal adjacent-stage path.  Long-latency M/CSR results enter EX1 only
    // after EX/MEM has registered the general bypass packet, so they do not
    // need to enlarge this zero-bubble ALU/load-use mux.
    output logic        fast_bypass_valid_o,
    output logic [31:0] fast_bypass_value_o,

    // EX2 的结果由 EX/MEM 接收；该 ready 同时是 MUL/DIV DONE 状态的
    // 消费握手，避免结果尚未被寄存就离开 DONE。
    input  logic downstream_allowin_i,
    output logic allowin_o,
    output logic result_valid_o,
    output logic mul_stall_o,
    output logic div_stall_o,
    output logic bitmanip_stall_o
);

    logic [31:0] alu_result;

    logic        ex_mispredict;
    logic [31:0] ex_recovery_pc;
    logic        ex_actual_taken;
    logic [31:0] ex_actual_target;

    logic [31:0] mul_result;
    logic [31:0] div_result;
    logic [31:0] bitmanip_result;
    logic        mul_valid_out;
    logic        div_valid_out;
    logic        bitmanip_valid_out;

    logic [31:0] csr_src;
    logic [31:0] csr_wdata;
    logic        csr_write;
    logic [31:0] formatted_early_load;
    logic [31:0] lsu_addr_fast;

    function automatic logic [31:0] format_load(
        input logic [31:0] raw_word,
        input logic [1:0]  addr_offset,
        input logic [1:0]  mem_size,
        input logic        mem_unsigned
    );
        logic [7:0]  selected_byte;
        logic [15:0] selected_half;
        begin
            unique case (addr_offset)
                2'd0: selected_byte = raw_word[7:0];
                2'd1: selected_byte = raw_word[15:8];
                2'd2: selected_byte = raw_word[23:16];
                default: selected_byte = raw_word[31:24];
            endcase
            selected_half = addr_offset[1] ? raw_word[31:16]
                                           : raw_word[15:0];
            unique case (mem_size)
                2'b00: format_load = mem_unsigned
                                      ? {24'b0, selected_byte}
                                      : {{24{selected_byte[7]}}, selected_byte};
                2'b01: format_load = mem_unsigned
                                      ? {16'b0, selected_half}
                                      : {{16{selected_half[15]}}, selected_half};
                default: format_load = raw_word;
            endcase
        end
    endfunction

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

    // Expose the ADD result before the generic ALU operation-select mux.  This
    // is the only legal address operation for LOAD/STORE and gives both load
    // formatting and the registered region bit a short, dedicated cone.
    assign lsu_addr_fast = data_i.alu_a + data_i.alu_b;
    assign formatted_early_load =
        format_load(data_i.load_rdata_early,
                    lsu_addr_fast[1:0],
                    ctrl_i.mem_size,
                    ctrl_i.mem_unsigned);


    // ============================================================
    // MUL
    //
    // MUL 输入必须使用 EX1 forwarding 后、EX1/EX2 reg 保存的 rs1/rs2。
    // ============================================================

    logic mul_valid_in;
    logic mul_ready;
    logic mul_busy;

    assign mul_valid_in = valid_i && ctrl_i.mul;

    mul u_mul(
        .clk         (clk),
        .rst         (rst),
        .cancel_i    (flush_i),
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
        .cancel_i   (flush_i),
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

    // ============================================================
    // Bitmanip subset
    //
    // The B extension unit is kept out of the single-cycle ALU path.  CLMUL is
    // iterative; the rest are registered one-cycle operations.
    // ============================================================

    logic bitmanip_valid_in;
    logic bitmanip_busy;

    assign bitmanip_valid_in = valid_i && ctrl_i.bitmanip;

    bitmanip u_bitmanip(
        .clk       (clk),
        .rst       (rst),
        .cancel_i  (flush_i),
        .valid_i   (bitmanip_valid_in),
        .ready_i   (downstream_allowin_i),
        .op_i      (ctrl_i.bitmanip_op),
        .rs1_val_i (data_i.rs1_val),
        .rs2_val_i (data_i.rs2_val),
        .valid_o   (bitmanip_valid_out),
        .ready_o   (),
        .busy_o    (bitmanip_busy),
        .result_o  (bitmanip_result)
    );

    assign bitmanip_stall_o = !bitmanip_valid_out &&
                              (bitmanip_valid_in || bitmanip_busy);
    assign result_valid_o = valid_i &&
                            (!ctrl_i.mul || mul_valid_out) &&
                            (!ctrl_i.div || div_valid_out) &&
                            (!ctrl_i.bitmanip || bitmanip_valid_out);
    // The EX1/EX2 token can be replaced when it is empty, or when its result
    // is accepted by the independent EX/MEM buffer.
    assign allowin_o = !valid_i || (result_valid_o && downstream_allowin_i);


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
        csr_wdata = 32'b0;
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
                    csr_wdata = 32'b0;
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

    assign data_o.alu_result    = ctrl_i.bitmanip ? bitmanip_result : alu_result;
    assign data_o.rs2_val       = data_i.rs2_val;
    assign data_o.rs1_val       = data_i.rs1_val;
    assign data_o.load_hit_early   = valid_i && ctrl_i.load && data_i.load_hit_early;
    assign data_o.load_rdata_early = data_i.load_rdata_early;
    assign data_o.is_dram = (lsu_addr_fast[31:18] == 14'h2004);
    assign data_o.addr_offset = lsu_addr_fast[1:0];
    assign data_o.dcache_index = lsu_addr_fast[11:4];
    assign data_o.dcache_tag = lsu_addr_fast[17:12];
    assign data_o.dcache_word = lsu_addr_fast[3:2];
    assign data_o.l0_index = lsu_addr_fast[8:2] ^ lsu_addr_fast[14:8];
    assign data_o.l0_tag = lsu_addr_fast[17:8];
    assign data_o.pc_plus4      = data_i.pc_plus4;

    always_comb begin
        fast_bypass_valid_o = 1'b0;
        fast_bypass_value_o = alu_result;

        if (valid_i && ctrl_i.rd_valid &&
            !ctrl_i.exc_valid && !ctrl_i.mul &&
            !ctrl_i.div && !ctrl_i.csr) begin
            if (ctrl_i.load) begin
                fast_bypass_valid_o = data_i.load_hit_early;
                fast_bypass_value_o = formatted_early_load;
            end else if (ctrl_i.bitmanip) begin
                fast_bypass_valid_o = bitmanip_valid_out;
                fast_bypass_value_o = bitmanip_result;
            end else begin
                fast_bypass_valid_o = 1'b1;
                fast_bypass_value_o = ctrl_i.jump
                                    ? data_i.pc_plus4
                                    : alu_result;
            end
        end
    end

    // Produce a single, architecturally final value for every result that is
    // available in EX2.  The same packet is used directly by the adjacent EX1
    // consumer and is then registered for the following cycle.
    always_comb begin
        data_o.bypass_valid = fast_bypass_valid_o;
        data_o.bypass_value = fast_bypass_value_o;

        if (valid_i && ctrl_i.rd_valid && !ctrl_i.exc_valid) begin
            if (ctrl_i.mul) begin
                data_o.bypass_valid = mul_valid_out;
                data_o.bypass_value = mul_result;
            end else if (ctrl_i.div) begin
                data_o.bypass_valid = div_valid_out;
                data_o.bypass_value = div_result;
            end else if (ctrl_i.bitmanip) begin
                data_o.bypass_valid = bitmanip_valid_out;
                data_o.bypass_value = bitmanip_result;
            end else if (ctrl_i.csr) begin
                data_o.bypass_valid = !csr_illegal_i;
                data_o.bypass_value = csr_rdata_i;
            end
        end
    end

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
