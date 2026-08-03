import cpu_id_pkg::*;
import cpu_ex_pkg::*;

module ex1_stage(
    input  logic valid_i,
    input  id_ex_data_t data_i,
    input  id_ex_ctrl_t ctrl_i,

    input  ex_mem_data_t fwd_ex2_data_i,
    input  ex_mem_ctrl_t fwd_ex2_ctrl_i,
    input  logic         fwd_ex2_valid_i,
    input  logic         fwd_ex2_bypass_valid_i,
    input  logic [31:0]  fwd_ex2_bypass_value_i,
    input  ex_mem_data_t fwd_ex_mem_data_i,
    input  ex_mem_ctrl_t fwd_ex_mem_ctrl_i,
    input  logic         fwd_ex_mem_valid_i,
    input  logic         fwd_ex_mem_result_valid_i,
    input  logic         fwd_ex_mem_early_bypass_safe_i,
    input  logic [31:0]  fwd_ex_mem_load_rdata_i,
    input  logic [1:0]   fwd_ex_mem_load_addr_offset_i,

    input  logic [4:0]   fwd_mem_wb_rd_i,
    input  logic         fwd_mem_wb_rd_valid_i,
    input  logic         fwd_mem_wb_valid_i,
    input  cpu_rob_pkg::rob_tag_t fwd_mem_wb_tag_i,
    input  logic [31:0]  wb_wdata_i,

    input  logic         rob_src1_ready_i,
    input  logic [31:0]  rob_src1_value_i,
    input  logic         rob_src2_ready_i,
    input  logic [31:0]  rob_src2_value_i,

    input  logic         early_load_hit_i,
    input  logic [31:0]  early_load_rdata_i,
    input  logic [7:0]   store_epoch_i,
    input  logic [31:0]  early_load_addr_i,
    input  logic         early_load_probe_safe_i,
    input  logic [31:0]  fwd_ex2_lsu_base_i,
    input  logic [31:0]  fwd_ex2_lsu_offset_i,
    input  logic         early_store_valid_i,
    input  logic [31:0]  early_store_addr_i,
    input  logic [31:0]  early_store_wdata_i,
    input  logic [3:0]   early_store_be_i,

    // EX1 没有内部多周期资源，能否接收新指令完全由 EX2 的握手决定。
    input  logic         ex2_allowin_i,
    output logic         allowin_o,
    output logic         result_valid_o,

    output ex1_ex2_data_t data_o,
    output ex1_ex2_ctrl_t ctrl_o
);

    logic [31:0] ex_rs1_val;
    logic [31:0] ex_rs2_val;
    logic [31:0] ex_mem_load_forward_val;
    logic        ex2_load_dependency;
    logic        ex2_load_wait;
    logic        ex_mem_load_dependency;
    logic        ex_mem_load_result_available;
    logic        ex_mem_load_wait;
    logic        rs1_ex2_match;
    logic        rs1_ex_mem_match;
    logic        rs2_ex2_match;
    logic        rs2_ex_mem_match;
    logic        mem_wb_forward_valid;
    logic        rs1_mem_wb_match;
    logic        rs2_mem_wb_match;
    logic        ex_mem_load_resolved_by_mem_wb;
    logic        rs1_result_available;
    logic        rs2_result_available;
    logic        operand_wait;
    logic [31:0] early_load_effective_addr;
    logic [31:0] early_load_forward_data;
    logic        early_load_forward_hit;
    logic        ex_mem_store_same_word;
    logic [31:0] ex2_store_wdata;
    logic [3:0]  ex2_store_be;
    logic        ex2_store_same_word;
    logic [31:0] ex2_store_addr_fast;

    logic [31:0] alu_a;
    logic [31:0] alu_b;
