`timescale 1ns/1ps

module tb_bram_enable;
    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic        ena;
    logic [3:0]  wea;
    logic [15:0] addra;
    logic [31:0] dina;
    logic [31:0] douta;

    BRAM dut (
        .clka  (clk),
        .ena   (ena),
        .wea   (wea),
        .addra (addra),
        .dina  (dina),
        .douta (douta)
    );

    initial begin
        ena   = 1'b0;
        wea   = 4'b0000;
        addra = 16'd0;
        dina  = 32'd0;
        dut.mem[0] = 32'h1122_3344;
        dut.mem[1] = 32'h5566_7788;

        // Seed a known output value, then launch a read of word 0.
        dut.read_data_s0 = 32'ha5a5_5a5a;
        dut.douta = 32'hc3c3_3c3c;
        @(negedge clk);
        ena = 1'b1;
        addra = 16'd0;
        @(posedge clk);
        #1;
        if (douta !== 32'ha5a5_5a5a)
            $fatal(1, "first enabled edge did not advance the prior stage");

        // Dropping ENA must hold the primitive output register.  The word 0
        // read cannot drain until a second enabled edge occurs.
        @(negedge clk);
        ena = 1'b0;
        @(posedge clk);
        #1;
        if (douta !== 32'ha5a5_5a5a)
            $fatal(1, "douta changed while ena was low");

        @(negedge clk);
        ena = 1'b1;
        addra = 16'd1;
        @(posedge clk);
        #1;
        if (douta !== 32'h1122_3344)
            $fatal(1, "second enabled edge did not drain word 0");

        // With ENA held high, consecutive reads remain fully pipelined.
        @(negedge clk);
        addra = 16'd0;
        @(posedge clk);
        #1;
        if (douta !== 32'h5566_7788)
            $fatal(1, "consecutive enabled read did not return word 1");

        $display("[BRAM-ENABLE-TB] PASS");
        $finish;
    end
endmodule
