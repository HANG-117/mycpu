import cpu_ctrl_pkg::*;
import cpu_if_pkg::*;
import cpu_id_pkg::*;
module myCPU(
    input cpu_clk,
    input cpu_rst,
    
    output [31:0] irom_addr,
    input  [31:0] irom_data,

    output [31:0] perip_addr,
    output        perip_wen,
    output [3:0]  perip_be,    // 修改：改�? 4-bit 字节掩码�?
    output [31:0] perip_wdata,
    input  [31:0] perip_rdata
    
    
);
// ============================================================
//精简之后的control信号
// ============================================================
fwd_ctrl_t fwd_ctrl; // �? Hazard Unit 发出的转发控制信�?
stall_ctrl_t stall_ctrl; // �? Hazard Unit 发出的流水线停顿控制信号
flush_ctrl_t flush_ctrl; // �? Jump Unit 发出的流水线冲刷控制信号

// ============================================================
//if 阶段信号定义
// ============================================================
if_id_data_t if_data;
if_id_data_t if_id_data;
logic [31:0] pc_curr;
logic [31:0] pc_target_w;
logic        pc_sel_w;            // 1 = 跳转/分支

// ============================================================
//id 阶段信号定义
// =============================================================
id_ex_data_t id_ex_data;
id_ex_ctrl_t id_ex_ctrl;
id_ex_data_t id_data;
id_ex_ctrl_t id_ctrl;

// ============================================================
// 控制信号（来自control模块�??
// ============================================================
logic [1:0] fwd_a, fwd_b;        // 数据转发选择
logic pc_hold;                    // PC 暂停
logic if_id_hold, id_ex_hold, ex_mem_hold;
logic if_id_flush, id_ex_flush, mem_wb_flush;

// ================= 新增：动态分支预测连线声�?? =================
logic        if_pred_taken, if_id_pred_taken;
// ID 阶段信号（Id_stage 输出 �?? id_ex_reg 输入端）
// ============================================================
// ================= 新增：PC+4 全流水线透传专线 =================
logic [31:0] ex_mem_pc_plus4;  // �? EX/MEM 寄存器流出的 PC+4
// ===============================================================


// ============================================================
// ID/EX 寄存器输出（�?? EX 阶段输入�??
// ============================================================
logic        id_ex_valid;          // ID/EX 流水线有效信�??

// ============================================================
// EX 阶段信号（Ex_stage 输出�??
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
logic [31:0] ex_rs2_val;       // 存储使用
logic [31:0] ex_fwd_rs1_val;   // 转发后的 rs1 值（用于分支无符号比较）
logic [31:0] ex_alu_result;
logic        ex_alu_zero;
logic        ex_is_nop;             // EX 阶段是否为NOP

logic        ex_pred_taken;
logic [31:0] ex_pred_target;

// ============================================================
// EX/MEM 流水线寄存器输出（→ MEM 阶段输入�??
// ============================================================
logic [31:0] ex_mem_pc,   ex_mem_instr;
logic [31:0] ex_mem_alu_result;
logic [31:0] ex_mem_rs2_val;
logic [31:0] ex_mem_fwd_rs1;   // 转发后的 rs1 值（用于分支无符号比较）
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
logic        ex_mem_valid;          // EX/MEM 流水线有效信�??

// ============================================================
// MEM 阶段信号（Mem_stage 输出�?
// ============================================================
logic [31:0] mem_result_w;        // 加载数据
logic        mem_stall_w;         // LSU 暂停请求

logic        if_stall_w;          // IF 阶段(IROM)暂停请求
logic        mem_is_nop;          // MEM 阶段是否为NOP

logic [1:0] perip_mask; // 纯内部连线无实际作用，涉及与哈工大验证平台调试器有关的历史遗留问题，不要动它

// ============================================================
// MEM/WB 流水线寄存器输出（→ WBU 输入�??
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
logic        mem_wb_valid;          // MEM/WB 流水线有效信�??

// ============================================================
// WBU 输出（→ 寄存器堆�??
// ============================================================
logic [4:0]  wb_rd_addr;
logic        wb_rd_wen;
logic [31:0] wb_rd_wdata;
logic        wb_is_nop;             // WB 阶段是否为NOP

