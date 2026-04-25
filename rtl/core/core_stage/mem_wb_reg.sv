import cpu_pkg::*; // 导入全局结构体包

module mem_wb_reg (
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,
    input  logic        flush_i,
    input  logic        valid_i,         // 输入指令是否有效（0 = NOP）

    // =====================================================================
    // 1. 【打包的控制流与元数据】
    // =====================================================================
    input  ctrl_t       ctrl_i,
    output ctrl_t       ctrl_o,

    // =====================================================================
    // 2. 【未打包的独立数据流】
    // =====================================================================
    input  logic [31:0] mem_wb_alu_result_i,  // ALU 结果
    input  logic [31:0] mem_wb_mem_result_i,  // Load 结果
    input  logic [31:0] mem_wb_pc_plus4_i,    // PC+4（其实可以直接在 WB 级用 ctrl_o.pc + 4 算出来，这里为了不动你原逻辑暂时保留）

    output logic [31:0] mem_wb_alu_result_o,
    output logic [31:0] mem_wb_mem_result_o,
    output logic [31:0] mem_wb_pc_plus4_o,
    output logic        mem_wb_valid_o        // 当前输出指令是否有效
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 复位：利用 '0 一键清零控制结构体
            ctrl_o              <= '0;
            ctrl_o.instr        <= 32'h0000_0013; // NOP
            
            mem_wb_alu_result_o <= 32'b0;
            mem_wb_mem_result_o <= 32'b0;
            mem_wb_pc_plus4_o   <= 32'b0;
            mem_wb_valid_o      <= 1'b0;
            
        end else if (flush_i) begin
            // 冲刷：结构体清零自然就清除了 rd_valid 等危险的写使能信号
            ctrl_o              <= '0;
            ctrl_o.instr        <= 32'h0000_0013; 
            
            mem_wb_alu_result_o <= 32'b0;
            mem_wb_mem_result_o <= 32'b0;
            mem_wb_pc_plus4_o   <= 32'b0;
            mem_wb_valid_o      <= 1'b0;
            
        end else if (!stall_i) begin
            // 正常流动：一键透传结构体
            ctrl_o              <= ctrl_i;
            
            mem_wb_alu_result_o <= mem_wb_alu_result_i;
            mem_wb_mem_result_o <= mem_wb_mem_result_i;
            mem_wb_pc_plus4_o   <= mem_wb_pc_plus4_i;
            mem_wb_valid_o      <= valid_i;
        end
    end

endmodule