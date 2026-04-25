import cpu_pkg::*; // 导入全局结构体包

module ex_mem_reg(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,
    input  logic        flush_i,
    input  logic        valid_i,         // 当前指令是否有效（0 = NOP）

    // =====================================================================
    // 1. 【打包的控制流与元数据】
    // =====================================================================
    input  ctrl_t       ctrl_i,
    output ctrl_t       ctrl_o,

    // =====================================================================
    // 2. 【未打包的独立数据流】(计算结果与操作数)
    // =====================================================================
    input  logic [31:0] ex_mem_alu_result_i, // ALU 计算结果或访存地址
    input  logic [31:0] ex_mem_rs2_val_i,    // Store 指令要写入的数据
    input  logic [31:0] ex_mem_fwd_rs1_i,    // 前递后的 rs1 值（如有保留必要）
    input  logic [31:0] ex_mem_imm_i,        // 立即数

    output logic [31:0] ex_mem_alu_result_o,
    output logic [31:0] ex_mem_rs2_val_o,
    output logic [31:0] ex_mem_fwd_rs1_o,
    output logic [31:0] ex_mem_imm_o,

    output logic        ex_mem_valid_o       // 当前输出指令是否有效（0 = NOP）
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 复位：清零包裹和数据
            ctrl_o              <= '0;
            ctrl_o.instr        <= 32'h0000_0013; // 保持 NOP 习惯
            
            ex_mem_alu_result_o <= 32'b0;
            ex_mem_rs2_val_o    <= 32'b0;
            ex_mem_fwd_rs1_o    <= 32'b0;
            ex_mem_imm_o        <= 32'b0;
            ex_mem_valid_o      <= 1'b0;
            
        end else if (flush_i) begin
            // 冲刷：清零包裹和数据（由于 valid 也会清零，内部写使能自然失效）
            ctrl_o              <= '0;
            ctrl_o.instr        <= 32'h0000_0013; 
            
            ex_mem_alu_result_o <= 32'b0;
            ex_mem_rs2_val_o    <= 32'b0;
            ex_mem_fwd_rs1_o    <= 32'b0;
            ex_mem_imm_o        <= 32'b0;
            ex_mem_valid_o      <= 1'b0;
            
        end else if (!stall_i) begin
            // 正常采样：流水线流动，包裹一键透传
            ctrl_o              <= ctrl_i;
            
            ex_mem_alu_result_o <= ex_mem_alu_result_i;
            ex_mem_rs2_val_o    <= ex_mem_rs2_val_i;
            ex_mem_fwd_rs1_o    <= ex_mem_fwd_rs1_i;
            ex_mem_imm_o        <= ex_mem_imm_i;
            ex_mem_valid_o      <= valid_i;
        end
        // stall_i == 1 时保持原值，不进行任何操作
    end

endmodule