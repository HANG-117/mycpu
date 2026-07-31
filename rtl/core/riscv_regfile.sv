// =============================================================================
// riscv_regfile — 纯SystemVerilog实现的RV32I寄存器堆
// =============================================================================
// 特性：
//   - 32个32位寄存器 (x0-x31)
//   - 2个读端口 + 3个年龄有序写口
//   - x0 恒为 0，写入无效
//   - 组合逻辑读（同一周期可用）
//   - 写透前递：同周期写后立即读可读到最新年龄的值
// =============================================================================
module riscv_regfile (
    input             clk_i,
    input             reg_rd0_wen_i,
    input  [4:0]      reg_rd0_addr_i,
    input  [31:0]     reg_rd0_wdata_i,
    input             reg_rd1_wen_i,
    input  [4:0]      reg_rd1_addr_i,
    input  [31:0]     reg_rd1_wdata_i,
    input             reg_rd2_wen_i,
    input  [4:0]      reg_rd2_addr_i,
    input  [31:0]     reg_rd2_wdata_i,
    input  [4:0]      reg_rs1_addr_i,   // 读端口1地址
    input  [4:0]      reg_rs2_addr_i,   // 读端口2地址
    output logic [31:0] reg_rs1_rdata_o,   // 读端口1数据
    output logic [31:0] reg_rs2_rdata_o    // 读端口2数据
);

    // ===================================================================
    // 寄存器数组 (分布式LUT RAM)
    // ===================================================================
    logic [31:0] rf [0:31];

    // ===================================================================
    // 写端口按年龄从老到新排列。同周期写同一寄存器时，后面的非阻塞赋值
    // 覆盖前面的赋值，因此 port2 > port1 > port0。
    // ===================================================================
    always_ff @(posedge clk_i) begin
        if (reg_rd0_wen_i && (reg_rd0_addr_i != 5'b0))
            rf[reg_rd0_addr_i] <= reg_rd0_wdata_i;
        if (reg_rd1_wen_i && (reg_rd1_addr_i != 5'b0))
            rf[reg_rd1_addr_i] <= reg_rd1_wdata_i;
        if (reg_rd2_wen_i && (reg_rd2_addr_i != 5'b0))
            rf[reg_rd2_addr_i] <= reg_rd2_wdata_i;
    end

    // ===================================================================
    // 读端口1（组合逻辑，含写透前递）
    // ===================================================================
    // x0 恒为 0
    // 同周期写后读：直接使用写入值（写透）
    always_comb begin
        if (reg_rs1_addr_i == 5'b0) begin
            reg_rs1_rdata_o = 32'b0;
        end else if (reg_rd2_wen_i &&
                     (reg_rs1_addr_i == reg_rd2_addr_i)) begin
            reg_rs1_rdata_o = reg_rd2_wdata_i;
        end else if (reg_rd1_wen_i &&
                     (reg_rs1_addr_i == reg_rd1_addr_i)) begin
            reg_rs1_rdata_o = reg_rd1_wdata_i;
        end else if (reg_rd0_wen_i &&
                     (reg_rs1_addr_i == reg_rd0_addr_i)) begin
            reg_rs1_rdata_o = reg_rd0_wdata_i;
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
        end else if (reg_rd2_wen_i &&
                     (reg_rs2_addr_i == reg_rd2_addr_i)) begin
            reg_rs2_rdata_o = reg_rd2_wdata_i;
        end else if (reg_rd1_wen_i &&
                     (reg_rs2_addr_i == reg_rd1_addr_i)) begin
            reg_rs2_rdata_o = reg_rd1_wdata_i;
        end else if (reg_rd0_wen_i &&
                     (reg_rs2_addr_i == reg_rd0_addr_i)) begin
            reg_rs2_rdata_o = reg_rd0_wdata_i;
        end else begin
            reg_rs2_rdata_o = rf[reg_rs2_addr_i];
        end
    end

endmodule
