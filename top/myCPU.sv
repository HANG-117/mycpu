module myCPU(
    input cpu_clk,
    input cpu_rst,
    
    output [31:0] irom_addr,
    input  [31:0] irom_data,
    output [31:0] perip_addr,
    output        perip_wen,
    output [1:0]  perip_mask,
    output [31:0] perip_wdata,
    input  [31:0] perip_rdata,
    
    output [31:0] dbg_reg_rs1,
    output [31:0] dbg_reg_rs2,
  
    output logic debug_wb_have_inst,
    output logic [31:0] debug_wb_pc,
    output logic       debug_wb_ena,
    output logic [4:0]  debug_wb_reg,
    output logic [31:0] debug_wb_value
    
);

// ============================================================
// 控制信号（来自 control 模块）
// ============================================================
logic [1:0] fwd_a, fwd_b;        // 数据前递选择
logic pc_hold;                    // PC 暂停
logic if_id_hold, id_ex_hold, ex_mem_hold;
logic if_id_flush, id_ex_flush, mem_wb_flush;

// ============================================================
// IF 阶段信号
// ============================================================
logic [31:0] pc_curr;
logic [31:0] pc_target_w;
logic        pc_sel_w;            // 1 = 跳转/分支

logic [31:0] if_pc;
logic [31:0] if_instr;
logic        if_is_nop;           // IF 阶段是NOP

logic [31:0] if_id_pc;
logic [31:0] if_id_instr;
logic        if_id_valid;         // IF/ID 流水线有效信号

// ============================================================
// ID 阶段信号（id_stage 输出 → id_ex_reg 输入）
// ============================================================
logic [31:0] id_pc;
logic [31:0] id_instr;
logic [4:0]  id_rs1,   id_rs2,   id_rd;
logic [31:0] id_imm;
logic        id_exec,  id_load,  id_store, id_branch;
logic        id_rd_valid;
logic        id_jump,  id_jump_base_rs1;
logic        id_mem_unsigned;
logic [1:0]  id_mem_size;
logic [2:0]  id_br_type;
logic [3:0]  id_alu_op;
logic        id_alu_rs1_sel, id_alu_rs2_sel;
logic [1:0]  id_wb_sel;
logic        id_is_nop;            // ID 阶段是NOP

// ============================================================
// ID/EX 流水线寄存器输出（→ EX 阶段输入）
// ============================================================
logic [31:0] id_ex_pc,   id_ex_instr;
logic [4:0]  id_ex_rs1,  id_ex_rs2,   id_ex_rd;
logic [31:0] id_ex_imm;
logic        id_ex_exec, id_ex_load,  id_ex_store, id_ex_branch;
logic        id_ex_rd_valid;
logic        id_ex_jump, id_ex_jump_base_rs1;
logic        id_ex_mem_unsigned;
logic [1:0]  id_ex_mem_size;
logic [2:0]  id_ex_br_type;
logic [3:0]  id_ex_alu_op;
logic [1:0]  id_ex_wb_sel;
logic [31:0] id_ex_rs1_val, id_ex_rs2_val;
logic        id_ex_alu_rs1_sel, id_ex_alu_rs2_sel;
logic        id_ex_valid;          // ID/EX 流水线有效信号

// ============================================================
// EX 阶段信号（ex_stage 输出）
// ============================================================
logic [31:0] ex_pc,   ex_instr;
logic [4:0]  ex_rd;
logic [31:0] ex_imm;
logic        ex_exec,  ex_load,   ex_store,  ex_branch;
logic        ex_rd_valid;
logic        ex_jump,  ex_jump_base_rs1;
logic        ex_mem_unsigned;
logic [1:0]  ex_mem_size;
logic [2:0]  ex_br_type;
logic [3:0]  ex_alu_op;
logic [1:0]  ex_wb_sel;
logic [31:0] ex_alu_rs1,   ex_alu_rs2;
logic [31:0] ex_rs2_val;       // Store 使用
logic [31:0] ex_fwd_rs1_val;   // 前递后的 rs1 值（用于分支无符号比较）
logic [31:0] ex_alu_result;
logic        ex_alu_zero;
logic        ex_is_nop;             // EX 阶段是NOP

