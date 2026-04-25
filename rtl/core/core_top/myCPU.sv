import cpu_pkg::*;
module myCPU(
    input  logic        cpu_clk,
    input  logic        cpu_rst,
    
    output logic [31:0] irom_addr,
    input  logic [31:0] irom_data,

    output logic [31:0] perip_addr,
    output logic        perip_wen,
    output logic [3:0]  perip_be,    // 4-bit 字节掩码
    output logic [31:0] perip_wdata,
    input  logic [31:0] perip_rdata
);

// ============================================================
// 1. 全局控制信号 (来自 control 模块，保持原版)
// ============================================================
logic [1:0] fwd_a, fwd_b;        
logic       pc_hold;             
logic       if_id_hold, id_ex_hold, ex_mem_hold;
logic       if_id_flush, id_ex_flush, mem_wb_flush;

// ============================================================
// 2. 流水线数据流包裹声明 (打包后的粗电缆)
// ============================================================
ctrl_t id_ctrl_w;   // ID 级产生的包裹
ctrl_t ex_ctrl_w;   // 传到 EX 级的包裹
ctrl_t mem_ctrl_w;  // 传到 MEM 级的包裹
ctrl_t wb_ctrl_w;   // 传到 WB 级的包裹

// ============================================================
// 3. 游离在包裹外的独立信号 (操作数、计算结果、预测流)
// ============================================================
// IF 阶段
logic [31:0] pc_curr, pc_target_w;
logic        pc_sel_w;
logic [31:0] if_pc, if_instr;
logic        if_is_nop;

// 分支预测流信号
logic        if_pred_taken, if_id_pred_taken, id_ex_pred_taken;
logic [31:0] if_pred_target, if_id_pred_target, id_ex_pred_target;
logic        ex_mispredict;

// ID 阶段独立数据
logic [31:0] id_pc, id_instr;
logic [4:0]  id_rs1, id_rs2;
logic [31:0] id_imm;
logic        id_is_nop;
logic        if_id_valid; 

// EX 阶段独立数据
logic [31:0] ex_rs1_val, ex_rs2_val;
logic [31:0] fwd_rs1_val, fwd_rs2_val; // 前递后的真实值
logic [31:0] ex_fwd_rs1_val;            // ex_stage 输出的转发后 rs1 值（用于分支无符号比较）
logic [31:0] ex_alu_result;
logic        ex_alu_zero;
logic        ex_is_nop;
logic        id_ex_valid;
logic [31:0] ex_imm;        // 从 id_ex_reg 流出的立即数

// MEM 阶段独立数据
logic [31:0] mem_fwd_rs1;
logic [31:0] mem_rs2_val;
logic [31:0] mem_alu_result;
logic [31:0] mem_imm;         // 从 ex_mem_reg 流出的立即数（供 MEM/WB 阶段备用）
logic [31:0] mem_result_w;
logic        mem_stall_w;
logic        if_stall_w;
logic        mem_is_nop;
logic [1:0]  perip_mask;
logic        ex_mem_valid;

// WB 阶段独立数据
logic [31:0] wb_rd_wdata;
logic [4:0]  wb_rd_addr;
logic        wb_rd_wen;
logic        wb_is_nop;
logic        mem_wb_valid;
logic [31:0] wb_alu_result;   // mem_wb_reg 输出的 ALU 结果
logic [31:0] wb_mem_result;   // mem_wb_reg 输出的 MEM 结果
logic [31:0] wb_pc_plus4;     // mem_wb_reg 输出的 PC+4

// 寄存器堆读出数据
logic [31:0] reg_rdata1, reg_rdata2;

