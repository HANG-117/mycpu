// ============================================================
// RAM32M_sim.sv  —  RAM32M 行为仿真替代模型
// 用于 xsim 行为仿真，完全替代 unisims_ver.RAM32M，
// 避免 X 态地址索引导致的 FATAL_ERROR。
//
// 使用方法：在 xvlog 编译时把本文件加入 unisims_ver 库：
//   xvlog --sv --work unisims_ver RAM32M_sim.sv
// 然后 xelab 不需要加 -L unisims_ver（或加了也没关系，本文件优先）
// ============================================================
`timescale 1ps/1ps

module RAM32M #(
    parameter [63:0] INIT_A = 64'h0,
    parameter [63:0] INIT_B = 64'h0,
    parameter [63:0] INIT_C = 64'h0,
    parameter [63:0] INIT_D = 64'h0,
    parameter [0:0]  IS_WCLK_INVERTED = 1'b0
)(
    output reg [1:0] DOA,
    output reg [1:0] DOB,
    output reg [1:0] DOC,
    output reg [1:0] DOD,
    input  [4:0] ADDRA,
    input  [4:0] ADDRB,
    input  [4:0] ADDRC,
    input  [4:0] ADDRD,
    input  [1:0] DIA,
    input  [1:0] DIB,
    input  [1:0] DIC,
    input  [1:0] DID,
    input        WCLK,
    input        WE
);

    // 32 × 2bit 存储体（A/B/C/D 四个独立端口）
    reg [1:0] mem_a [0:31];
    reg [1:0] mem_b [0:31];
    reg [1:0] mem_c [0:31];
    reg [1:0] mem_d [0:31];

    integer k;
    initial begin
        for (k = 0; k < 32; k = k + 1) begin
            mem_a[k] = INIT_A[2*k +: 2];
            mem_b[k] = INIT_B[2*k +: 2];
            mem_c[k] = INIT_C[2*k +: 2];
            mem_d[k] = INIT_D[2*k +: 2];
        end
    end

    wire wclk_int = WCLK ^ IS_WCLK_INVERTED;

    // 同步写（WE 有效时写 D 端口地址，A/B/C/D 数据同时写入）
    always @(posedge wclk_int) begin
        if (WE === 1'b1 && !$isunknown(ADDRD)) begin
            mem_a[ADDRD] <= DIA;
            mem_b[ADDRD] <= DIB;
            mem_c[ADDRD] <= DIC;
            mem_d[ADDRD] <= DID;
        end
    end

    // 异步读（组合逻辑，X 态地址输出 0 避免 FATAL）
    always @(*) begin
        DOA = ($isunknown(ADDRA)) ? 2'b0 : mem_a[ADDRA];
        DOB = ($isunknown(ADDRB)) ? 2'b0 : mem_b[ADDRB];
        DOC = ($isunknown(ADDRC)) ? 2'b0 : mem_c[ADDRC];
        DOD = ($isunknown(ADDRD)) ? 2'b0 : mem_d[ADDRD];
    end

endmodule
