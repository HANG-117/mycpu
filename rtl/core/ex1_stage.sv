import cpu_id_pkg::*;
import cpu_ex_pkg::*;
import cpu_ctrl_pkg::*;

module ex1_stage(
    input  id_ex_data_t data_i,
    input  id_ex_ctrl_t ctrl_i,

    input  fwd_ctrl_t    fwd_ctrl_i,
    input  ex_mem_data_t fwd_ex2_data_i,
    input  ex_mem_ctrl_t fwd_ex2_ctrl_i,
    input  ex_mem_data_t fwd_ex_mem_data_i,
    input  ex_mem_ctrl_t fwd_ex_mem_ctrl_i,
    input  logic [31:0]  mem_load_fwd_data_i,
    input  logic [31:0]  wb_wdata_i,

    output ex1_ex2_data_t data_o,
    output ex1_ex2_ctrl_t ctrl_o
);

    logic [31:0] alu_rs1_val;
    logic [31:0] alu_rs2_val;
    logic [31:0] payload_rs1_val;
    logic [31:0] payload_rs2_val;
    logic [31:0] csr_rs1_val;
    logic [31:0] ex2_forward_val;
    logic [31:0] ex_mem_forward_val;
    (* KEEP = "TRUE", DONT_TOUCH = "TRUE" *) logic [31:0] mem_base_val;

    logic [31:0] alu_a;
    logic [31:0] alu_b;
    logic        load_base_forward_free;
    logic        load_base_in_dram_region;
    logic        load_base_far_from_boundary;

    localparam logic [31:18] DRAM_ADDR_HIGH = 14'h2004;
    localparam logic [17:0]  DRAM_BOUNDARY_GUARD = 18'h00800;
    localparam logic [17:0]  DRAM_SAFE_HIGH      = 18'h3f800;

    // ============================================================
    // EX/MEM forward value select
    //
    // 注意：
    // EX/MEM 如果是 load，hazard_forward_unit 已经禁止 ForwardA/B = 2'b10。
    // 所以这里不需要处理 load_result。
    // ============================================================

    always_comb begin
        unique case (fwd_ex2_ctrl_i.wb_sel)
            3'b000:  ex2_forward_val = fwd_ex2_data_i.alu_result;
            3'b010:  ex2_forward_val = fwd_ex2_data_i.pc_plus4;
            default: ex2_forward_val = fwd_ex2_data_i.alu_result;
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

    assign load_base_forward_free =
        (ctrl_i.alu_rs1_sel == 1'b0) &&
        (fwd_ctrl_i.ForwardA == FWD_NONE);
    assign load_base_in_dram_region =
        (data_i.rs1_val[31:18] == DRAM_ADDR_HIGH);
    assign load_base_far_from_boundary =
        (data_i.rs1_val[17:0] >= DRAM_BOUNDARY_GUARD) &&
        (data_i.rs1_val[17:0] <= DRAM_SAFE_HIGH);

    // ============================================================
    // ForwardA / ForwardB mux
    //
    // 00: 原始 ID/EX rs1/rs2
    // 11: EX2 当前组合结果
    // 10: EX/MEM
    // 01: MEM/WB
    // ============================================================

    always_comb begin
        alu_rs1_val     = data_i.rs1_val;
        payload_rs1_val = data_i.rs1_val;
        csr_rs1_val     = data_i.rs1_val;
        unique case (fwd_ctrl_i.ForwardA)
            FWD_EX2:      alu_rs1_val = ex2_forward_val;
            FWD_EX_MEM:   alu_rs1_val = ex_mem_forward_val;
            FWD_MEM_LOAD: alu_rs1_val = mem_load_fwd_data_i;
            FWD_MEM_WB:   alu_rs1_val = wb_wdata_i;
            default:      alu_rs1_val = data_i.rs1_val;
        endcase

        unique case (fwd_ctrl_i.ForwardA)
            FWD_EX2:    payload_rs1_val = ex2_forward_val;
            FWD_EX_MEM: payload_rs1_val = ex_mem_forward_val;
            FWD_MEM_WB: payload_rs1_val = wb_wdata_i;
            default:    payload_rs1_val = data_i.rs1_val;
        endcase

        unique case (fwd_ctrl_i.ForwardA)
            FWD_EX2:    csr_rs1_val = ex2_forward_val;
            FWD_EX_MEM: csr_rs1_val = ex_mem_forward_val;
            FWD_MEM_WB: csr_rs1_val = wb_wdata_i;
            default:    csr_rs1_val = data_i.rs1_val;
        endcase
    end

    always_comb begin
        alu_rs2_val     = data_i.rs2_val;
        payload_rs2_val = data_i.rs2_val;

        unique case (fwd_ctrl_i.ForwardB)
            FWD_EX2:      alu_rs2_val = ex2_forward_val;
            FWD_EX_MEM:   alu_rs2_val = ex_mem_forward_val;
            FWD_MEM_LOAD: alu_rs2_val = mem_load_fwd_data_i;
            FWD_MEM_WB:   alu_rs2_val = wb_wdata_i;
            default:      alu_rs2_val = data_i.rs2_val;
        endcase

        unique case (fwd_ctrl_i.ForwardB)
            FWD_EX2:    payload_rs2_val = ex2_forward_val;
            FWD_EX_MEM: payload_rs2_val = ex_mem_forward_val;
            FWD_MEM_WB: payload_rs2_val = wb_wdata_i;
            default:    payload_rs2_val = data_i.rs2_val;
        endcase
    end

    // Keep the address-base mux independent from the general ALU/payload
    // forwarding trees.  In particular, a MEM load result is never a legal
    // same-cycle base for another memory operation.
    always_comb begin
        unique case (fwd_ctrl_i.ForwardA)
            FWD_EX2:    mem_base_val = ex2_forward_val;
            FWD_EX_MEM: mem_base_val = ex_mem_forward_val;
            FWD_MEM_WB: mem_base_val = wb_wdata_i;
            default:    mem_base_val = data_i.rs1_val;
        endcase
    end

    // ============================================================
    // ALU operand prepare
    //
    // 这一步在 EX1 完成，EX2 只拿寄存后的 alu_a / alu_b。
    // ============================================================

    always_comb begin
        unique case (ctrl_i.alu_rs1_sel)
            1'b0:    alu_a = alu_rs1_val;
            1'b1:    alu_a = data_i.pc;
            default: alu_a = 32'b0;
        endcase

        unique case (ctrl_i.alu_rs2_sel)
            1'b0:    alu_b = alu_rs2_val;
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
    assign data_o.rs1_val       = payload_rs1_val;
    assign data_o.rs2_val       = payload_rs2_val;

    // EX2 使用寄存后的 ALU operand
    assign data_o.alu_a         = alu_a;
    assign data_o.alu_b         = alu_b;
    // The dedicated mux physically keeps DCache load-forward data and the
    // wider payload forwarding fanout away from the address carry chain.
    assign data_o.mem_addr      = (ctrl_i.load || ctrl_i.store)
                                  ? (mem_base_val + data_i.imm)
                                  : 32'b0;

    assign data_o.pc_plus4      = data_i.pc_plus4;
    assign data_o.branch_target = data_i.branch_target;
    assign data_o.pred_target   = data_i.pred_target;

    assign data_o.csr_addr      = data_i.csr_addr;

    // CSR source 必须在 EX1 使用 forwarding 后的 rs1 生成
    assign data_o.csr_src       = ctrl_i.csr ? (ctrl_i.csr_imm ? {27'b0, data_i.csr_zimm} : csr_rs1_val)
                                             : 32'b0;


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
    assign ctrl_o.load_forwardable_hint =
        ctrl_i.load &&
        !ctrl_i.exc_valid &&
        load_base_forward_free &&
        load_base_in_dram_region &&
        load_base_far_from_boundary;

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
