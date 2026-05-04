// =============================================================================
// riscv_regfile — 纯SystemVerilog实现的RV32I寄存器堆
// =============================================================================
// 特性：
//   - 32个32位寄存器 (x0-x31)
//   - 2个读端口 + 1个写端口
//   - x0 恒为 0，写入无效
//   - 组合逻辑读（同一周期可用）
//   - 写透前递：同周期写后立即读可读到新值
// =============================================================================
module riscv_regfile (
    input             clk_i,
    input             reg_rd_wen_i,     // 写使能
    input  [4:0]      reg_rs1_addr_i,   // 读端口1地址
    input  [4:0]      reg_rs2_addr_i,   // 读端口2地址
    input  [4:0]      reg_rd_addr_i,    // 写端口地址
    input  [31:0]     reg_rd_wdata_i,    // 写数据
    output logic [31:0] reg_rs1_rdata_o,   // 读端口1数据
    output logic [31:0] reg_rs2_rdata_o    // 读端口2数据
);

    // ===================================================================
    // 寄存器数组 (分布式LUT RAM)
    // ===================================================================
    logic [31:0] rf [0:31];

    // ===================================================================
    // 写端口（时钟上升沿同步写入）
    // ===================================================================
    always_ff @(posedge clk_i) begin
        if (reg_rd_wen_i && (reg_rd_addr_i != 5'b0)) begin
            rf[reg_rd_addr_i] <= reg_rd_wdata_i;
        end
    end

    // ===================================================================
    // 读端口1（组合逻辑，含写透前递）
    // ===================================================================
    // x0 恒为 0
    // 同周期写后读：直接使用写入值（写透）
    always_comb begin
        if (reg_rs1_addr_i == 5'b0) begin
            reg_rs1_rdata_o = 32'b0;
        end else if ((reg_rs1_addr_i == reg_rd_addr_i) && reg_rd_wen_i) begin
            // 同周期写入同一寄存器，读到新值
            reg_rs1_rdata_o = reg_rd_wdata_i;
        end else begin
            reg_rs1_rdata_o = rf[reg_rs1_addr_i];
        end
    end

    // ===================================================================
    // 读端口2（组合逻辑，含写透前递）
    // ===================================================================
    always_comb begin
        if (reg_rs2_addr_i == 5'b0) begin
            reg_rs2_rdata_o = 32'b0;
        end else if ((reg_rs2_addr_i == reg_rd_addr_i) && reg_rd_wen_i) begin
            // 同周期写入同一寄存器，读到新值
            reg_rs2_rdata_o = reg_rd_wdata_i;
        end else begin
            reg_rs2_rdata_o = rf[reg_rs2_addr_i];
        end
    end

endmodule