// ============================================================
// 4. 分支跳转实际结果判定与预测纠错 (保持原版逻辑)
// ============================================================
logic branch_taken_w;
wire  br_result_msb  = ex_alu_result[31];
wire  br_result_zero = (ex_alu_result == 32'b0);
wire  br_result_ltu  = ($unsigned(ex_fwd_rs1_val) < $unsigned(ex_rs2_val)); 

always_comb begin
    branch_taken_w = 1'b0;
    if (ex_ctrl_w.jump) begin
        branch_taken_w = 1'b1;                               
    end else if (ex_ctrl_w.branch) begin
        case (ex_ctrl_w.br_type)
            3'b000: branch_taken_w = br_result_zero;        // BEQ
            3'b001: branch_taken_w = !br_result_zero;       // BNE
            3'b100: branch_taken_w = br_result_msb;         // BLT
            3'b101: branch_taken_w = !br_result_msb;        // BGE
            3'b110: branch_taken_w = br_result_ltu;         // BLTU
            3'b111: branch_taken_w = !br_result_ltu;        // BGEU
            default: branch_taken_w = 1'b0;
        endcase
    end
end

wire [31:0] branch_target    = ex_ctrl_w.pc + ex_imm;  // EX 级指令 PC + EX 级立即数
wire [31:0] ex_actual_target_w = (ex_ctrl_w.jump && ex_ctrl_w.jump_base_rs1) ? ex_alu_result : branch_target;

assign ex_mispredict = id_ex_valid && (ex_ctrl_w.branch || ex_ctrl_w.jump) && 
                       ( (branch_taken_w != id_ex_pred_taken) || 
                         (branch_taken_w && (ex_actual_target_w != id_ex_pred_target)) );

wire [31:0] ex_pc_plus4    = ex_ctrl_w.pc + 32'd4;
wire [31:0] ex_recovery_pc = branch_taken_w ? ex_actual_target_w : ex_pc_plus4;

wire sel_recovery = ex_mispredict;
wire sel_predict  = !ex_mispredict && if_pred_taken;

logic [31:0] pc_target_w_mux;
always_comb begin
    pc_sel_w = sel_recovery | sel_predict;
    if (sel_recovery)      pc_target_w_mux = ex_recovery_pc;
    else if (sel_predict)  pc_target_w_mux = if_pred_target;
    else                   pc_target_w_mux = 32'b0; 
end
assign pc_target_w = pc_target_w_mux;

// ============================================================
// 5. 数据前递多路选择器 (保持原样)
// ============================================================
wire ex_mem_jal_forward = mem_ctrl_w.jump && (mem_ctrl_w.wb_sel == 2'b10);

always_comb begin
    case (fwd_a)
        2'b10:   fwd_rs1_val = ex_mem_jal_forward ? (mem_ctrl_w.pc + 32'd4) : mem_alu_result; 
        2'b01:   fwd_rs1_val = wb_rd_wdata;        
        default: fwd_rs1_val = ex_rs1_val;     
    endcase
    case (fwd_b)
        2'b10:   fwd_rs2_val = ex_mem_jal_forward ? (mem_ctrl_w.pc + 32'd4) : mem_alu_result; 
        2'b01:   fwd_rs2_val = wb_rd_wdata;        
        default: fwd_rs2_val = ex_rs2_val;       
    endcase
end

// ============================================================
// 6. 模块例化
// ============================================================

pc_reg u_pc_reg(
    .clk        (cpu_clk),
    .rst        (cpu_rst),
    .stall_i    (pc_hold),
    .pc_sel_i   (pc_sel_w),
    .pc_target_i(pc_target_w),
    .pc_curr_o  (pc_curr)
);

if_stage u_if_stage(
    .pc_from_reg_i  (pc_curr),
    .if_pc_o        (if_pc),
    .if_irom_addr_o (irom_addr),
    .if_irom_data_i (irom_data),
    .if_instr_o     (if_instr),
    .if_is_nop_o    (if_is_nop)
);

if_id_reg u_if_id_reg(
    .clk                (cpu_clk),
    .rst                (cpu_rst),
    .stall_i            (if_id_hold),
    .flush_i            (if_id_flush),
    .valid_i            (!if_is_nop),
    .if_pc_i            (if_pc),
    .if_id_pc_o         (id_pc),
    .if_instr_i         (if_instr),
    .if_id_instr_o      (id_instr),
    .if_id_valid_o      (if_id_valid),
    .if_pred_taken_i    (if_pred_taken),
    .if_pred_target_i   (if_pred_target),
    .if_id_pred_taken_o (if_id_pred_taken),
    .if_id_pred_target_o(if_id_pred_target)
);

