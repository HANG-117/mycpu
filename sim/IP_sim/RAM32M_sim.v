// ============================================================
// RAM32M - Xilinx Distributed RAM Simulation Model for Verilator
// ============================================================
// This is a behavioral model for simulation only.
// For synthesis, use the actual Xilinx primitive.
//
// Port naming matches the actual Xilinx RAM32M primitive:
// - Single write clock (WCLK) and write enable (WE)
// - Four read/write ports (DOA/ADDRA/DIA, DOB/ADDRB/DIB, DOC/ADDRC/DIC, DOD/ADDRD/DID)
// ============================================================

`timescale 1ns / 1ps

module RAM32M #(
    parameter INIT_A = 64'h0,
    parameter INIT_B = 64'h0,
    parameter INIT_C = 64'h0,
    parameter INIT_D = 64'h0
) (
    // Port D (write port)
    output [1:0] DOD,
    input  [4:0] ADDRD,
    input  [1:0] DID,

    // Port C (read port)
    output [1:0] DOC,
    input  [4:0] ADDRC,
    input  [1:0] DIC,

    // Port B (read port)
    output [1:0] DOB,
    input  [4:0] ADDRB,
    input  [1:0] DIB,

    // Port A (read port)
    output [1:0] DOA,
    input  [4:0] ADDRA,
    input  [1:0] DIA,

    // Write control
    input  WCLK,
    input  WE
);

    // Memory array: 32 x 2-bit words
    reg [1:0] mem [0:31];

    // Initialize memory
    integer j;
    initial begin
        for (j = 0; j < 32; j = j + 1) begin
            mem[j] = 2'b0;
        end
    end

    // Write operation (synchronous on positive clock edge)
    always @(posedge WCLK) begin
        if (WE) begin
            mem[ADDRD] <= DID;
        end
    end

    // Read operations (asynchronous)
    assign DOA = mem[ADDRA];
    assign DOB = mem[ADDRB];
    assign DOC = mem[ADDRC];
    assign DOD = mem[ADDRD];

endmodule
