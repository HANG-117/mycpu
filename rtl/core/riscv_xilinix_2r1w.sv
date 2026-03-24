module riscv_xilinx_2r1w (
    input             clk,
    input             rst,
    input  [4:0]      reg_rs1_addr,         // rs1 地址
    input  [4:0]      reg_rs2_addr,         // rs2 地址
    input  [4:0]      reg_rd_addr,        // rd 地址
    input  [31:0]     reg_rd_wdata,  // 写回数据
    output [31:0]     reg_rs1_rdata,   // rs1 数据
    output [31:0]     reg_rs2_rdata    // rs2 数据
);

    // 写使能：rd 为 0 时不写入（RISC-V 规范 x0 恒为 0）
    wire we = (reg_rd_addr != 5'b0);

    // 实例化 8 个 RAM32M，每个处理 4 位数据，共 32 位
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : gen_regfile
            RAM32M #(
                .INIT_A(64'h0000000000000000),
                .INIT_B(64'h0000000000000000),
                .INIT_C(64'h0000000000000000),
                .INIT_D(64'h0000000000000000)
            ) u_ram32m (
                // 端口 A (对应 rs1)
                .DOA(reg_rs1_rdata[i*4+3 : i*4]), 
                .ADDRA(reg_rs1_addr),
                .DIA(reg_rd_wdata[i*4+3 : i*4]), 
                
                // 端口 B (对应 rs2)
                .DOB(reg_rs2_rdata[i*4+3 : i*4]), 
                .ADDRB(reg_rs2_addr),
                .DIB(reg_rd_wdata[i*4+3 : i*4]),
                
                // 端口 C (通常留给调试或第三个操作数，这里暂时镜像 rs1)
                .DOC(), 
                .ADDRC(5'b0),
                .DIC(reg_rd_wdata[i*4+3 : i*4]),

                // 端口 D (专门用于同步写)
                .DOD(), 
                .ADDRD(reg_rd_addr),
                .DID(reg_rd_wdata[i*4+3 : i*4]),

                .WCLK(clk_i),
                .WE(we)
            );
        end
    endgenerate
    assign reg_rs1_rdata = (reg_rs1_addr == 5'b0) ? 32'b0 : reg_rs1_rdata;
    assign reg_rs2_rdata = (reg_rs2_addr == 5'b0) ? 32'b0 : reg_rs2_rdata;
endmodule