id_stage u_id_stage(
    .id_pc_i            (id_pc),
    .id_instr_i         (id_instr),
    .id_rs1_o           (id_rs1),
    .id_rs2_o           (id_rs2),
    .id_imm_o           (id_imm),     // 操作数单独输出
    
    // 包裹输出：译码出的所有控制信号打包
    .id_ctrl_o          (id_ctrl_w),  
    
    .id_is_nop_o        (id_is_nop)
);

// --- 流水线寄存器 ID/EX ---
id_ex_reg u_id_ex_reg(
    .clk                 (cpu_clk),
    .rst                 (cpu_rst),
    .stall_i             (id_ex_hold),
    .flush_i             (id_ex_flush),
    .valid_i             (if_id_valid),
    
    // 包裹传递
    .ctrl_i              (id_ctrl_w),
    .ctrl_o              (ex_ctrl_w),
    
    // 独立操作数传递
    .id_rs1_i            (id_rs1),
    .id_rs2_i            (id_rs2),
    .id_imm_i            (id_imm),
    .id_rs1_val_i        (reg_rdata1),
    .id_rs2_val_i        (reg_rdata2),
    
    .ex_rs1_o            (),              // EX 阶段不用 rs1 索引，悬空
    .ex_rs2_o            (),              // EX 阶段不用 rs2 索引，悬空
    .ex_imm_o            (ex_imm),        // 传给 ALU 的立即数
    .ex_rs1_val_o        (ex_rs1_val),
    .ex_rs2_val_o        (ex_rs2_val),
    
    // 预测信号传递
    .id_pred_taken_i     (if_id_pred_taken),
    .id_pred_target_i    (if_id_pred_target),
    .ex_pred_taken_o     (id_ex_pred_taken),
    .ex_pred_target_o    (id_ex_pred_target),
    
    .ex_valid_o          (id_ex_valid)
);

// --- EX 执行阶段 ---
ex_stage u_ex_stage(
    // 传入包裹进行解析运算
    .ex_ctrl_i          (ex_ctrl_w),     
    .ex_rs1_val_i       (fwd_rs1_val),   
    .ex_rs2_val_i       (fwd_rs2_val),   
    .ex_imm_i           (ex_imm),        // 从 id_ex_reg 流出的立即数
    
    .ex_alu_result_o    (ex_alu_result),
    .ex_alu_zero_o      (ex_alu_zero),
    .ex_rs2_val_o       (ex_rs2_val),    // 透传给 MEM 做 Store
    .ex_fwd_rs1_val_o   (ex_fwd_rs1_val),// 用于分支无符号比较
    .ex_alu_rs1_o       (),              // 调试信号，悬空
    .ex_alu_rs2_o       (),              // 调试信号，悬空
    .ex_is_nop_o        (ex_is_nop)
);