// ============================================================
// 寄存器堆端口
// ============================================================
logic [31:0] reg_rdata1, reg_rdata2;



// ============================================================
// 【终极物理隔离�?�：前�?�信号专用影子寄存器 (Shadow Registers)
// 目的：将控制逻辑的扇出与数据写回(Regfile)的扇出彻底物理隔离，击碎 80% 的布线延迟！
// ============================================================
(* max_fanout = "4" *) logic [4:0] shadow_ex_mem_rd;
(* max_fanout = "4" *) logic       shadow_ex_mem_rd_valid;
(* max_fanout = "4" *) logic [4:0] shadow_mem_wb_rd;
(* max_fanout = "4" *) logic       shadow_mem_wb_rd_valid;

always_ff @(posedge cpu_clk) begin
    if (cpu_rst) begin
        shadow_ex_mem_rd       <= 5'b0;
        shadow_ex_mem_rd_valid <= 1'b0;
        shadow_mem_wb_rd       <= 5'b0;
        shadow_mem_wb_rd_valid <= 1'b0;
    end else begin
        // 完美复刻 EX/MEM 流水线寄存器的动作，但它们只�? Control 模块用！
        if (!ex_mem_hold) begin
            shadow_ex_mem_rd       <= ex_rd;
            shadow_ex_mem_rd_valid <= ex_rd_valid;
        end
        
        // 完美复刻 MEM/WB 流水线寄存器的动�?
        if (mem_wb_flush) begin
            shadow_mem_wb_rd       <= 5'b0;
            shadow_mem_wb_rd_valid <= 1'b0;
        end else if (!mem_stall_w) begin
            shadow_mem_wb_rd       <= ex_mem_rd;
            shadow_mem_wb_rd_valid <= ex_mem_rd_valid;
        end
    end
end



// ============================================================
// 分支/跳转目标地址计算 �? 动�?�分支预测纠错�?�辑 (100% 物理真实比对)
// ============================================================
logic [31:0] ex_actual_target;
logic        ex_actual_taken;
logic        ex_mispredict;
logic [31:0] ex_recovery_pc;

// 撤销�?切降维打击，回归�?原始、最安全�? 32 位地�?比对
wire target_is_matched = (ex_actual_target == id_ex_data.pred_target);

// 生成�?终冲刷信�?
assign ex_mispredict = id_ex_valid && (ex_branch || ex_jump) && 
                       ( (ex_actual_taken != id_ex_ctrl.pred_taken) || 
                         (ex_actual_taken && !target_is_matched) );

// 预计算恢�? PC
wire [31:0] real_target_pc = (ex_jump && ex_jump_base_rs1) ? ex_actual_target : id_ex_data.branch_target;
wire [31:0] ex_pc_plus4    = ex_pc + 32'd4;
assign ex_recovery_pc      = ex_actual_taken ? real_target_pc : ex_pc_plus4;



// ============================================================
// 数据转发：EX阶段rs1/rs2实际使用�? (恢复 100% 安全�? 32 位实体转�?)
// ============================================================
logic [31:0] fwd_rs1_val, fwd_rs2_val;

// �?要区分：EX/MEM 级是否是 JAL/JALR 指令，如果是，转发的�? PC+4
wire ex_mem_jal_forward = ex_mem_jump && (ex_mem_wb_sel == 2'b10);

always_comb begin
    case (fwd_a)
        2'b10:   fwd_rs1_val = ex_mem_jal_forward ? (ex_mem_pc + 32'd4) : ex_mem_alu_result; 
        2'b01:   fwd_rs1_val = wb_rd_wdata;
        default: fwd_rs1_val = id_ex_data.rs1_val;     
    endcase
    
    case (fwd_b)
        2'b10:   fwd_rs2_val = ex_mem_jal_forward ? (ex_mem_pc + 32'd4) : ex_mem_alu_result; 
        2'b01:   fwd_rs2_val = wb_rd_wdata;
        default: fwd_rs2_val = id_ex_data.rs2_val;      
    endcase
end

// ============================================================
// 模块例化
// ============================================================