// ============================================================
// EX/MEM 流水线寄存器输出（→ MEM 阶段输入）
// ============================================================
logic [31:0] ex_mem_pc,   ex_mem_instr;
logic [31:0] ex_mem_alu_result;
logic [31:0] ex_mem_rs2_val;
logic [31:0] ex_mem_fwd_rs1;   // 前递后的 rs1 值（用于分支无符号比较）
logic [4:0]  ex_mem_rd;
logic [31:0] ex_mem_imm;
logic        ex_mem_exec, ex_mem_load, ex_mem_store, ex_mem_branch;
logic        ex_mem_rd_valid;
logic        ex_mem_jump, ex_mem_jump_base_rs1;
logic        ex_mem_mem_unsigned;
logic [1:0]  ex_mem_mem_size;
logic [2:0]  ex_mem_br_type;
logic [3:0]  ex_mem_alu_op;
logic [1:0]  ex_mem_wb_sel;
logic        ex_mem_valid;          // EX/MEM 流水线有效信号

// ============================================================
// MEM 阶段信号（mem_stage 输出）
// ============================================================
logic [31:0] mem_result_w;        // Load 数据
logic        mem_stall_w;         // LSU 停顿请求
logic        mem_addr_exc_w;      // 地址异常标志
logic        mem_is_nop;           // MEM 阶段是NOP

// ============================================================
// MEM/WB 流水线寄存器输出（→ WBU 输入）
// ============================================================
logic [31:0] mem_wb_pc;
logic [31:0] mem_wb_instr;
logic [4:0]  mem_wb_rd;
logic        mem_wb_rd_valid;
logic [31:0] mem_wb_alu_result;
logic [31:0] mem_wb_mem_result;
logic [31:0] mem_wb_pc_plus4;
logic [1:0]  mem_wb_wb_sel;
logic        mem_wb_load;
logic        mem_wb_valid;          // MEM/WB 流水线有效信号

// ============================================================
// WBU 输出（→ 寄存器堆）
// ============================================================
logic [4:0]  wb_rd_addr;
logic        wb_rd_wen;
logic [31:0] wb_rd_wdata;
logic        wb_is_nop;             // WB 阶段是NOP

// ============================================================
// 寄存器堆端口
// ============================================================
logic [31:0] reg_rdata1, reg_rdata2;

// ============================================================
// 分支/跳转目标地址计算（在 EX 级判断是否跳转）
// ============================================================
// 使用 EX 级判断（ALU 在当前周期计算完成）
// Branch_Taken：分支确实跳转 or 跳转指令发生
logic branch_taken_w;

