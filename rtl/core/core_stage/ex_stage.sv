import cpu_pkg::*; // 别忘了导入包

module ex_stage(
    // ============================================================
    // 1. 【打包的控制流与元数据】
    // ============================================================
    input  ctrl_t       ex_ctrl_i,

    // ============================================================
    // 2. 【独立的数据流】(操作数)
    // ============================================================
    input  logic [31:0] ex_imm_i,
    input  logic [31:0] ex_rs1_val_i, // 注意：这里接进来的必须是经过前递(Forwarding)处理后的真实值
    input  logic [31:0] ex_rs2_val_i,

    // ============================================================
    // 3. 【运算结果与透传给 MEM 的数据】
    // ============================================================
    output logic [31:0] ex_alu_result_o,
    output logic        ex_alu_zero_o,
    
    // 这两个信号主要是透传给顶层或 MEM 阶段的 Store / Branch 逻辑使用
    output logic [31:0] ex_rs2_val_o,
    output logic [31:0] ex_fwd_rs1_val_o,

    // 辅助输出（调试用）
    output logic [31:0] ex_alu_rs1_o,
    output logic [31:0] ex_alu_rs2_o,
    output logic        ex_is_nop_o
);

    // ============================================================
    // A. ALU 操作数多路选择
    // ============================================================
    always_comb begin 
        // 操作数 1 选择：0 = rs1 寄存器值，1 = PC 值 (针对 AUIPC / JAL)
        case(ex_ctrl_i.alu_rs1_sel)
            1'b0: ex_alu_rs1_o = ex_rs1_val_i; 
            1'b1: ex_alu_rs1_o = ex_ctrl_i.pc; // 直接从包裹里拆出 PC
            default: ex_alu_rs1_o = 32'b0;
        endcase

        // 操作数 2 选择：0 = rs2 寄存器值，1 = 立即数 (针对 I-Type / 访存指令)
        case(ex_ctrl_i.alu_rs2_sel)
            1'b0: ex_alu_rs2_o = ex_rs2_val_i; 
            1'b1: ex_alu_rs2_o = ex_imm_i;     
            default: ex_alu_rs2_o = 32'b0;
        endcase
    end

    // ============================================================
    // B. 例化 ALU
    // ============================================================
    alu u_alu(
        .alu_op     (ex_ctrl_i.alu_op), // 直接从包裹拆出操作码
        .alu_a      (ex_alu_rs1_o),
        .alu_b      (ex_alu_rs2_o),
        .alu_result (ex_alu_result_o),
        .alu_zero   (ex_alu_zero_o)
    );

    // ============================================================
    // C. 直通信号与状态标记
    // ============================================================
    // 【代码量锐减】：控制信号不需要再从这里 output，顶层会直接把包裹传给 ex_mem_reg
    
    assign ex_rs2_val_o     = ex_rs2_val_i; // 原样透传给 MEM 做 Store
    assign ex_fwd_rs1_val_o = ex_rs1_val_i; // 传给顶层的无符号分支比较器 (br_result_ltu)
    
    // NOP 判定
    assign ex_is_nop_o = !(ex_ctrl_i.exec   || ex_ctrl_i.load || ex_ctrl_i.store || 
                           ex_ctrl_i.branch || ex_ctrl_i.jump);

endmodule