`ifndef SYNTHESIS
    integer mul_debug_fd;

    initial begin
        mul_debug_fd = $fopen("mul_debug.log", "w");
    end
`endif

    // A consumer may enter ID/EX speculatively behind an EX2 load.  Once the
    // load's hit bit is registered in EX/MEM, a hit forwards immediately; a
    // miss holds only this local bank until the load reaches WB.  No DCache
    // combinational signal feeds the front-end ready chain.
    assign rs1_ex2_match = data_i.rs1_producer_valid &&
                           fwd_ex2_valid_i &&
                           (fwd_ex2_data_i.rob_tag ==
                            data_i.rs1_producer_tag);
    assign rs2_ex2_match = data_i.rs2_producer_valid &&
                           fwd_ex2_valid_i &&
                           (fwd_ex2_data_i.rob_tag ==
                            data_i.rs2_producer_tag);
    assign rs1_ex_mem_match = data_i.rs1_producer_valid &&
                              fwd_ex_mem_valid_i &&
                              (fwd_ex_mem_data_i.rob_tag ==
                               data_i.rs1_producer_tag);
    assign rs2_ex_mem_match = data_i.rs2_producer_valid &&
                              fwd_ex_mem_valid_i &&
                              (fwd_ex_mem_data_i.rob_tag ==
                               data_i.rs2_producer_tag);
    assign mem_wb_forward_valid = fwd_mem_wb_valid_i &&
                                  fwd_mem_wb_rd_valid_i &&
                                  (fwd_mem_wb_rd_i != 5'd0);
    assign rs1_mem_wb_match = data_i.rs1_producer_valid &&
                              mem_wb_forward_valid &&
                              (fwd_mem_wb_tag_i ==
                               data_i.rs1_producer_tag);
    assign rs2_mem_wb_match = data_i.rs2_producer_valid &&
                              mem_wb_forward_valid &&
                              (fwd_mem_wb_tag_i ==
                               data_i.rs2_producer_tag);

    assign ex2_load_dependency = valid_i && fwd_ex2_valid_i &&
                                 fwd_ex2_ctrl_i.load &&
                                 fwd_ex2_ctrl_i.rd_valid &&
                                 ((ctrl_i.uses_rs1 && rs1_ex2_match) ||
                                  (ctrl_i.uses_rs2 && rs2_ex2_match));
    assign ex2_load_wait = ex2_load_dependency &&
                           !fwd_ex2_bypass_valid_i;
    assign ex_mem_load_dependency = valid_i && fwd_ex_mem_valid_i &&
                                    fwd_ex_mem_ctrl_i.load &&
                                    fwd_ex_mem_ctrl_i.rd_valid &&
                                    ((ctrl_i.uses_rs1 && rs1_ex_mem_match) ||
                                     (ctrl_i.uses_rs2 && rs2_ex_mem_match));
    assign ex_mem_load_result_available =
                              (fwd_ex_mem_data_i.bypass_valid &&
                               fwd_ex_mem_early_bypass_safe_i) ||
                              (fwd_ex_mem_data_i.is_dram &&
                               fwd_ex_mem_result_valid_i);
    assign ex_mem_load_resolved_by_mem_wb =
                              (ctrl_i.uses_rs1 && rs1_ex_mem_match &&
                               rs1_mem_wb_match) ||
                              (ctrl_i.uses_rs2 && rs2_ex_mem_match &&
                               rs2_mem_wb_match);
    assign ex_mem_load_wait = ex_mem_load_dependency &&
                              !ex_mem_load_result_available &&
                              !ex_mem_load_resolved_by_mem_wb;
    assign rs1_result_available = data_i.rs1_ready ||
                                  (rs1_ex2_match &&
                                   fwd_ex2_bypass_valid_i) ||
                                  (rs1_ex_mem_match &&
                                   ex_mem_load_result_available) ||
                                  rs1_mem_wb_match ||
                                  rob_src1_ready_i;
    assign rs2_result_available = data_i.rs2_ready ||
                                  (rs2_ex2_match &&
                                   fwd_ex2_bypass_valid_i) ||
                                  (rs2_ex_mem_match &&
                                   ex_mem_load_result_available) ||
                                  rs2_mem_wb_match ||
                                  rob_src2_ready_i;
    assign operand_wait =
        (ctrl_i.uses_rs1 && data_i.rs1_producer_valid &&
         !rs1_result_available) ||
        (ctrl_i.uses_rs2 && data_i.rs2_producer_valid &&
         !rs2_result_available);
    assign result_valid_o = valid_i && !ex2_load_wait &&
                            !ex_mem_load_wait && !operand_wait;
    assign allowin_o = !valid_i ||
                       (ex2_allowin_i && !ex2_load_wait &&
                        !ex_mem_load_wait && !operand_wait);

    // ============================================================
    // EX1 直接观察其后面的 EX2、EX/MEM、MEM/WB 寄存器。
    // 前递选择不再经过集中式 control/hazard_forward_unit。
    // ============================================================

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
            selected_half = addr_offset[1] ? raw_word[31:16] : raw_word[15:0];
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

    function automatic logic [31:0] apply_be(
        input logic [31:0] base,
        input logic [31:0] overlay,
        input logic [3:0]  be
    );
        logic [31:0] result;
        begin
            result = base;
            if (be[0]) result[7:0]   = overlay[7:0];
            if (be[1]) result[15:8]  = overlay[15:8];
            if (be[2]) result[23:16] = overlay[23:16];
            if (be[3]) result[31:24] = overlay[31:24];
            return result;
        end
    endfunction

    // With the L0 lookup moved into EX1, stores in EX2 or EX/MEM may not have
    // updated L0 yet.  Overlay their bytes locally, oldest first.  A full-word
    // store is itself a complete forwarding source even on an L0 miss; a
    // partial store requires the untouched bytes from an earlier hit/source.
    // The address is prepared while ID enters ID/EX, rather than after EX1
    // forwarding.  The top level suppresses the probe while rs1 still has an
    // outstanding producer.  This removes both the forwarding mux and address
    // carry chain from the L0 -> EX1/EX2 setup path.
    assign early_load_effective_addr = early_load_addr_i;
    // LOAD/STORE always use rs1 + imm.  Recompute that one operation from the
    // already-registered EX1/EX2 operands instead of routing the generic ALU
    // result (and its operation-select tree) back into EX1.
    assign ex2_store_addr_fast = fwd_ex2_lsu_base_i +
                                 fwd_ex2_lsu_offset_i;
    always_comb begin
        unique case (fwd_ex2_ctrl_i.mem_size)
            2'b00: begin
                ex2_store_be = 4'b0001 << ex2_store_addr_fast[1:0];
                ex2_store_wdata = {4{fwd_ex2_data_i.rs2_val[7:0]}};
            end
            2'b01: begin
                ex2_store_be = 4'b0011 <<
                               {ex2_store_addr_fast[1], 1'b0};
                ex2_store_wdata = {2{fwd_ex2_data_i.rs2_val[15:0]}};
            end
            default: begin
                ex2_store_be = 4'b1111;
                ex2_store_wdata = fwd_ex2_data_i.rs2_val;
            end
        endcase

        ex_mem_store_same_word = early_load_probe_safe_i &&
                                 valid_i && ctrl_i.load &&
                                 early_store_valid_i &&
                                 (early_store_addr_i[17:2] ==
                                  early_load_effective_addr[17:2]);
        ex2_store_same_word = early_load_probe_safe_i &&
                              valid_i && ctrl_i.load &&
                              fwd_ex2_valid_i && fwd_ex2_ctrl_i.store &&
                              !fwd_ex2_ctrl_i.exc_valid &&
                              (ex2_store_addr_fast[17:2] ==
                               early_load_effective_addr[17:2]);
        early_load_forward_hit = early_load_hit_i;
        early_load_forward_data = early_load_rdata_i;
        if (ex_mem_store_same_word &&
            (early_load_forward_hit || early_store_be_i == 4'b1111)) begin
            early_load_forward_hit = 1'b1;
            early_load_forward_data = apply_be(early_load_forward_data,
                                                early_store_wdata_i,
                                                early_store_be_i);
        end
        if (ex2_store_same_word &&
            (early_load_forward_hit || ex2_store_be == 4'b1111)) begin
            early_load_forward_hit = 1'b1;
            early_load_forward_data = apply_be(early_load_forward_data,
                                                ex2_store_wdata,
                                                ex2_store_be);
        end
    end

    // Early hits are already formatted in EX2 and carried in bypass_value.
    // Only an actual late MEM response still needs formatting here.
    assign ex_mem_load_forward_val =
        format_load(fwd_ex_mem_load_rdata_i,
                    fwd_ex_mem_load_addr_offset_i,
                    fwd_ex_mem_ctrl_i.mem_size,
                    fwd_ex_mem_ctrl_i.mem_unsigned);

    // ============================================================
    // 距离最近的可用生产者优先。Load/MUL/DIV/CSR 在结果尚未可用的
    // 阶段不参与前递；ID 阶段会为这种 RAW 关系插入 bubble。
    // ============================================================

    always_comb begin
        ex_rs1_val = data_i.rs1_val;
        ex_rs2_val = data_i.rs2_val;

        if (data_i.rs1_producer_valid && !data_i.rs1_ready) begin
            if (rs1_ex2_match && fwd_ex2_bypass_valid_i)
                ex_rs1_val = fwd_ex2_bypass_value_i;
            else if (rs1_ex_mem_match && fwd_ex_mem_ctrl_i.load &&
                     fwd_ex_mem_data_i.is_dram &&
                     fwd_ex_mem_result_valid_i)
                ex_rs1_val = ex_mem_load_forward_val;
            else if (rs1_ex_mem_match &&
                     fwd_ex_mem_data_i.bypass_valid &&
                     fwd_ex_mem_early_bypass_safe_i)
                ex_rs1_val = fwd_ex_mem_data_i.bypass_value;
            else if (rs1_mem_wb_match)
                ex_rs1_val = wb_wdata_i;
            else if (rob_src1_ready_i)
                ex_rs1_val = rob_src1_value_i;
        end

        if (data_i.rs2_producer_valid && !data_i.rs2_ready) begin
            if (rs2_ex2_match && fwd_ex2_bypass_valid_i)
                ex_rs2_val = fwd_ex2_bypass_value_i;
            else if (rs2_ex_mem_match && fwd_ex_mem_ctrl_i.load &&
                     fwd_ex_mem_data_i.is_dram &&
                     fwd_ex_mem_result_valid_i)
                ex_rs2_val = ex_mem_load_forward_val;
            else if (rs2_ex_mem_match &&
                     fwd_ex_mem_data_i.bypass_valid &&
                     fwd_ex_mem_early_bypass_safe_i)
                ex_rs2_val = fwd_ex_mem_data_i.bypass_value;
            else if (rs2_mem_wb_match)
                ex_rs2_val = wb_wdata_i;
            else if (rob_src2_ready_i)
                ex_rs2_val = rob_src2_value_i;
        end
    end

`ifndef SYNTHESIS
    // Simulation-only observability for the failing CoreMark MUL path.
    // This block has no assignments, so it cannot affect RTL behavior.
    always @(*) begin
        if (ctrl_i.mul) begin
            $fdisplay(mul_debug_fd, "[MUL_DEBUG]");
            $fdisplay(mul_debug_fd, "pc=0x%08h rd=x%0d rs1=x%0d rs2=x%0d raw_rs1=0x%08h raw_rs2=0x%08h fwd_rs1=0x%08h fwd_rs2=0x%08h",
                     data_i.pc, data_i.rd, data_i.rs1, data_i.rs2,
                     data_i.rs1_val, data_i.rs2_val,
                     ex_rs1_val, ex_rs2_val);
            $fdisplay(mul_debug_fd, "fwd_ex2_valid_i=%b fwd_ex_mem_valid_i=%b fwd_mem_wb_valid_i=%b",
                     fwd_ex2_valid_i, fwd_ex_mem_valid_i, fwd_mem_wb_valid_i);
        end
    end

`endif

    // ============================================================
    // ALU operand prepare
    //
    // 这一步在 EX1 完成，EX2 只拿寄存后的 alu_a / alu_b。
    // ============================================================

    always_comb begin
        unique case (ctrl_i.alu_rs1_sel)
            1'b0:    alu_a = ex_rs1_val;
            1'b1:    alu_a = data_i.pc;
            default: alu_a = 32'b0;
        endcase

        unique case (ctrl_i.alu_rs2_sel)
            1'b0:    alu_b = ex_rs2_val;
            1'b1:    alu_b = data_i.imm;
            default: alu_b = 32'b0;
        endcase
    end

`ifndef SYNTHESIS
    // EX1 has no local ALU result; fwd_ex2_data_i.alu_result is the
    // preceding EX2 instruction result visible to this forwarding stage.
    always @(*) begin
        if ((data_i.pc == 32'h8000_09dc) ||
            (data_i.pc == 32'h8000_09e0)) begin
            $fdisplay(mul_debug_fd,
                      "[EX1_PC_DEBUG] pc=0x%08h rd=x%0d alu_result=0x%08h rs1_val=0x%08h rs2_val=0x%08h",
                      data_i.pc,
                      data_i.rd,
                      fwd_ex2_data_i.alu_result,
                      ex_rs1_val,
                      ex_rs2_val);
        end
    end
`endif

    // ============================================================
    // Data package to EX1/EX2 reg
    // ============================================================
    assign data_o.local_pht_state  = data_i.local_pht_state;
    assign data_o.global_pht_state = data_i.global_pht_state;
    assign data_o.chooser_state    = data_i.chooser_state;
    assign data_o.local_pht_idx    = data_i.local_pht_idx;
    assign data_o.global_pht_idx   = data_i.global_pht_idx;
    assign data_o.chooser_idx      = data_i.chooser_idx;
    
    assign data_o.pc            = data_i.pc;
    assign data_o.instr         = data_i.instr;
    assign data_o.rob_tag       = data_i.rob_tag;
    assign data_o.rd            = data_i.rd;
    assign data_o.imm           = data_i.imm;

    // 必须保存 forwarding 后的 rs1/rs2
    assign data_o.rs1_val       = ex_rs1_val;
    assign data_o.rs2_val       = ex_rs2_val;

    // EX2 使用寄存后的 ALU operand
    assign data_o.alu_a         = alu_a;
    assign data_o.alu_b         = alu_b;
    assign data_o.load_hit_early = early_load_probe_safe_i &&
                                   valid_i && ctrl_i.load &&
                                   early_load_forward_hit;
    assign data_o.load_rdata_early = early_load_probe_safe_i
                                   ? early_load_forward_data : 32'd0;
    assign data_o.load_store_epoch = store_epoch_i;


    assign data_o.pc_plus4      = data_i.pc_plus4;
    assign data_o.branch_target = data_i.branch_target;
    assign data_o.pred_target   = data_i.pred_target;

    assign data_o.csr_addr      = data_i.csr_addr;

    // CSR source 必须在 EX1 使用 forwarding 后的 rs1 生成
    assign data_o.csr_src       = ctrl_i.csr_imm ? {27'b0, data_i.csr_zimm} : ex_rs1_val;


    // ============================================================
    // Ctrl package to EX1/EX2 reg
    //
    // alu_rs1_sel / alu_rs2_sel / csr_imm 不再传给 EX2，
    // 因为 EX1 已经用完。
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
    assign ctrl_o.pred_taken    = ctrl_i.pred_taken;

    assign ctrl_o.mul           = ctrl_i.mul;
    assign ctrl_o.mul_rs1_sign  = ctrl_i.mul_rs1_sign;
    assign ctrl_o.mul_rs2_sign  = ctrl_i.mul_rs2_sign;
    assign ctrl_o.mul_sel_hign  = ctrl_i.mul_sel_hign;

    assign ctrl_o.div           = ctrl_i.div;
    assign ctrl_o.div_signed    = ctrl_i.div_signed;
    assign ctrl_o.div_rem       = ctrl_i.div_rem;

    assign ctrl_o.csr           = ctrl_i.csr;
    assign ctrl_o.csr_op        = ctrl_i.csr_op;

    assign ctrl_o.sys_ecall     = ctrl_i.sys_ecall;
    assign ctrl_o.sys_ebreak    = ctrl_i.sys_ebreak;
    assign ctrl_o.sys_mret      = ctrl_i.sys_mret;
    assign ctrl_o.sys_wfi       = ctrl_i.sys_wfi;

    assign ctrl_o.exc_valid     = ctrl_i.exc_valid;
    assign ctrl_o.exc_cause     = ctrl_i.exc_cause;
    assign ctrl_o.exc_tval      = ctrl_i.exc_tval;

endmodule