// --- PC 寄存器模块（含分支预测纠错接口） ---
pc_reg u_pc_reg (
    .clk                  (cpu_clk),
    .rst                  (cpu_rst),
    .stall_i              (pc_hold),
        
    // --- 接入全新的分支预测接�? ---
    // 以下信号名需要对应你 myCPU.sv 里实际的 wire 名字
    .ex_mispredict_i      (ex_mispredict),   // EX级�?�回的：预测失败/�?要冲刷的信号
    .ex_recovery_target_i (ex_recovery_pc),// EX级�?�回的：真实的正确跳转地�?
    .if_pred_taken_i      (if_pred_taken),     // IF级预测器说：要不要跳
    .if_pred_target_i     (if_pred_target),    // IF级预测器说：跳去�?
        
    .pc_curr_o            (pc_curr)
    );

// --- IF 取指阶段 ---
if_stage u_if_stage(
    .pc_from_reg_i  (pc_curr),
    .if_irom_data_i (irom_data),
    .if_pred_target_i(if_pred_target), // 来自预测�?
    .if_irom_addr_o (irom_addr),
    .if_data_o      (if_data)       // 打包输出给下�?�?
);

if_id_reg u_if_id_reg(
    .clk          (cpu_clk),
    .rst          (cpu_rst),
    .stall_i      (if_id_hold),
    .flush_i      (if_id_flush),
    .if_data_i    (if_data), // 直接打包传输
    .if_pred_taken_i(if_pred_taken), // 来自预测�?
    .if_pred_taken_o(if_id_pred_taken),
    .if_id_valid_o(if_id_valid),
    .if_id_data_o (if_id_data) // 直接打包传输

);

id_stage u_id(
    .id_pc_i            (if_id_data.pc),
    .id_instr_i         (if_id_data.instr),
    .reg_rdata1_i        (reg_rdata1),
    .reg_rdata2_i        (reg_rdata2),
    .if_id_pred_taken_i(if_id_pred_taken), // 来自 IF/ID 的分支预测结�?
    .if_id_pred_target_i(if_id_data.pred_target),
    .id_data_o          (id_data),
    .id_ctrl_o          (id_ctrl)

);

id_ex_reg u_id_ex_reg(
    .clk                  (cpu_clk),
    .rst                  (cpu_rst),
    .stall_i              (id_ex_hold),
    .flush_i              (id_ex_flush),
    .valid_i        (if_id_valid),
    .id_data_i            (id_data),
    .id_ctrl_i            (id_ctrl),
    .valid_o              (id_ex_valid),
    .id_ex_data_o         (id_ex_data),
    .id_ex_ctrl_o         (id_ex_ctrl)
);
// --- EX 执行阶段 ---
ex_stage u_ex_stage(
    .ex_pc_i            (id_ex_data.pc),
    .ex_instr_i         (id_ex_data.instr),
    .ex_rs1_i           (id_ex_data.rs1),
    .ex_rs2_i           (id_ex_data.rs2),
    .ex_rd_i            (id_ex_data.rd),
    .ex_imm_i           (id_ex_data.imm),
    .ex_exec_i          (id_ex_ctrl.exec),
    .ex_load_i          (id_ex_ctrl.load),
    .ex_store_i         (id_ex_ctrl.store),
    .ex_branch_i        (id_ex_ctrl.branch),
    .ex_rd_valid_i      (id_ex_ctrl.rd_valid),
    .ex_jump_i          (id_ex_ctrl.jump),
    .ex_jump_base_rs1_i (id_ex_ctrl.jump_base_rs1),
    .ex_mem_unsigned_i  (id_ex_ctrl.mem_unsigned),
    .ex_mem_size_i      (id_ex_ctrl.mem_size),
    .ex_br_type_i       (id_ex_ctrl.br_type),
    .ex_alu_op_i        (id_ex_ctrl.alu_op),
    .ex_wb_sel_i        (id_ex_ctrl.wb_sel),
    .ex_alu_rs1_sel_i   (id_ex_ctrl.alu_rs1_sel),
    .ex_alu_rs2_sel_i   (id_ex_ctrl.alu_rs2_sel),
    // 转发后的rs1/rs2实际�??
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
    .ex_is_nop_o        (ex_is_nop),

    .ex_branch_target_i    (id_ex_data.branch_target), // 输入�? _i �? 流水线过来的�?
    .ex_actual_target_o    (ex_actual_target),
    .ex_actual_taken_o     (ex_actual_taken)
);