// 分支条件判断，ALU 对分支指令执行 SUB(rs1-rs2)
// 预先提取关键位，规避 iverilog always_comb bit-select 限制
wire        br_result_msb  = ex_alu_result[31];    // SUB 结果符号位
wire        br_result_zero = (ex_alu_result == 32'b0); // BEQ/BNE 判断
// BLTU/BGEU 无符号比较：rs1_us < rs2_us
// 使用 ex_fwd_rs1_val（EX 级前递后的 rs1）和 ex_rs2_val 做无符号比较
wire        br_result_ltu  = ($unsigned(ex_fwd_rs1_val) < $unsigned(ex_rs2_val)); // rs1 < rs2 (unsigned)

assign pc_sel_w = branch_taken_w;

always_comb begin
    branch_taken_w = 1'b0;
    if (ex_jump) begin
        branch_taken_w = 1'b1;                              // JAL / JALR 无条件跳转
    end else if (ex_branch) begin
        case (ex_br_type)
            3'b000: branch_taken_w = br_result_zero;        // BEQ：rs1 == rs2
            3'b001: branch_taken_w = !br_result_zero;       // BNE：rs1 != rs2
            3'b100: branch_taken_w = br_result_msb;         // BLT 有符号：result[31]=1 表示 rs1 < rs2
            3'b101: branch_taken_w = !br_result_msb;        // BGE 有符号：rs1 >= rs2
            3'b110: branch_taken_w = br_result_ltu;         // BLTU 无符号：rs1 < rs2
            3'b111: branch_taken_w = !br_result_ltu;        // BGEU 无符号：rs1 >= rs2
            default: branch_taken_w = 1'b0;
        endcase
    end
end
// 跳转目标地址计算：
//   JAL/JALR：ALU 已计算好（PC+imm 或 rs1+imm），放在 ex_alu_result
//   Branch   ：目标 = PC + imm（ALU 做的是 rs1-rs2 用于条件判断）
wire [31:0] branch_target = ex_pc + ex_imm;
assign pc_target_w = ex_jump ? ex_alu_result : branch_target;

// ============================================================
// 数据前递：EX 阶段 rs1/rs2 实际使用值
// ============================================================
// wb_rd_wdata 来自 WBU（MEM/WB 级写回数据）
// ex_mem_alu_result 来自 EX/MEM 级
logic [31:0] fwd_rs1_val, fwd_rs2_val;

always_comb begin
    case (fwd_a)
        2'b10:   fwd_rs1_val = ex_mem_alu_result; // EX/MEM 前递（更新的数据优先）
        2'b01:   fwd_rs1_val = wb_rd_wdata;        // MEM/WB 前递
        default: fwd_rs1_val = id_ex_rs1_val;      // 使用寄存器堆读出值
    endcase
    case (fwd_b)
        2'b10:   fwd_rs2_val = ex_mem_alu_result;
        2'b01:   fwd_rs2_val = wb_rd_wdata;
        default: fwd_rs2_val = id_ex_rs2_val;
    endcase
end

// ============================================================
// 模块例化
// ============================================================

// --- PC 寄存器 ---
pc_reg u_pc_reg(
    .clk        (cpu_clk),
    .rst        (cpu_rst),
    .stall_i    (pc_hold),
    .pc_sel_i   (pc_sel_w),
    .pc_target_i(pc_target_w),
    .pc_curr_o  (pc_curr)
);

// --- IF 取指阶段 ---
if_stage u_if_stage(
    .pc_from_reg_i  (pc_curr),
    .if_pc_o        (if_pc),
    .if_irom_addr_o (irom_addr),
    .if_irom_data_i (irom_data),
    .if_instr_o     (if_instr),
    .if_is_nop_o    (if_is_nop)
);

// --- IF/ID 流水线寄存器 ---
if_id_reg u_if_id_reg(
    .clk          (cpu_clk),
    .rst          (cpu_rst),
    .stall_i      (if_id_hold),
    .flush_i      (if_id_flush),
    .valid_i      (!if_is_nop),      // IF 阶段有效时为 1
    .if_pc_i      (if_pc),
    .if_id_pc_o   (if_id_pc),
    .if_instr_i   (if_instr),
    .if_id_instr_o(if_id_instr),
    .if_id_valid_o(if_id_valid)
);

// --- ID 译码阶段 ---
id_stage u_id_stage(
    .id_pc_i            (if_id_pc),
    .id_instr_i         (if_id_instr),
    .id_pc_o            (id_pc),
    .id_instr_o         (id_instr),
    .id_rs1_o           (id_rs1),
    .id_rs2_o           (id_rs2),
    .id_rd_o            (id_rd),
    .id_imm_o           (id_imm),
    .id_exec_o          (id_exec),
    .id_load_o          (id_load),
    .id_store_o         (id_store),
    .id_branch_o        (id_branch),
    .id_rd_valid_o      (id_rd_valid),
    .id_jump_o          (id_jump),
    .id_jump_base_rs1_o (id_jump_base_rs1),
    .id_mem_unsigned_o  (id_mem_unsigned),
    .id_mem_size_o      (id_mem_size),
    .id_br_type_o       (id_br_type),
    .id_alu_op_o        (id_alu_op),
    .id_wb_sel_o        (id_wb_sel),
    .id_alu_rs1_sel_o   (id_alu_rs1_sel),
    .id_alu_rs2_sel_o   (id_alu_rs2_sel),
    .id_is_nop_o        (id_is_nop)
);

// --- ID/EX 流水线寄存器 ---
id_ex_reg u_id_ex_reg(
    .clk                    (cpu_clk),
    .rst                    (cpu_rst),
    .stall_i                (id_ex_hold),
    .flush_i                (id_ex_flush),
    .valid_i                (if_id_valid),  // 上一级有效且当前为非 NOP
    .id_ex_pc_i             (id_pc),
    .id_ex_instr_i          (id_instr),
    .id_ex_rs1_i            (id_rs1),
    .id_ex_rs2_i            (id_rs2),
    .id_ex_rd_i             (id_rd),
    .id_ex_imm_i            (id_imm),
    .id_ex_exec_i           (id_exec),
    .id_ex_load_i           (id_load),
    .id_ex_store_i          (id_store),
    .id_ex_branch_i         (id_branch),
    .id_ex_rd_valid_i       (id_rd_valid),
    .id_ex_jump_i           (id_jump),
    .id_ex_jump_base_rs1_i  (id_jump_base_rs1),
    .id_ex_mem_unsigned_i   (id_mem_unsigned),
    .id_ex_mem_size_i       (id_mem_size),
    .id_ex_br_type_i        (id_br_type),
    .id_ex_alu_op_i         (id_alu_op),
    .id_ex_wb_sel_i         (id_wb_sel),
    .id_ex_rs1_val_i        (reg_rdata1),
    .id_ex_rs2_val_i        (reg_rdata2),
    .id_ex_alu_rs1_sel_i    (id_alu_rs1_sel),
    .id_ex_alu_rs2_sel_i    (id_alu_rs2_sel),

    .id_ex_pc_o             (id_ex_pc),
    .id_ex_instr_o          (id_ex_instr),
    .id_ex_rs1_o            (id_ex_rs1),
    .id_ex_rs2_o            (id_ex_rs2),
    .id_ex_rd_o             (id_ex_rd),
    .id_ex_imm_o            (id_ex_imm),
    .id_ex_exec_o           (id_ex_exec),
    .id_ex_load_o           (id_ex_load),
    .id_ex_store_o          (id_ex_store),
    .id_ex_branch_o         (id_ex_branch),
    .id_ex_rd_valid_o       (id_ex_rd_valid),
    .id_ex_jump_o           (id_ex_jump),
    .id_ex_jump_base_rs1_o  (id_ex_jump_base_rs1),
    .id_ex_mem_unsigned_o   (id_ex_mem_unsigned),
    .id_ex_mem_size_o       (id_ex_mem_size),
    .id_ex_br_type_o        (id_ex_br_type),
    .id_ex_alu_op_o         (id_ex_alu_op),
    .id_ex_wb_sel_o         (id_ex_wb_sel),
    .id_ex_rs1_val_o        (id_ex_rs1_val),
    .id_ex_rs2_val_o        (id_ex_rs2_val),
    .id_ex_alu_rs1_sel_o    (id_ex_alu_rs1_sel),
    .id_ex_alu_rs2_sel_o    (id_ex_alu_rs2_sel),
    .id_ex_valid_o          (id_ex_valid)
);

// --- EX 执行阶段 ---
ex_stage u_ex_stage(
    .ex_pc_i            (id_ex_pc),
    .ex_instr_i         (id_ex_instr),
    .ex_rs1_i           (id_ex_rs1),
    .ex_rs2_i           (id_ex_rs2),
    .ex_rd_i            (id_ex_rd),
    .ex_imm_i           (id_ex_imm),
    .ex_exec_i          (id_ex_exec),
    .ex_load_i          (id_ex_load),
    .ex_store_i         (id_ex_store),
    .ex_branch_i        (id_ex_branch),
    .ex_rd_valid_i      (id_ex_rd_valid),
    .ex_jump_i          (id_ex_jump),
    .ex_jump_base_rs1_i (id_ex_jump_base_rs1),
    .ex_mem_unsigned_i  (id_ex_mem_unsigned),
    .ex_mem_size_i      (id_ex_mem_size),
    .ex_br_type_i       (id_ex_br_type),
    .ex_alu_op_i        (id_ex_alu_op),
    .ex_wb_sel_i        (id_ex_wb_sel),
    .ex_alu_rs1_sel_i   (id_ex_alu_rs1_sel),
    .ex_alu_rs2_sel_i   (id_ex_alu_rs2_sel),
    // 前递后的 rs1/rs2 实际值
    .ex_rs1_val_i       (fwd_rs1_val),
    .ex_rs2_val_i       (fwd_rs2_val),

    .ex_pc_o            (ex_pc),
    .ex_instr_o         (ex_instr),
    .ex_rd_o            (ex_rd),
    .ex_imm_o           (ex_imm),
    .ex_exec_o          (ex_exec),
    .ex_load_o          (ex_load),
    .ex_store_o         (ex_store),
    .ex_branch_o        (ex_branch),
    .ex_rd_valid_o      (ex_rd_valid),
    .ex_jump_o          (ex_jump),
    .ex_jump_base_rs1_o (ex_jump_base_rs1),
    .ex_mem_unsigned_o  (ex_mem_unsigned),
    .ex_mem_size_o      (ex_mem_size),
    .ex_br_type_o       (ex_br_type),
    .ex_alu_op_o        (ex_alu_op),
    .ex_wb_sel_o        (ex_wb_sel),
    .ex_alu_rs1_o       (ex_alu_rs1),
    .ex_alu_rs2_o       (ex_alu_rs2),
    .ex_rs2_val_o       (ex_rs2_val),
    .ex_fwd_rs1_val_o   (ex_fwd_rs1_val),
    .ex_alu_result_o    (ex_alu_result),
    .ex_alu_zero_o      (ex_alu_zero),
    .ex_is_nop_o        (ex_is_nop)
);

// --- EX/MEM 流水线寄存器 ---
// 注意：分支在 EX 级判断，所以当分支发生时，EX 级的指令不应进入 MEM 级
// 因此 EX/MEM 需要冲刷
ex_mem_reg u_ex_mem_reg(
    .clk                    (cpu_clk),
    .rst                    (cpu_rst),
    .stall_i                (ex_mem_hold),
    .flush_i                (1'b0),          // 分支发生时冲刷 EX/MEM
    .valid_i                (id_ex_valid),  // 上一级有效且当前为非 NOP
    .ex_mem_pc_i            (ex_pc),
    .ex_mem_instr_i         (ex_instr),
    .ex_mem_alu_result_i    (ex_alu_result),
    .ex_mem_rs2_val_i       (ex_rs2_val),
    .ex_mem_fwd_rs1_i       (ex_fwd_rs1_val),
    .ex_mem_rd_i            (ex_rd),
    .ex_mem_imm_i           (ex_imm),
    .ex_mem_exec_i          (ex_exec),
    .ex_mem_load_i          (ex_load),
    .ex_mem_store_i         (ex_store),
    .ex_mem_branch_i        (ex_branch),
    .ex_mem_rd_valid_i      (ex_rd_valid),
    .ex_mem_jump_i          (ex_jump),
    .ex_mem_jump_base_rs1_i (ex_jump_base_rs1),
    .ex_mem_mem_unsigned_i  (ex_mem_unsigned),
    .ex_mem_mem_size_i      (ex_mem_size),
    .ex_mem_br_type_i       (ex_br_type),
    .ex_mem_alu_op_i        (ex_alu_op),
    .ex_mem_wb_sel_o_i      (ex_wb_sel),

    .ex_mem_pc_o            (ex_mem_pc),
    .ex_mem_instr_o         (ex_mem_instr),
    .ex_mem_alu_result_o    (ex_mem_alu_result),
    .ex_mem_rs2_val_o       (ex_mem_rs2_val),
    .ex_mem_fwd_rs1_o       (ex_mem_fwd_rs1),
    .ex_mem_rd_o            (ex_mem_rd),
    .ex_mem_imm_o           (ex_mem_imm),
    .ex_mem_exec_o          (ex_mem_exec),
    .ex_mem_load_o          (ex_mem_load),
    .ex_mem_store_o         (ex_mem_store),
    .ex_mem_branch_o        (ex_mem_branch),
    .ex_mem_rd_valid_o      (ex_mem_rd_valid),
    .ex_mem_jump_o          (ex_mem_jump),
    .ex_mem_jump_base_rs1_o (ex_mem_jump_base_rs1),
    .ex_mem_mem_unsigned_o  (ex_mem_mem_unsigned),
    .ex_mem_mem_size_o      (ex_mem_mem_size),
    .ex_mem_br_type_o       (ex_mem_br_type),
    .ex_mem_alu_op_o        (ex_mem_alu_op),
    .ex_mem_wb_sel_o        (ex_mem_wb_sel),
    .ex_mem_valid_o         (ex_mem_valid)
);

// --- MEM 存取阶段 ---
mem_stage u_mem_stage(
    .clk            (cpu_clk),
    .rst            (cpu_rst),
    .mem_pc_i       (ex_mem_pc),
    .mem_instr_i    (ex_mem_instr),
    .alu_result_i   (ex_mem_alu_result),
    .mem_rs2_val_i  (ex_mem_rs2_val),
    .mem_rd_i       (ex_mem_rd),
    .mem_imm_i      (ex_mem_imm),
    .mem_exec_i     (ex_mem_exec),
    .mem_load_i     (ex_mem_load),
    .mem_store_i    (ex_mem_store),
    .mem_branch_i   (ex_mem_branch),
    .mem_rd_valid_i (ex_mem_rd_valid),
    .mem_unsigned_i (ex_mem_mem_unsigned),
    .mem_size_i     (ex_mem_mem_size),
    .mem_read_i     (ex_mem_load),
    .mem_write_i    (ex_mem_store),

    .perip_addr_o   (perip_addr),
    .perip_wdata_o  (perip_wdata),
    .perip_wen_o    (perip_wen),
    .perip_mask_o   (perip_mask),
    .perip_rdata_i  (perip_rdata),

    .mem_result_o   (mem_result_w),
    .addr_exception_o (mem_addr_exc_w),
    .mem_stall_o    (mem_stall_w),
    .mem_is_nop_o   (mem_is_nop)
);

// --- MEM/WB 流水线寄存器 ---
mem_wb_reg u_mem_wb_reg(
    .clk                (cpu_clk),
    .rst                (cpu_rst),
    .stall_i            (mem_stall_w),
    .flush_i            (mem_wb_flush),
    .valid_i            (ex_mem_valid),  // 上一级有效且当前为非 NOP
    .mem_wb_pc_i        (ex_mem_pc),
    .mem_wb_instr_i     (ex_mem_instr),
    .mem_wb_rd_i        (ex_mem_rd),
    .mem_wb_rd_valid_i  (ex_mem_rd_valid),
    .mem_wb_alu_result_i(ex_mem_alu_result),
    .mem_wb_mem_result_i(mem_result_w),
    .mem_wb_pc_plus4_i  (ex_mem_pc + 32'd4),
    .mem_wb_wb_sel_i    (ex_mem_wb_sel),
    .mem_wb_load_i      (ex_mem_load),

    .mem_wb_pc_o        (mem_wb_pc),
    .mem_wb_instr_o     (mem_wb_instr),
    .mem_wb_rd_o        (mem_wb_rd),
    .mem_wb_rd_valid_o  (mem_wb_rd_valid),
    .mem_wb_alu_result_o(mem_wb_alu_result),
    .mem_wb_mem_result_o(mem_wb_mem_result),
    .mem_wb_pc_plus4_o  (mem_wb_pc_plus4),
    .mem_wb_wb_sel_o    (mem_wb_wb_sel),
    .mem_wb_load_o      (mem_wb_load),
    .mem_wb_valid_o     (mem_wb_valid)
);

// --- WBU 写回单元 ---
wbu u_wbu(
    .wb_rd_i         (mem_wb_rd),
    .wb_rd_valid_i   (mem_wb_rd_valid),
    .wb_alu_result_i (mem_wb_alu_result),
    .wb_mem_result_i (mem_wb_mem_result),
    .wb_pc_plus4_i   (mem_wb_pc_plus4),
    .wb_sel_i        (mem_wb_wb_sel),

    .reg_rd_addr_o   (wb_rd_addr),
    .reg_rd_wen_o    (wb_rd_wen),
    .reg_rd_wdata_o  (wb_rd_wdata),
    .wb_is_nop_o     (wb_is_nop)
);

// --- 寄存器堆 ---
regfile u_regfile(
    .clk           (cpu_clk),
    .reg_rd_wen    (wb_rd_wen),
    .reg_rd_addr   (wb_rd_addr),
    .reg_rs1_addr  (id_rs1),
    .reg_rs2_addr  (id_rs2),
    .reg_rd_wdata  (wb_rd_wdata),
    .reg_rs1_rdata (reg_rdata1),
    .reg_rs2_rdata (reg_rdata2)
);

// Debug信号连接
assign dbg_reg_rs1 = reg_rdata1;
assign dbg_reg_rs2 = reg_rdata2;

// --- 流水线控制器（冒险检测 + 数据前递）---
control u_control(
    // IF/ID 流水线寄存器寄存器操作数（用于 load-use 冒险检测）
    .IF_ID_rs1      (id_rs1),
    .IF_ID_rs2      (id_rs2),
    // ID/EX 级
    .ID_EX_rs1      (id_ex_rs1),
    .ID_EX_rs2      (id_ex_rs2),
    .ID_EX_rd       (id_ex_rd),
    // EX/MEM 级
    .EX_MEM_rd      (ex_mem_rd),
    // MEM/WB 级
    .MEM_WB_rd      (mem_wb_rd),

    .ID_EX_MemRead  (id_ex_load),
    .EX_MEM_RegWrite(ex_mem_rd_valid),
    .MEM_WB_RegWrite(mem_wb_rd_valid),
    .Branch_Taken   (branch_taken_w),
    .lsu_stall      (mem_stall_w),

    .ForwardA        (fwd_a),
    .ForwardB        (fwd_b),

    .PC_hold         (pc_hold),
    .IF_ID_hold      (if_id_hold),
    .ID_EX_hold      (id_ex_hold),
    .EX_MEM_hold     (ex_mem_hold),
    .ID_EX_flush     (id_ex_flush),
    .IF_ID_flush     (if_id_flush),
    .MEM_WB_flush    (mem_wb_flush)
);
    assign debug_wb_pc        = mem_wb_pc; // 输出实际地址（减去基地址偏移）
    assign debug_wb_ena       = wb_rd_wen;        // 实际写入寄存器堆的使能
    assign debug_wb_reg       = wb_rd_addr;
    assign debug_wb_value     = wb_rd_wdata;
    assign debug_wb_have_inst = mem_wb_valid; // 只有当 MEM/WB 级有效且不是 NOP 时才表示有指令写回

    `ifndef SYNTHESIS
always @(posedge cpu_clk) begin
    if (!cpu_rst) begin // 假设低电平正常工作
        
        // 1. 追踪寄存器写入 (WB 阶段)
        if (wb_rd_wen && wb_rd_addr != 5'd0) begin
            $display("[WB  ] PC=0x%08x | REG_WRITE: x%0d <- 0x%08x", 
                      mem_wb_pc, wb_rd_addr, wb_rd_wdata);
        end
        
        // 2. 追踪内存访问 (MEM 阶段 - 包含读和写)
        if (perip_wen) begin
            $display("[MEM ] PC=0x%08x | MEM_STORE: Addr=0x%08x <- 0x%08x (Mask:%b)", 
                      ex_mem_pc, perip_addr, perip_wdata, perip_mask);
        end else if (ex_mem_load) begin // 假设你有读使能信号
            $display("[MEM ] PC=0x%08x | MEM_LOAD : Addr=0x%08x -> 0x%08x", 
                      ex_mem_pc, perip_addr, mem_result_w);
        end

        // 3. 追踪分支跳转 (EX 阶段)
        if (branch_taken_w) begin
            $display("[EX  ] PC=0x%08x | BRANCH_TAKEN: Target=0x%08x", 
                      id_ex_pc, pc_target_w);
        end

        // 4. 追踪流水线控制异常 (Hazard Unit)
        if (id_ex_flush || if_id_flush) begin
            $display("[CTRL] PIPELINE FLUSH Triggered!");
        end
        if (pc_hold) begin
            $display("[CTRL] PIPELINE STALL (Hold) Triggered!");
        end
    end
end
`endif
endmodule
