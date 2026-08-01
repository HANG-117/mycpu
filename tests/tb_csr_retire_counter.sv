`timescale 1ns/1ps

import cpu_csr_pkg::*;

module tb_csr_retire_counter;

    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    logic [11:0] csr_raddr;
    logic [31:0] csr_rdata;
    logic        csr_illegal;
    logic        csr_we;
    logic [11:0] csr_waddr;
    logic [31:0] csr_wdata;
    logic [1:0]  retire_count;
    logic [31:0] mtvec;
    logic [31:0] mepc;
    logic        irq_pending;
    logic [31:0] irq_cause;
    logic [1:0]  current_priv;

    csr_file dut (
        .clk            (clk),
        .rst            (rst),
        .csr_raddr_i    (csr_raddr),
        .csr_rdata_o    (csr_rdata),
        .csr_illegal_o  (csr_illegal),
        .csr_we_i       (csr_we),
        .csr_waddr_i    (csr_waddr),
        .csr_wdata_i    (csr_wdata),
        .trap_enter_i   (1'b0),
        .trap_is_irq_i  (1'b0),
        .trap_pc_i      (32'b0),
        .trap_cause_i   (32'b0),
        .trap_tval_i    (32'b0),
        .mret_i         (1'b0),
        .retire_count_i (retire_count),
        .msip_i         (1'b0),
        .mtip_i         (1'b0),
        .meip_i         (1'b0),
        .mtvec_o        (mtvec),
        .mepc_o         (mepc),
        .irq_pending_o  (irq_pending),
        .irq_cause_o    (irq_cause),
        .current_priv_o (current_priv)
    );

    task automatic check_counter(
        input logic [11:0] addr,
        input logic [31:0] expected,
        input string       label
    );
        begin
            csr_raddr = addr;
            #1;
            if (csr_illegal || csr_rdata != expected)
                $fatal(1, "%s expected=0x%08h actual=0x%08h illegal=%0b",
                       label, expected, csr_rdata, csr_illegal);
        end
    endtask

    task automatic clock_inputs;
        begin
            @(posedge clk);
            #1;
            retire_count = 2'd0;
            csr_we = 1'b0;
        end
    endtask

    initial begin
        csr_raddr = CSR_MINSTRET;
        csr_we = 1'b0;
        csr_waddr = '0;
        csr_wdata = '0;
        retire_count = 2'd0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        check_counter(CSR_MINSTRET, 32'd0, "reset minstret");

        // One accepted retirement increments by one.
        retire_count = 2'd1;
        clock_inputs();
        check_counter(CSR_MINSTRET, 32'd1, "single retirement");

        // A dual-retirement edge increments by two, not merely by one cycle.
        @(negedge clk);
        retire_count = 2'd2;
        clock_inputs();
        check_counter(CSR_MINSTRET, 32'd3, "dual retirement");

        // No accepted instruction (including a synchronous exception) does
        // not change minstret.
        @(negedge clk);
        retire_count = 2'd0;
        clock_inputs();
        check_counter(CSR_MINSTRET, 32'd3, "zero retirement");

        // An explicit CSR write has priority over the automatic increment on
        // the same edge, preserving the existing CSR-file update convention.
        @(negedge clk);
        retire_count = 2'd2;
        csr_we = 1'b1;
        csr_waddr = CSR_MINSTRET;
        csr_wdata = 32'hffff_fffe;
        clock_inputs();
        check_counter(CSR_MINSTRET, 32'hffff_fffe,
                      "explicit write priority");

        // Two retirements must carry into MINSTRETH on RV32.
        @(negedge clk);
        retire_count = 2'd2;
        clock_inputs();
        check_counter(CSR_MINSTRET, 32'h0000_0000, "low word carry");
        check_counter(CSR_MINSTRETH, 32'h0000_0001, "high word carry");

        $display("[CSR RETIRE COUNTER TEST PASS] 0/1/2 accepted retirements");
        $finish;
    end

endmodule
