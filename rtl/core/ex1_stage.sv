import cpu_id_pkg::*;
import cpu_ex_pkg::*;

module ex1_stage(
    input  id_ex_data_t data_i,
    input  id_ex_ctrl_t ctrl_i,

    input  ex_mem_data_t fwd_ex2_data_i,
    input  ex_mem_ctrl_t fwd_ex2_ctrl_i,
    input  logic         fwd_ex2_valid_i,
    input  ex_mem_data_t fwd_ex_mem_data_i,
    input  ex_mem_ctrl_t fwd_ex_mem_ctrl_i,
    input  logic         fwd_ex_mem_valid_i,

    // 当前 MEM 阶段 load 的返回数据。仅在 response 已有效时由顶层置 valid，
    // 用来消除 load 位于 EX1/EX2 时原本必须插入的第二个 RAW bubble。
    input  logic         fwd_mem_load_valid_i,
    input  logic [4:0]   fwd_mem_load_rd_i,
    input  logic [31:0]  fwd_mem_load_addr_i,
    input  logic [31:0]  fwd_mem_load_dram_rdata_i,
    input  logic [31:0]  fwd_mem_load_mmio_rdata_i,
    input  logic [1:0]   fwd_mem_load_size_i,
    input  logic         fwd_mem_load_unsigned_i,
    input  logic [4:0]   fwd_mem_wb_rd_i,
    input  logic         fwd_mem_wb_rd_valid_i,
    input  logic         fwd_mem_wb_valid_i,
    input  logic [31:0]  wb_wdata_i,

    // EX1 没有内部多周期资源，能否接收新指令完全由 EX2 的握手决定。
    input  logic         ex2_allowin_i,
    output logic         allowin_o,

    output ex1_ex2_data_t data_o,
    output ex1_ex2_ctrl_t ctrl_o
);

    logic [31:0] ex_rs1_val;
    logic [31:0] ex_rs2_val;
    logic [31:0] ex2_forward_val;
    logic [31:0] ex_mem_forward_val;
    logic [31:0] mem_load_forward_val;

    logic [31:0] alu_a;
    logic [31:0] alu_b;

    assign allowin_o = ex2_allowin_i;

    // ============================================================
    // EX1 直接观察其后面的 EX2、EX/MEM、MEM/WB 寄存器。
    // 前递选择不再经过集中式 control/hazard_forward_unit。
    // ============================================================

    always_comb begin
        unique case (fwd_ex2_ctrl_i.wb_sel)
            3'b000:  ex2_forward_val = fwd_ex2_data_i.alu_result;
            3'b010:  ex2_forward_val = fwd_ex2_data_i.pc_plus4;
            default: ex2_forward_val = fwd_ex2_data_i.alu_result;
        endcase
    end

    // 与 WBU 的 load 写回格式保持一致；不能直接前递原始 32-bit memory word，
    // 否则 LB/LBU/LH/LHU 会得到错误的字节/半字和符号扩展结果。
    always_comb begin
        logic [31:0] selected_word;
        logic [7:0]  selected_byte;
        logic [15:0] selected_half;
        logic        dram_hit;

        dram_hit = (fwd_mem_load_addr_i >= 32'h8010_0000) &&
                   (fwd_mem_load_addr_i <  32'h8014_0000);
        selected_word = dram_hit ? fwd_mem_load_dram_rdata_i :
                                   fwd_mem_load_mmio_rdata_i;
        unique case (fwd_mem_load_addr_i[1:0])
            2'd0: selected_byte = selected_word[7:0];
            2'd1: selected_byte = selected_word[15:8];
            2'd2: selected_byte = selected_word[23:16];
            default: selected_byte = selected_word[31:24];
        endcase
        selected_half = fwd_mem_load_addr_i[1] ? selected_word[31:16] :
                                                  selected_word[15:0];

        unique case (fwd_mem_load_size_i)
            2'b00: mem_load_forward_val = fwd_mem_load_unsigned_i
                                          ? {24'b0, selected_byte}
                                          : {{24{selected_byte[7]}}, selected_byte};
            2'b01: mem_load_forward_val = fwd_mem_load_unsigned_i
                                          ? {16'b0, selected_half}
                                          : {{16{selected_half[15]}}, selected_half};
            default: mem_load_forward_val = selected_word;
        endcase
    end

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

    // ============================================================
    // 距离最近的可用生产者优先。Load/MUL/DIV/CSR 在结果尚未可用的
    // 阶段不参与前递；ID 阶段会为这种 RAW 关系插入 bubble。
    // ============================================================

    always_comb begin
        ex_rs1_val = data_i.rs1_val;
        ex_rs2_val = data_i.rs2_val;

        if (fwd_ex2_valid_i && fwd_ex2_ctrl_i.rd_valid &&
            !fwd_ex2_ctrl_i.load && !fwd_ex2_ctrl_i.mul &&
            !fwd_ex2_ctrl_i.div && !fwd_ex2_ctrl_i.csr &&
            (fwd_ex2_data_i.rd != 5'd0) &&
            (fwd_ex2_data_i.rd == data_i.rs1))
            ex_rs1_val = ex2_forward_val;
        else if (fwd_mem_load_valid_i && (fwd_mem_load_rd_i != 5'd0) &&
                 (fwd_mem_load_rd_i == data_i.rs1))
            ex_rs1_val = mem_load_forward_val;
        else if (fwd_ex_mem_valid_i && fwd_ex_mem_ctrl_i.rd_valid &&
                 !fwd_ex_mem_ctrl_i.load &&
                 (fwd_ex_mem_data_i.rd != 5'd0) &&
                 (fwd_ex_mem_data_i.rd == data_i.rs1))
            ex_rs1_val = ex_mem_forward_val;
        else if (fwd_mem_wb_valid_i && fwd_mem_wb_rd_valid_i &&
                 (fwd_mem_wb_rd_i != 5'd0) &&
                 (fwd_mem_wb_rd_i == data_i.rs1))
            ex_rs1_val = wb_wdata_i;

        if (fwd_ex2_valid_i && fwd_ex2_ctrl_i.rd_valid &&
            !fwd_ex2_ctrl_i.load && !fwd_ex2_ctrl_i.mul &&
            !fwd_ex2_ctrl_i.div && !fwd_ex2_ctrl_i.csr &&
            (fwd_ex2_data_i.rd != 5'd0) &&
            (fwd_ex2_data_i.rd == data_i.rs2))
            ex_rs2_val = ex2_forward_val;
        else if (fwd_mem_load_valid_i && (fwd_mem_load_rd_i != 5'd0) &&
                 (fwd_mem_load_rd_i == data_i.rs2))
            ex_rs2_val = mem_load_forward_val;
        else if (fwd_ex_mem_valid_i && fwd_ex_mem_ctrl_i.rd_valid &&
                 !fwd_ex_mem_ctrl_i.load &&
                 (fwd_ex_mem_data_i.rd != 5'd0) &&
                 (fwd_ex_mem_data_i.rd == data_i.rs2))
            ex_rs2_val = ex_mem_forward_val;
        else if (fwd_mem_wb_valid_i && fwd_mem_wb_rd_valid_i &&
                 (fwd_mem_wb_rd_i != 5'd0) &&
                 (fwd_mem_wb_rd_i == data_i.rs2))
            ex_rs2_val = wb_wdata_i;
    end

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
    assign data_o.rd            = data_i.rd;
    assign data_o.imm           = data_i.imm;

    // 必须保存 forwarding 后的 rs1/rs2
    assign data_o.rs1_val       = ex_rs1_val;
    assign data_o.rs2_val       = ex_rs2_val;

    // EX2 使用寄存后的 ALU operand
    assign data_o.alu_a         = alu_a;
    assign data_o.alu_b         = alu_b;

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