// --- EX/MEM 流水线寄存器 ---
// 注意：分支在EX级判断，�?以当分支发生时，EX级的指令不应进入MEM�??
// 因此EX/MEM�?要刷�??
ex_mem_reg u_ex_mem_reg(
    .clk                    (cpu_clk),
    .rst                    (cpu_rst),
    .stall_i                (ex_mem_hold),
    .flush_i                (1'b0),          // 分支发生时刷新EX/MEM
    .valid_i                (id_ex_valid),  // 上一级有效且当前为非NOP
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
    .ex_mem_valid_o         (ex_mem_valid),

    .ex_mem_pc_plus4_i      (id_ex_data.pc_plus4),   // 【新增输入�?�：接收来自上级�? PC+4
    .ex_mem_pc_plus4_o      (ex_mem_pc_plus4)   // 【新增输出�?�：输出�? MEM �? Forwarding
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
    .perip_wen_o    (perip_wen), //控制写使能的1位开�?
    .perip_wea_o    (perip_be),  //控制“具体写�?32位里哪几个字节�?�的 4位精准掩�?
    .perip_mask_o   (perip_mask),
    .perip_rdata_i  (perip_rdata),

    .mem_result_o   (mem_result_w),
    .mem_stall_o    (mem_stall_w),
    .mem_is_nop_o   (mem_is_nop)
);

// --- MEM/WB 流水线寄存器 ---
mem_wb_reg u_mem_wb_reg(
    .clk                (cpu_clk),
    .rst                (cpu_rst),
    .stall_i            (mem_stall_w),
    .flush_i            (mem_wb_flush),
    .valid_i            (ex_mem_valid),  // 上一级有效且当前为非NOP
    .mem_wb_pc_i        (ex_mem_pc),
    .mem_wb_instr_i     (ex_mem_instr),
    .mem_wb_rd_i        (ex_mem_rd),
    .mem_wb_rd_valid_i  (ex_mem_rd_valid),
    .mem_wb_alu_result_i(ex_mem_alu_result),
    .mem_wb_mem_result_i(mem_result_w),
    .mem_wb_pc_plus4_i  (ex_mem_pc_plus4),  // 【新增输入�?�：接收 EX/MEM 传来�? PC+4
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
    .reg_rs1_addr  (id_data.rs1),
    .reg_rs2_addr  (id_data.rs2),
    .reg_rd_wdata  (wb_rd_wdata),
    .reg_rs1_rdata (reg_rdata1),
    .reg_rs2_rdata (reg_rdata2)
);

// --- 分支预测器模块例�?? (大脑) ---
branch_predictor u_bp (
    .clk                (cpu_clk),
    .rst                (cpu_rst),

    // IF 阶段：输入当�?? PC，输出预测结�??
    .if_pc_i            (pc_curr),           // 来自 pc_reg 的当前地�?
    .pred_taken_o       (if_pred_taken),     // 连往 if_id_reg 的输�??
    .pred_target_o      (if_pred_target),    // 连往 if_id_reg 的输�??

    // EX 阶段：输�?? EX 指令信息，更新状态机
    .ex_pc_i            (id_ex_data.pc),    
    .ex_is_branch_i     (id_ex_valid && (id_ex_ctrl.branch || id_ex_ctrl.jump) && !ex_mem_hold), 
    // EX级传回的真实判定，用于更新预测器
    .ex_actual_taken_i  (ex_actual_taken),      // 统一不用 _w
    .ex_actual_target_i (ex_actual_target)      // 统一不用 _w
);

// --- 流水线控制器（冲突检�? + 数据转发�?---
control u_control(
    // IF/ID 流水线寄存器操作数（用于 load-use 冲突�?测）
    .IF_ID_rs1      (id_data.rs1),
    .IF_ID_rs2      (id_data.rs2),
    // ID/EX �?
    .ID_EX_rs1      (id_ex_data.rs1),
    .ID_EX_rs2      (id_ex_data.rs2),
    .ID_EX_rd       (id_ex_data.rd),
    // EX/MEM �?
    .EX_MEM_rd      (shadow_ex_mem_rd), // 原来�?: ex_mem_rd，替换为影子寄存�?
    // MEM/WB �?
    .MEM_WB_rd      (shadow_mem_wb_rd),        // 原来�?: mem_wb_rd，替换为影子寄存�?

    // 关键控制信号
    .ID_EX_MemRead  (id_ex_ctrl.load),
    .EX_MEM_RegWrite(shadow_ex_mem_rd_valid),  // 原来�?: ex_mem_rd_valid，替换为影子寄存�?
    .MEM_WB_RegWrite(shadow_mem_wb_rd_valid),  // 原来�?: mem_wb_rd_valid，替换为影子寄存�?
    
    // ================= 异常与停顿信�? =================
    .EX_Mispredict  (ex_mispredict),   // 接入极致优化后的并行误判信号
    .lsu_stall      (mem_stall_w),     // MEM 阶段�? BRAM 延迟停顿
    .if_stall       (if_stall_w),      // IF 阶段�? BRAM 延迟停顿
    // ==================================================

    // 转发选择输出
    .ForwardA       (fwd_a),
    .ForwardB       (fwd_b),

    // 扁平化解耦后的流水线控制输出
    .PC_hold        (pc_hold),
    .IF_ID_hold     (if_id_hold),
    .ID_EX_hold     (id_ex_hold),
    .EX_MEM_hold    (ex_mem_hold),
    .ID_EX_flush    (id_ex_flush),
    .IF_ID_flush    (if_id_flush),
    .MEM_WB_flush   (mem_wb_flush)
);

`ifndef SYNTHESIS
always @(posedge cpu_clk) begin
    if (!cpu_rst) begin // 复位无效时（低电平复位工作）
        
        // 1. 寄存器写回（WB阶段�??
        if (wb_rd_wen && wb_rd_addr != 5'd0) begin
            $display("[WB  ] PC=0x%08x | REG_WRITE: x%0d <- 0x%08x", 
                      mem_wb_pc, wb_rd_addr, wb_rd_wdata);
        end
        
        // 2. 内存访问（MEM阶段 - 包含读和写）
        if (perip_wen) begin
            $display("[MEM ] PC=0x%08x | MEM_STORE: Addr=0x%08x <- 0x%08x (Mask:%b)", 
                      ex_mem_pc, perip_addr, perip_wdata, perip_mask);
        end else if (ex_mem_load) begin // 假设你有读使能信�??
            $display("[MEM ] PC=0x%08x | MEM_LOAD : Addr=0x%08x -> 0x%08x", 
                      ex_mem_pc, perip_addr, mem_result_w);
        end

        // 3. 分支跳转（EX阶段�??
        if (ex_actual_taken) begin
            $display("[EX  ] PC=0x%08x | BRANCH_TAKEN: Target=0x%08x", 
                      id_ex_data.pc, ex_actual_target);
        end

        // 4. 流水线控制异常（冲突单元�??
        if (id_ex_flush || if_id_flush) begin
            $display("[CTRL] PIPELINE FLUSH Triggered!");
        end
        if (pc_hold) begin
            $display("[CTRL] PIPELINE STALL (Hold) Triggered!");
        end
    end
end
`endif


`ifndef SYNTHESIS
    logic [31:0] cycle_cnt;
    logic [31:0] inst_cnt;
    logic [31:0] cond_branch_cnt;    // 仅统�?? B-Type 指令总数
    logic [31:0] cond_branch_miss;   // 仅统�?? B-Type 预测失败�??

    always_ff @(posedge cpu_clk or posedge cpu_rst) begin
        if (cpu_rst) begin
            cycle_cnt        <= 0;   // <--- 之前漏掉了这两行�??
            inst_cnt         <= 0;   // <--- 之前漏掉了这两行�??
            cond_branch_cnt  <= 0;
            cond_branch_miss <= 0;
        end else begin
            cycle_cnt <= cycle_cnt + 1;
            
            // 【核心修复�?�：只有在有效且未停顿时才计数（解决仿真日志 3A 问题的关键）
            if (mem_wb_valid == 1'b1 && !mem_stall_w) begin
                inst_cnt <= inst_cnt + 1;
            end
            
            // 修正信号名，去掉那个 _o
            if (id_ex_valid && id_ex_ctrl.branch) begin 
                cond_branch_cnt <= cond_branch_cnt + 1;
                if (ex_mispredict) begin
                    cond_branch_miss <= cond_branch_miss + 1;
                end
            end
        end
    end
`endif

endmodule