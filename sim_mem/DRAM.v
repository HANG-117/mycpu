`timescale 1ns / 1ps

module DRAM # (
    ADDR_BITS = 18
)(
    input clk,
    input [ADDR_BITS - 1: 0] a,
    input we,
    input [31:0] d,
    output [31:0] spo
);

    reg [31:0] mem [(2**ADDR_BITS)-1:0];
    integer fd, i;

    initial begin
        for (i = 0; i < (2**ADDR_BITS); i = i + 1)
            mem[i] = 32'h0;

        fd = $fopen("dram.hex", "r");
        if (fd != 0) begin
            $display("[INFO] DRAM loading from dram.hex");
            i = 0;
            while (!$feof(fd) && i < (2**ADDR_BITS)) begin
                reg [31:0] line;
                    if ($fscanf(fd, "%h\n", line) == 1) begin
                    mem[i] = line;
                    i = i + 1;
                end
            end
            $fclose(fd);
            $display("[INFO] DRAM loaded %0d words", i);
        end
    end

    assign spo = mem[a];

    always @(posedge clk) begin
        if (we) mem[a] <= d;
    end

endmodule
