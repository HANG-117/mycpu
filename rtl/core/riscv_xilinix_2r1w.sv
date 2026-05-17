module riscv_xilinx_2r1w (
    input             clk_i,
    input             reg_rd_wen_i,
    input  [4:0]      reg_rs1_addr_i,
    input  [4:0]      reg_rs2_addr_i,
    input  [4:0]      reg_rd_addr_i,
    input  [31:0]     reg_rd_wdata_i,
    output [31:0]     reg_rs1_rdata_o,
    output [31:0]     reg_rs2_rdata_o
);

    // x0 恒为 0，只有写地址非零时才有效写使能
    wire we = reg_rd_wen_i && (reg_rd_addr_i != 5'b0);

    // 定义中间信号，接收 RAM 原始输出，避免产生组合环路
    wire [31:0] rs1_raw_data;
    wire [31:0] rs2_raw_data;

    // 例化 16 个 RAM32M（每个提供 2 位，16×2 = 32 位 = 一个寄存器宽度）
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : gen_regfile
            RAM32M #(
                .INIT_A(64'h0), .INIT_B(64'h0), .INIT_C(64'h0), .INIT_D(64'h0)
            ) u_ram32m (
                .DOA(rs1_raw_data[i*2+1 : i*2]), .ADDRA(reg_rs1_addr_i), .DIA(reg_rd_wdata_i[i*2+1 : i*2]),
                .DOB(rs2_raw_data[i*2+1 : i*2]), .ADDRB(reg_rs2_addr_i), .DIB(reg_rd_wdata_i[i*2+1 : i*2]),
                .DOC(),                          .ADDRC(5'b0),          .DIC(2'b0),
                .DOD(),                          .ADDRD(reg_rd_addr_i), .DID(reg_rd_wdata_i[i*2+1 : i*2]),
                .WCLK(clk_i),
                .WE(we)
            );
        end
    endgenerate

    // 1. 处理 x0 恒为 0 的情况
    // 2. 内部写透前递：解决同周期 WAR/RAW 冲突（写后立即读到新值）
    assign reg_rs1_rdata_o = (reg_rs1_addr_i == 5'b0) ? 32'b0 : 
                             ((reg_rs1_addr_i == reg_rd_addr_i) && we) ? reg_rd_wdata_i : rs1_raw_data;

    assign reg_rs2_rdata_o = (reg_rs2_addr_i == 5'b0) ? 32'b0 : 
                             ((reg_rs2_addr_i == reg_rd_addr_i) && we) ? reg_rd_wdata_i : rs2_raw_data;

endmodule
