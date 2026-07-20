`timescale 1ns/1ps

module tb_mul;
    logic        clk;
    logic        rst = 1'b1;
    logic        valid_i;
    logic        ready_i;
    logic [31:0] rs1_val_i;
    logic [31:0] rs2_val_i;
    logic        rs1_signed_i;
    logic        rs2_signed_i;
    logic        sel_high_i;
    wire         valid_o;
    wire         ready_o;
    wire         busy_o;
    wire [31:0]  result_o;

    always #5 clk = ~clk;

    mul dut (
        .clk          (clk),
        .rst          (rst),
        .valid_i      (valid_i),
        .ready_i      (ready_i),
        .rs1_val_i    (rs1_val_i),
        .rs2_val_i    (rs2_val_i),
        .rs1_signed_i (rs1_signed_i),
        .rs2_signed_i (rs2_signed_i),
        .sel_high_i   (sel_high_i),
        .valid_o      (valid_o),
        .ready_o      (ready_o),
        .busy_o       (busy_o),
        .result_o     (result_o)
    );

    function automatic logic [31:0] reference_result(
        input logic [31:0] a,
        input logic [31:0] b,
        input logic        a_signed,
        input logic        b_signed,
        input logic        high
    );
        logic signed [63:0] lhs;
        logic signed [63:0] rhs;
        logic signed [63:0] product;
        begin
            lhs = a_signed ? {{32{a[31]}}, a} : {32'd0, a};
            rhs = b_signed ? {{32{b[31]}}, b} : {32'd0, b};
            product = lhs * rhs;
            reference_result = high ? product[63:32] : product[31:0];
        end
    endfunction

    task automatic run_case(
        input logic [31:0] a,
        input logic [31:0] b,
        input logic        a_signed,
        input logic        b_signed,
        input logic        high
    );
        logic [31:0] expected;
        logic [31:0] held_result;
        integer expected_latency;
        integer latency;
        begin
            expected = reference_result(a, b, a_signed, b_signed, high);
            expected_latency = (high && (a_signed || b_signed)) ? 4 : 3;

            while (!ready_o) @(negedge clk);
            rs1_val_i    = a;
            rs2_val_i    = b;
            rs1_signed_i = a_signed;
            rs2_signed_i = b_signed;
            sel_high_i   = high;
            valid_i      = 1'b1;

            @(posedge clk);
            @(negedge clk);
            valid_i = 1'b0;

            latency = 0;
            while (!valid_o) begin
                @(posedge clk);
                latency = latency + 1;
                if (latency > 8)
                    $fatal(1, "MUL timeout a=%08x b=%08x", a, b);
                @(negedge clk);
            end

            if (latency != expected_latency)
                $fatal(1,
                       "Unexpected MUL latency=%0d expected=%0d high=%0d s1=%0d s2=%0d",
                       latency, expected_latency, high, a_signed, b_signed);
            if (result_o !== expected)
                $fatal(1,
                       "MUL mismatch a=%08x b=%08x s1=%0d s2=%0d high=%0d got=%08x expected=%08x",
                       a, b, a_signed, b_signed, high, result_o, expected);

            // The response must remain stable while the downstream stage is
            // blocked, independent of changes on the request inputs.
            held_result = result_o;
            ready_i = 1'b0;
            rs1_val_i = ~a;
            rs2_val_i = ~b;
            repeat (2) begin
                @(posedge clk);
                @(negedge clk);
                if (!valid_o || result_o !== held_result)
                    $fatal(1, "MUL response changed under backpressure");
            end

            ready_i = 1'b1;
            @(posedge clk);
            @(negedge clk);
            if (!ready_o || busy_o)
                $fatal(1, "MUL did not return to IDLE after response handshake");
        end
    endtask

    integer i;
    initial begin
        clk          = 1'b0;
        valid_i      = 1'b0;
        ready_i      = 1'b1;
        rs1_val_i    = 32'd0;
        rs2_val_i    = 32'd0;
        rs1_signed_i = 1'b0;
        rs2_signed_i = 1'b0;
        sel_high_i   = 1'b0;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        run_case(32'd6,          32'd7,          1'b0, 1'b0, 1'b0);
        run_case(32'd100,        -32'sd3,        1'b0, 1'b0, 1'b0);
        run_case(-32'sd12,       -32'sd5,        1'b0, 1'b0, 1'b0);
        run_case(32'h0001_0000,  32'h0001_0000,  1'b0, 1'b0, 1'b0);
        run_case(32'h0001_0000,  32'h0001_0000,  1'b0, 1'b0, 1'b1);
        run_case(32'hffff_ffff,  32'hffff_ffff,  1'b0, 1'b0, 1'b1);
        run_case(32'h8000_0000,  32'd2,          1'b1, 1'b1, 1'b1);
        run_case(32'hffff_fffe,  32'hffff_ffff,  1'b1, 1'b0, 1'b1);
        run_case(32'h7fff_ffff,  32'h7fff_ffff,  1'b1, 1'b1, 1'b1);
        run_case(32'hffff_ffff,  32'hffff_ffff,  1'b1, 1'b1, 1'b1);

        for (i = 0; i < 200; i = i + 1) begin
            run_case($urandom, $urandom, 1'b0, 1'b0, 1'b0); // MUL
            run_case($urandom, $urandom, 1'b1, 1'b1, 1'b1); // MULH
            run_case($urandom, $urandom, 1'b1, 1'b0, 1'b1); // MULHSU
            run_case($urandom, $urandom, 1'b0, 1'b0, 1'b1); // MULHU
        end

        $display("[MUL-TB] PASS directed=10 randomized=800 latency=MUL/MULHU:3 MULH/MULHSU:4");
        $finish;
    end
endmodule
