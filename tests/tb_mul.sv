`timescale 1ns/1ps

module tb_mul;
    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    logic        valid;
    logic        ready_i;
    logic [31:0] rs1;
    logic [31:0] rs2;
    logic        rs1_signed;
    logic        rs2_signed;
    logic        sel_high;
    logic        valid_o;
    logic        ready_o;
    logic [31:0] result;

    mul dut (
        .clk(clk),
        .rst(rst),
        .valid_i(valid),
        .ready_i(ready_i),
        .rs1_val_i(rs1),
        .rs2_val_i(rs2),
        .rs1_signed_i(rs1_signed),
        .rs2_signed_i(rs2_signed),
        .sel_high_i(sel_high),
        .valid_o(valid_o),
        .ready_o(ready_o),
        .result_o(result)
    );

    task automatic run_case(
        input [31:0] a,
        input [31:0] b,
        input        a_signed,
        input        b_signed,
        input        high,
        input [31:0] expected
    );
        begin
            @(negedge clk);
            if (!ready_o) $fatal(1, "[MUL-TB] DUT not ready before request");
            rs1        = a;
            rs2        = b;
            rs1_signed = a_signed;
            rs2_signed = b_signed;
            sel_high   = high;
            valid      = 1'b1;

            @(negedge clk);
            valid = 1'b0;

            while (!valid_o) begin
                @(negedge clk);
            end

            if (result !== expected) begin
                $fatal(1,
                       "[MUL-TB] FAIL a=0x%08h b=0x%08h signed=%0d/%0d high=%0d got=0x%08h expected=0x%08h",
                       a, b, a_signed, b_signed, high, result, expected);
            end

            @(negedge clk);
        end
    endtask

    initial begin
        ready_i    = 1'b1;
        valid      = 1'b0;
        rs1        = 32'd0;
        rs2        = 32'd0;
        rs1_signed = 1'b0;
        rs2_signed = 1'b0;
        sel_high   = 1'b0;

        repeat (3) @(negedge clk);
        rst = 1'b0;

        // MUL low: signedness must not affect the low 32 bits.
        run_case(32'd2,        32'd3,        1'b0, 1'b0, 1'b0, 32'h0000_0006);
        run_case(32'hffff_ffff,32'd2,        1'b1, 1'b1, 1'b0, 32'hffff_fffe);

        // MULH signed x signed.
        run_case(32'hffff_ffff,32'd2,        1'b1, 1'b1, 1'b1, 32'hffff_ffff);
        run_case(32'hffff_ffff,32'hffff_ffff,1'b1, 1'b1, 1'b1, 32'h0000_0000);
        run_case(32'h8000_0000,32'd2,        1'b1, 1'b1, 1'b1, 32'hffff_ffff);

        // MULHSU signed x unsigned.
        run_case(32'hffff_ffff,32'hffff_ffff,1'b1, 1'b0, 1'b1, 32'hffff_ffff);

        // MULHU unsigned x unsigned.
        run_case(32'hffff_ffff,32'hffff_ffff,1'b0, 1'b0, 1'b1, 32'hffff_fffe);
        run_case(32'h8000_0000,32'd2,        1'b0, 1'b0, 1'b1, 32'h0000_0001);

        $display("[MUL-TB] PASS");
        $finish;
    end
endmodule
