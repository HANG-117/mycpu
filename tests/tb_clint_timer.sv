`timescale 1ns/1ps

module tb_clint_timer;
    localparam logic [31:0] MTIME_ADDR = 32'h0200_BFF8;

    logic clk;
    logic rst;
    logic [63:0] time_counter_i;
    logic [31:0] bus_addr_i;
    logic [31:0] bus_wdata_i;
    logic bus_we_i;
    logic [3:0] bus_be_i;
    logic [31:0] bus_rdata_o;
    logic bus_hit_o;
    logic msip_o;
    logic mtip_o;

    clint_timer dut (.*);

    always #5 clk = ~clk;

    task automatic tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        time_counter_i = 64'd100;
        bus_addr_i = MTIME_ADDR;
        bus_wdata_i = 32'd0;
        bus_we_i = 1'b0;
        bus_be_i = 4'hf;

        tick();
        rst = 1'b0;
        tick();

        // Consecutive low/high writes must be merged in the registered command
        // bank even though the first command is applied one cycle later.
        bus_we_i = 1'b1;
        bus_addr_i = MTIME_ADDR;
        bus_wdata_i = 32'h89ab_cdef;
        tick();

        bus_addr_i = MTIME_ADDR + 32'd4;
        bus_wdata_i = 32'h0123_4567;
        tick();

        bus_we_i = 1'b0;
        tick();

        bus_addr_i = MTIME_ADDR;
        #1;
        if (bus_rdata_o !== 32'h89ab_cdef)
            $fatal(1, "registered MTIME low write mismatch: %08h", bus_rdata_o);
        bus_addr_i = MTIME_ADDR + 32'd4;
        #1;
        if (bus_rdata_o !== 32'h0123_4567)
            $fatal(1, "registered MTIME high write mismatch: %08h", bus_rdata_o);

        // The offset must retain the programmed value on subsequent platform
        // counter updates.
        time_counter_i = 64'd101;
        tick();
        bus_addr_i = MTIME_ADDR;
        #1;
        if (bus_rdata_o !== 32'h89ab_cdf0)
            $fatal(1, "MTIME offset did not track platform counter: %08h",
                   bus_rdata_o);

        $display("[CLINT-TIMER-TB] PASS");
        $finish;
    end
endmodule
