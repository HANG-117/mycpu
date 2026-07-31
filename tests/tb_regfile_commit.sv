`timescale 1ns/1ps

module tb_regfile_commit;

    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic        rd0_wen;
    logic [4:0]  rd0_addr;
    logic [31:0] rd0_data;
    logic        rd1_wen;
    logic [4:0]  rd1_addr;
    logic [31:0] rd1_data;
    logic        rd2_wen;
    logic [4:0]  rd2_addr;
    logic [31:0] rd2_data;
    logic [4:0]  rs1_addr;
    logic [4:0]  rs2_addr;
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;

    regfile dut (
        .clk            (clk),
        .reg_rd0_wen    (rd0_wen),
        .reg_rd0_addr   (rd0_addr),
        .reg_rd0_wdata  (rd0_data),
        .reg_rd1_wen    (rd1_wen),
        .reg_rd1_addr   (rd1_addr),
        .reg_rd1_wdata  (rd1_data),
        .reg_rd2_wen    (rd2_wen),
        .reg_rd2_addr   (rd2_addr),
        .reg_rd2_wdata  (rd2_data),
        .reg_rs1_addr   (rs1_addr),
        .reg_rs2_addr   (rs2_addr),
        .reg_rs1_rdata  (rs1_data),
        .reg_rs2_rdata  (rs2_data)
    );

    task automatic clear_writes;
        begin
            rd0_wen = 1'b0;
            rd1_wen = 1'b0;
            rd2_wen = 1'b0;
            rd0_addr = '0;
            rd1_addr = '0;
            rd2_addr = '0;
            rd0_data = '0;
            rd1_data = '0;
            rd2_data = '0;
        end
    endtask

    initial begin
        clear_writes();
        rs1_addr = 5'd0;
        rs2_addr = 5'd0;

        // Two independent ROB retirement lanes must both write.
        @(negedge clk);
        rd0_wen  = 1'b1;
        rd0_addr = 5'd5;
        rd0_data = 32'h1111_0005;
        rd1_wen  = 1'b1;
        rd1_addr = 5'd6;
        rd1_data = 32'h2222_0006;
        rs1_addr = 5'd5;
        rs2_addr = 5'd6;
        #1;
        if (rs1_data != rd0_data || rs2_data != rd1_data)
            $fatal(1, "dual retirement write-through failed");
        @(posedge clk);
        #1;
        clear_writes();
        if (rs1_data != 32'h1111_0005 || rs2_data != 32'h2222_0006)
            $fatal(1, "dual retirement writes were not stored");

        // If two consecutive retired instructions target the same rd, the
        // younger lane1 value is architectural.
        @(negedge clk);
        rd0_wen  = 1'b1;
        rd0_addr = 5'd7;
        rd0_data = 32'haaaa_0007;
        rd1_wen  = 1'b1;
        rd1_addr = 5'd7;
        rd1_data = 32'hbbbb_0007;
        rs1_addr = 5'd7;
        #1;
        if (rs1_data != 32'hbbbb_0007)
            $fatal(1, "lane1 did not override older lane0 write-through");
        @(posedge clk);
        #1;
        clear_writes();
        if (rs1_data != 32'hbbbb_0007)
            $fatal(1, "lane1 did not override older lane0 stored write");

        // During the temporary old-WB interrupt boundary, port2 is the current
        // (youngest) committed instruction and therefore has highest priority.
        @(negedge clk);
        rd0_wen  = 1'b1;
        rd0_addr = 5'd8;
        rd0_data = 32'h1000_0008;
        rd1_wen  = 1'b1;
        rd1_addr = 5'd8;
        rd1_data = 32'h2000_0008;
        rd2_wen  = 1'b1;
        rd2_addr = 5'd8;
        rd2_data = 32'h3000_0008;
        rs1_addr = 5'd8;
        #1;
        if (rs1_data != 32'h3000_0008)
            $fatal(1, "interrupt bridge did not have youngest priority");
        @(posedge clk);
        #1;
        clear_writes();
        if (rs1_data != 32'h3000_0008)
            $fatal(1, "interrupt bridge priority was not stored");

        // No port may modify x0.
        @(negedge clk);
        rd0_wen = 1'b1;
        rd0_addr = 5'd0;
        rd0_data = 32'hffff_0000;
        rd1_wen = 1'b1;
        rd1_addr = 5'd0;
        rd1_data = 32'heeee_0000;
        rd2_wen = 1'b1;
        rd2_addr = 5'd0;
        rd2_data = 32'hdddd_0000;
        rs1_addr = 5'd0;
        #1;
        if (rs1_data != 32'd0)
            $fatal(1, "write-through changed x0");
        @(posedge clk);
        #1;
        clear_writes();
        if (rs1_data != 32'd0)
            $fatal(1, "stored write changed x0");

        $display("[REGFILE COMMIT TEST PASS] dual retirement and IRQ priority");
        $finish;
    end

endmodule