// --- 流水线寄存器 EX/MEM ---
ex_mem_reg u_ex_mem_reg(
    .clk                (cpu_clk),
    .rst                (cpu_rst),
    .stall_i            (ex_mem_hold),
    .flush_i            (1'b0),          
    .valid_i            (id_ex_valid),
    
    // 包裹传递
    .ctrl_i             (ex_ctrl_w),
    .ctrl_o             (mem_ctrl_w),
    
    // 计算结果与操作数传递
    .ex_mem_alu_result_i(ex_alu_result),
    .ex_mem_rs2_val_i   (ex_rs2_val),    
    .ex_mem_fwd_rs1_i   (fwd_rs1_val),
    .ex_mem_imm_i       (ex_imm),        // 传递立即数
    
    .ex_mem_alu_result_o(mem_alu_result),
    .ex_mem_rs2_val_o   (mem_rs2_val),
    .ex_mem_fwd_rs1_o   (mem_fwd_rs1),
    .ex_mem_imm_o       (mem_imm),       // 接收传递过来的立即数
    
    .ex_mem_valid_o     (ex_mem_valid)
);

// --- MEM 存取阶段 ---
mem_stage u_mem_stage(
    .clk                (cpu_clk),
    .rst                (cpu_rst),
    
    .mem_ctrl_i         (mem_ctrl_w),      // 传入包裹
    .alu_result_i       (mem_alu_result),
    .mem_rs2_val_i      (mem_rs2_val),
    
    // BRAM/外设接口
    .perip_addr_o       (perip_addr),
    .perip_wdata_o      (perip_wdata),
    .perip_wen_o        (perip_wen),
    .perip_wea_o        (perip_be),
    .perip_mask_o       (perip_mask),
    .perip_rdata_i      (perip_rdata),
    
    .mem_result_o       (mem_result_w),
    .mem_stall_o        (mem_stall_w),
    .mem_is_nop_o       (mem_is_nop)
);

// --- 流水线寄存器 MEM/WB ---
mem_wb_reg u_mem_wb_reg(
    .clk                (cpu_clk),
    .rst                (cpu_rst),
    .stall_i            (mem_stall_w),
    .flush_i            (mem_wb_flush),
    .valid_i            (ex_mem_valid),
    
    // 包裹传递
    .ctrl_i             (mem_ctrl_w),
    .ctrl_o             (wb_ctrl_w),
    
    // 数据传递（pc+4 在此处用 mem_ctrl_w.pc+4 计算后打入寄存器）
    .mem_wb_alu_result_i(mem_alu_result),
    .mem_wb_mem_result_i(mem_result_w),
    .mem_wb_pc_plus4_i  (mem_ctrl_w.pc + 32'd4),  // PC+4 由 MEM 级包裹中的 pc 计算
    
    .mem_wb_alu_result_o(wb_alu_result),
    .mem_wb_mem_result_o(wb_mem_result),
    .mem_wb_pc_plus4_o  (wb_pc_plus4),
    .mem_wb_valid_o     (mem_wb_valid)
);

// --- WBU 写回单元 ---
wbu u_wbu(
    .wb_ctrl_i          (wb_ctrl_w),     // 传入包裹
    .wb_alu_result_i    (wb_alu_result),
    .wb_mem_result_i    (wb_mem_result),
    .wb_pc_plus4_i      (wb_pc_plus4),   // JAL/JALR 返回地址
    
    .reg_rd_addr_o      (wb_rd_addr),
    .reg_rd_wen_o       (wb_rd_wen),
    .reg_rd_wdata_o     (wb_rd_wdata),
    .wb_is_nop_o        (wb_is_nop)
);

// --- 寄存器堆 ---
regfile u_regfile(
    .clk                (cpu_clk),
    .reg_rd_wen         (wb_rd_wen),
    .reg_rd_addr        (wb_rd_addr),
    .reg_rs1_addr       (id_rs1),
    .reg_rs2_addr       (id_rs2),
    .reg_rd_wdata       (wb_rd_wdata),
    .reg_rs1_rdata      (reg_rdata1),
    .reg_rs2_rdata      (reg_rdata2)
);

// --- 分支预测器模块 (大脑) ---
branch_predictor u_bp (
    .clk                (cpu_clk),
    .rst                (cpu_rst),
    .if_pc_i            (pc_curr),
    .pred_taken_o       (if_pred_taken),
    .pred_target_o      (if_pred_target),
    .ex_pc_i            (ex_ctrl_w.pc),
    .ex_is_branch_i     (id_ex_valid && (ex_ctrl_w.branch || ex_ctrl_w.jump) && !ex_mem_hold), 
    .ex_actual_taken_i  (branch_taken_w),
    .ex_actual_target_i (ex_actual_target_w)
);

// --- 流水线控制器（冲突检测 + 数据转发）---
control u_control(
    .IF_ID_rs1          (id_rs1),
    .IF_ID_rs2          (id_rs2),
    .ID_EX_rs1          (ex_ctrl_w.instr[19:15]), // rs1 从 instr 截取
    .ID_EX_rs2          (ex_ctrl_w.instr[24:20]),
    .ID_EX_rd           (ex_ctrl_w.rd),
    .EX_MEM_rd          (mem_ctrl_w.rd),
    .MEM_WB_rd          (wb_ctrl_w.rd),

    .ID_EX_MemRead      (ex_ctrl_w.load),
    .EX_MEM_RegWrite    (mem_ctrl_w.rd_valid),
    .MEM_WB_RegWrite    (wb_ctrl_w.rd_valid),
    
    .EX_Mispredict      (ex_mispredict), 
    .lsu_stall          (mem_stall_w),
    .if_stall           (if_stall_w),      

    .ForwardA           (fwd_a),
    .ForwardB           (fwd_b),

    .PC_hold            (pc_hold),
    .IF_ID_hold         (if_id_hold),
    .ID_EX_hold         (id_ex_hold),
    .EX_MEM_hold        (ex_mem_hold),
    .ID_EX_flush        (id_ex_flush),
    .IF_ID_flush        (if_id_flush),
    .MEM_WB_flush       (mem_wb_flush)
);

`ifndef SYNTHESIS
always @(posedge cpu_clk) begin
    if (!cpu_rst) begin // 复位无效时（低电平复位工作）

        // 1. 寄存器写回（WB阶段）
        if (wb_rd_wen && wb_rd_addr != 5'd0) begin
            $display("[WB  ] PC=0x%08x | REG_WRITE: x%0d <- 0x%08x",
                      wb_ctrl_w.pc, wb_rd_addr, wb_rd_wdata);
        end

        // 2. 内存访问（MEM阶段 - 包含读和写）
        if (perip_wen) begin
            $display("[MEM ] PC=0x%08x | MEM_STORE: Addr=0x%08x <- 0x%08x (Mask:%b)",
                      mem_ctrl_w.pc, perip_addr, perip_wdata, perip_mask);
        end else if (mem_ctrl_w.load) begin
            $display("[MEM ] PC=0x%08x | MEM_LOAD : Addr=0x%08x -> 0x%08x",
                      mem_ctrl_w.pc, perip_addr, mem_result_w);
        end

        // 3. 分支跳转（EX阶段）
        if (branch_taken_w) begin
            $display("[EX  ] PC=0x%08x | BRANCH_TAKEN: Target=0x%08x",
                      ex_ctrl_w.pc, pc_target_w);
        end

        // 4. 流水线控制异常（冲突单元）
        if (id_ex_flush || if_id_flush) begin
            $display("[CTRL] PIPELINE FLUSH Triggered!");
        end
        if (pc_hold) begin
            $display("[CTRL] PIPELINE STALL (Hold) Triggered!");
        end
    end
end

// ============================================================
// 7. 仿真计数器 (保持原版)
// ============================================================
    logic [31:0] cycle_cnt;
    logic [31:0] inst_cnt;
    logic [31:0] cond_branch_cnt;    // 仅统计 B-Type 指令总数
    logic [31:0] cond_branch_miss;   // 仅统计 B-Type 预测失败数

    always_ff @(posedge cpu_clk or posedge cpu_rst) begin
        if (cpu_rst) begin
            cycle_cnt        <= 0;
            inst_cnt         <= 0;
            cond_branch_cnt  <= 0;
            cond_branch_miss <= 0;
        end else begin
            cycle_cnt <= cycle_cnt + 1;

            // 只有在有效且未停顿时才计数
            if (mem_wb_valid == 1'b1 && !mem_stall_w) begin
                inst_cnt <= inst_cnt + 1;
            end

            if (id_ex_valid && ex_ctrl_w.branch) begin
                cond_branch_cnt <= cond_branch_cnt + 1;
                if (ex_mispredict) begin
                    cond_branch_miss <= cond_branch_miss + 1;
                end
            end
        end
    end
`endif

endmodule
