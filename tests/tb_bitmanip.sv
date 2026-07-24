`timescale 1ns/1ps

`include "core_defs.sv"

module tb_bitmanip;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic cancel;
    logic valid_i;
    logic ready_i;
    logic [2:0] op;
    logic [31:0] rs1;
    logic [31:0] rs2;
    logic valid_o;
    logic ready_o;
    logic busy_o;
    logic [31:0] result;

    always #5 clk = ~clk;

    bitmanip dut (
        .clk(clk),
        .rst(rst),
        .cancel_i(cancel),
        .valid_i(valid_i),
        .ready_i(ready_i),
        .op_i(op),
        .rs1_val_i(rs1),
        .rs2_val_i(rs2),
        .valid_o(valid_o),
        .ready_o(ready_o),
        .busy_o(busy_o),
        .result_o(result)
    );

    task automatic run_op(
        input logic [2:0] op_i,
        input logic [31:0] rs1_i,
        input logic [31:0] rs2_i,
        input logic [31:0] expected_i
    );
        begin
            @(negedge clk);
            op = op_i;
            rs1 = rs1_i;
            rs2 = rs2_i;
            valid_i = 1'b1;
            @(negedge clk);
            valid_i = 1'b0;
            while (!valid_o) begin
                @(negedge clk);
            end
            if (result !== expected_i) begin
                $fatal(1, "op %0d rs1=%08x rs2=%08x got=%08x expected=%08x",
                       op_i, rs1_i, rs2_i, result, expected_i);
            end
            @(negedge clk);
        end
    endtask

    initial begin
        cancel = 1'b0;
        valid_i = 1'b0;
        ready_i = 1'b1;
        op = `BM_CLZ;
        rs1 = 32'd0;
        rs2 = 32'd0;

        repeat (2) @(negedge clk);
        rst = 1'b0;

        run_op(`BM_CLZ,    32'h0000_1000, 32'd0,        32'd19);
        run_op(`BM_CTZ,    32'h0010_0000, 32'd0,        32'd20);
        run_op(`BM_CPOP,   32'hf0f0_0f0f, 32'd0,        32'd16);
        run_op(`BM_ORC_B,  32'h0001_0080, 32'd0,        32'h00ff_00ff);
        run_op(`BM_ROR,    32'h1234_5678, 32'd8,        32'h7812_3456);
        run_op(`BM_ZEXT_H, 32'habcd_1234, 32'd0,        32'h0000_1234);
        run_op(`BM_CLMUL,  32'h8000_0001, 32'h0000_0003, 32'h8000_0003);
        run_op(`BM_CLMUL,  32'h0000_000f, 32'h0000_0011, 32'h0000_00ff);
        run_op(`BM_XPERM4, 32'h0123_4567, 32'h0123_4567, 32'h7654_3210);
        run_op(`BM_XPERM4, 32'h7654_3210, 32'h7654_3210, 32'h7654_3210);
        run_op(`BM_XPERM4, 32'h7654_3210, 32'hffff_ffff, 32'h0000_0000);

        $display("[BITMANIP-TB] PASS");
        $finish;
    end
endmodule
