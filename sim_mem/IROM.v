`timescale 1ns / 1ps

module IROM # (
    ADDR_BITS = 12
)(
    input [ADDR_BITS - 1:0] a,
    output [31:0] spo
);

    reg [31:0] mem [(2**ADDR_BITS)-1:0];
    integer fd, i;

    initial begin
        // 初始化为 NOP
        for (i = 0; i < (2**ADDR_BITS); i = i + 1)
            mem[i] = 32'h00000013;

        fd = $fopen("irom.hex", "r");
        if (fd == 0) begin
            $display("[IROM WARNING] Cannot open irom.hex, using NOP-filled ROM");
        end else begin
            $display("[INFO] IROM loading from irom.hex");
            i = 0;
            while (!$feof(fd) && i < (2**ADDR_BITS)) begin
                reg [31:0] line;
                if ($fscanf(fd, "%h\n", line) == 1) begin
                    mem[i] = line;
                    $display("  [%3d] = 0x%08h", i, mem[i]);
                    i = i + 1;
                end
            end
            $fclose(fd);
            $display("[INFO] IROM loaded %0d instructions", i);
        end
    end

    assign spo = mem[a];

endmodule
