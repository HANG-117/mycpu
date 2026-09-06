`include "cpu_if_pkg.sv"
`include "cpu_id_pkg.sv"
`include "cpu_ex_pkg.sv"
`include "cpu_mem_pkg.sv"
`include "cpu_ctrl_pkg.sv"

import cpu_ctrl_pkg::*;
import cpu_if_pkg::*;
import cpu_id_pkg::*;
import cpu_ex_pkg::*;
import cpu_mem_pkg::*;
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
//if 阶段信号定义
// ============================================================
if_id_data_t if_data;
if_id_data_t if_id_data;
logic [31:0] pc_curr;
logic if_id_valid;

// ============================================================
//id 阶段信号定义
// =============================================================
id_ex_data_t id_ex_data;
id_ex_ctrl_t id_ex_ctrl;
id_ex_data_t id_data;
id_ex_ctrl_t id_ctrl;
logic        id_ex_valid;          // ID/EX 流水线有效信�??

//============================================================
// ex 阶段信号定义
// ============================================================
ex_mem_data_t ex_mem_data;
ex_mem_data_t ex_data;
ex_mem_ctrl_t ex_mem_ctrl;
ex_mem_ctrl_t ex_ctrl;
logic        ex_mem_valid;          // EX/MEM 流水线有效信�??


// ============================================================
// mem 阶段信号定义
// ============================================================
mem_wb_data_t mem_wb_data;
mem_wb_data_t mem_data;
mem_wb_ctrl_t mem_wb_ctrl;
mem_wb_ctrl_t mem_ctrl;
logic        mem_wb_valid;          // MEM/WB 流水线有效信�??

// ============================================================
// 控制信号（来自control模块�??
// ============================================================
logic pc_hold;                    // PC 暂停
logic if_id_hold, id_ex_hold, ex_mem_hold, mem_wb_hold; // 各级流水线寄存器暂停
logic if_id_flush, id_ex_flush, mem_wb_flush;

// ================= 新增：动态分支预测连线声�?? =================
logic        if_pred_taken, if_id_pred_taken;
logic [31:0] if_pred_target;
// ============================================================
// ============================================================
// MEM 阶段信号（Mem_stage 输出�?
// ============================================================
logic        mem_stall_w;         // LSU 暂停请求

logic        if_stall_w;          // IF 阶段(IROM)暂停请求


// ============================================================
// WBU 输出（→ 寄存器堆�??
// ============================================================
logic [4:0]  wb_rd_addr;
logic        wb_rd_wen;
logic [31:0] wb_rd_wdata;

// ============================================================
// 寄存器堆端口
// ============================================================
logic [31:0] reg_rdata1, reg_rdata2;
// ============================================================
//影子寄存器
// ============================================================
logic [4:0] shadow_ex_mem_rd;
logic       shadow_ex_mem_rd_valid;
logic [4:0] shadow_mem_wb_rd;
logic        shadow_mem_wb_rd_valid;

// ============================================================
// 分支/跳转目标地址计算 �? 动�?�分支预测纠错�?�辑 (100% 物理真实比对)
// ============================================================
logic        ex_mispredict;
logic [31:0] ex_recovery_pc;

// ============================================================
// 数据转发：EX阶段rs1/rs2实际使用�? (恢复 100% 安全�? 32 位实体转�?)
// ============================================================
logic [31:0] fwd_rs1_val, fwd_rs2_val;

logic div_stall;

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

ex_stage u_ex_stage(
    .clk                    (cpu_clk),
    .rst                    (cpu_rst),
    .data_i                 (id_ex_data),
    .ctrl_i                 (id_ex_ctrl),
    .valid_i                (id_ex_valid),
    .ex_rs1_val_i           (fwd_rs1_val),
    .ex_rs2_val_i           (fwd_rs2_val),
    .ready_i                (1'b1),
    .mul_stall_o            (),
    .div_stall_o            (div_stall),
    .data_o                 (ex_data),
    .ctrl_o                 (ex_ctrl),
    .ex_mispredict_o       (ex_mispredict),
    .ex_recovery_pc_o      (ex_recovery_pc)

);

ex_mem_reg u_ex_mem_reg(
    .clk            (cpu_clk),
    .rst            (cpu_rst),
    .stall_i        (ex_mem_hold),
    .flush_i        (1'b0),
    .valid_i        (id_ex_valid),
    .data_i         (ex_data),
    .ctrl_i         (ex_ctrl),
    .valid_o        (ex_mem_valid),
    .data_o         (ex_mem_data),
    .ctrl_o         (ex_mem_ctrl),
    .shadow_ex_mem_rd_o    (shadow_ex_mem_rd),
    .shadow_ex_mem_rd_valid_o(shadow_ex_mem_rd_valid)
);

mem_stage u_mem(
    .clk            (cpu_clk),
    .rst            (cpu_rst),
    .ex_mem_valid_i (ex_mem_valid),
    .data_i         (ex_mem_data),
    .ctrl_i         (ex_mem_ctrl),
    .data_o         (mem_data),
    .ctrl_o         (mem_ctrl),
    .perip_addr_o    (perip_addr),
    .perip_wdata_o  (perip_wdata),
    .perip_wen_o    (perip_wen),
    .perip_wea_o    (perip_be),
    .perip_rdata_i  (perip_rdata),
    .mem_stall_o    (mem_stall_w)

);

mem_wb_reg u_mem_wb_reg(
    .clk            (cpu_clk),
    .rst            (cpu_rst),
    .stall_i        (mem_wb_hold),
    .flush_i        (mem_wb_flush),
    .valid_i    (ex_mem_valid),
    .valid_o    (mem_wb_valid),
    .data_i         (mem_data),
    .ctrl_i         (mem_ctrl),
    .data_o         (mem_wb_data),
    .ctrl_o         (mem_wb_ctrl),
    .shadow_mem_wb_rd_o    (shadow_mem_wb_rd),
    .shadow_mem_wb_rd_valid_o(shadow_mem_wb_rd_valid)
);

// --- WBU 写回单元 ---
wbu u_wbu(

    .wb_rd_i         (mem_wb_data.rd),
    .wb_rd_valid_i   (mem_wb_ctrl.rd_valid),
    .wb_alu_result_i (mem_wb_data.alu_result),
    .wb_mem_result_i (mem_wb_data.mem_result),
    .wb_mul_result_i (mem_wb_data.mul_result),
    .wb_div_result_i (mem_wb_data.div_result),
    .wb_pc_plus4_i   (mem_wb_data.pc_plus4),
    .wb_sel_i        (mem_wb_ctrl.wb_sel),
    .mem_wb_valid_i  (mem_wb_valid),

    .reg_rd_addr_o   (wb_rd_addr),
    .reg_rd_wen_o    (wb_rd_wen),
    .reg_rd_wdata_o  (wb_rd_wdata)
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

// --- 分支预测器模块例化 (大脑) ---
branch_predictor u_bp (
    .clk                (cpu_clk),
    .rst                (cpu_rst),

    // IF 阶段：输入当前 PC，输出预测结果 (不变)
    .if_pc_i            (pc_curr),           
    .pred_taken_o       (if_pred_taken),     
    .pred_target_o      (if_pred_target),    

    //  --- 核心修改：更新动作转移到 MEM 阶段的寄存器数据 --- 
    // 提取流水线排线中的指令 PC
    .mem_pc_i            (ex_mem_data.pc),    
    
    // 触发条件：当前处于 MEM 级的分支指令有效，且没有被 BRAM 停顿卡住
    .mem_is_branch_i     (ex_mem_valid && (ex_mem_ctrl.branch || ex_mem_ctrl.jump) && !mem_stall_w), 
    
    // 直接从排线中提取刚才新增的“物证”
    .mem_actual_taken_i  (ex_mem_data.actual_taken),     
    .mem_actual_target_i (ex_mem_data.actual_target)      
);

// --- 流水线控制器（冲突检�? + 数据转发�?---   
assign  if_stall_w = 1'b0;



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
    .ex_mem_data    (ex_mem_data),             // 直接传输整个数据包，供控制逻辑使用
    .ex_mem_ctrl    (ex_mem_ctrl),             // 直接传输整个控制
    // 关键控制信号
    .ID_EX_MemRead  (id_ex_ctrl.load),
    .EX_MEM_RegWrite(shadow_ex_mem_rd_valid),  // 原来�?: ex_mem_rd_valid，替换为影子寄存�?
    .MEM_WB_RegWrite(shadow_mem_wb_rd_valid),  // 原来�?: mem_wb_rd_valid，替换为影子寄存�?
    
    // ================= 异常与停顿信? =================
    .EX_Mispredict  (ex_mispredict),   // 接入极致优化后的并行误判信号
    .lsu_stall      (mem_stall_w),     // MEM 阶段? BRAM 延迟停顿
    .div_stall      (div_stall),       // 除法器停顿信号
    .if_stall       (if_stall_w),      // IF 阶段? BRAM 延迟停顿
    // ==================================================
    .IF_ID_Valid    (if_id_valid),     // IF/ID 级是否有效
    .ID_EX_Valid    (id_ex_valid),
    .EX_MEM_Valid    (ex_mem_valid),
    .MEM_WB_Valid    (mem_wb_valid),
    
    .rs1_val        (id_ex_data.rs1_val),
    .rs2_val        (id_ex_data.rs2_val),
    .wb_wdata       (wb_rd_wdata),

    // 扁平化解耦后的流水线控制输出
    .PC_hold        (pc_hold),
    .IF_ID_hold     (if_id_hold),
    .ID_EX_hold     (id_ex_hold),
    .EX_MEM_hold    (ex_mem_hold),
    .MEM_WB_hold    (mem_wb_hold),
    .ID_EX_flush    (id_ex_flush),
    .IF_ID_flush    (if_id_flush),
    .MEM_WB_flush   (mem_wb_flush),
    .fwd_rs1_val    (fwd_rs1_val),
    .fwd_rs2_val    (fwd_rs2_val)
);


logic commit_en;
assign commit_en = mem_wb_valid && !mem_wb_hold ; 

import "DPI-C" function void difftest_step(
    input int pc,
    input int inst,
    input byte wen,
    input byte waddr,
    input int wdata
);

always_ff @(posedge cpu_clk) begin
    if (commit_en) begin
        // 只有在指令真正退休时，才调用 C++ 函数
        $display("[Retirement] PC: 0x%08x", mem_wb_data.pc);
        difftest_step(mem_wb_data.pc, mem_wb_data.instr, wb_rd_wen, wb_rd_addr, wb_rd_wdata);
    end
end


endmodule