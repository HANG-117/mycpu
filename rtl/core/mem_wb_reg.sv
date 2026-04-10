module mem_wb_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        stall_i,
    input  wire        flush_i,
    input  wire        valid_i,           // 输入指令是否有效（0 = NOP）

    // 来自 MEM 阶段的输入
    input  wire [31:0] mem_wb_pc_i,
    input  wire [31:0] mem_wb_instr_i,
    input  wire [4:0]  mem_wb_rd_i,
    input  wire        mem_wb_rd_valid_i,
    input  wire [31:0] mem_wb_alu_result_i,  // ALU 结果（R/I/分支等指令的写回值）
    input  wire [31:0] mem_wb_mem_result_i,  // Load 结果
    input  wire [31:0] mem_wb_pc_plus4_i,    // PC+4（JAL/JALR 写回值）
    input  wire [1:0]  mem_wb_wb_sel_i,      // 写回选择：00=ALU, 01=MEM, 10=PC+4
    input  wire        mem_wb_load_i,

    // 输出到 WBU
    output logic [31:0] mem_wb_pc_o,
    output logic [31:0] mem_wb_instr_o,
    output logic [4:0]  mem_wb_rd_o,
    output logic        mem_wb_rd_valid_o,
    output logic [31:0] mem_wb_alu_result_o,
    output logic [31:0] mem_wb_mem_result_o,
    output logic [31:0] mem_wb_pc_plus4_o,
    output logic [1:0]  mem_wb_wb_sel_o,
    output logic        mem_wb_load_o,
    output logic        mem_wb_valid_o     // 当前输出指令是否有效（0 = NOP）
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 复位：所有输出清零
            mem_wb_pc_o         <= 32'b0;
            mem_wb_instr_o      <= 32'h0000_0013; // NOP
            mem_wb_rd_o         <= 5'b0;
            mem_wb_rd_valid_o   <= 1'b0;
            mem_wb_alu_result_o <= 32'b0;
            mem_wb_mem_result_o <= 32'b0;
            mem_wb_pc_plus4_o   <= 32'b0;
            mem_wb_wb_sel_o     <= 2'b0;
            mem_wb_load_o       <= 1'b0;
            mem_wb_valid_o      <= 1'b0;
        end else if (flush_i) begin
            // 冲刷：清零写使能，防止虚假写回
            mem_wb_rd_valid_o   <= 1'b0;
            mem_wb_load_o       <= 1'b0;
            mem_wb_instr_o      <= 32'h0000_0013;
            mem_wb_pc_o         <= 32'b0;
            mem_wb_alu_result_o <= 32'b0;
            mem_wb_mem_result_o <= 32'b0;
            mem_wb_pc_plus4_o   <= 32'b0;
            mem_wb_wb_sel_o     <= 2'b0;
            mem_wb_rd_o         <= 5'b0;
            mem_wb_valid_o      <= 1'b0;
        end else if (!stall_i) begin
            // 正常流动：锁存 MEM 阶段输出
            mem_wb_pc_o         <= mem_wb_pc_i;
            mem_wb_instr_o      <= mem_wb_instr_i;
            mem_wb_rd_o         <= mem_wb_rd_i;
            mem_wb_rd_valid_o   <= mem_wb_rd_valid_i;
            mem_wb_alu_result_o <= mem_wb_alu_result_i;
            mem_wb_mem_result_o <= mem_wb_mem_result_i;
            mem_wb_pc_plus4_o   <= mem_wb_pc_plus4_i;
            mem_wb_wb_sel_o     <= mem_wb_wb_sel_i;
            mem_wb_load_o       <= mem_wb_load_i;
            mem_wb_valid_o      <= valid_i;
        end
        // stall_i == 1 时保持原值（暂停）
    end

endmodule
