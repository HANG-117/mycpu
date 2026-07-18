`timescale 1ns/1ps

module tb_perip_bridge_irom;
    logic clk = 1'b0;
    logic cnt_clk = 1'b0;
    logic rst = 1'b1;
    logic [31:0] perip_addr;
    logic [31:0] perip_wdata;
    logic perip_wen;
    logic [3:0] perip_be;
    logic [31:0] perip_rdata;
    logic dram_req_ready;
    logic dram_rsp_valid;
    logic [31:0] dram_rsp_rdata;
    logic [39:0] virtual_seg_output;
    logic [31:0] virtual_led_output;
    logic irq_soft;
    logic irq_timer;
    logic irq_ext;

    always #5 clk = ~clk;
    always #7 cnt_clk = ~cnt_clk;

    perip_bridge dut (
        .clk(clk),
        .cnt_clk(cnt_clk),
        .rst(rst),
        .perip_addr(perip_addr),
        .perip_wdata(perip_wdata),
        .perip_wen(perip_wen),
        .perip_be(perip_be),
        .perip_rdata(perip_rdata),
        .dram_req_valid(1'b0),
        .dram_req_addr(32'd0),
        .dram_req_write(1'b0),
        .dram_req_wdata(32'd0),
        .dram_req_be(4'd0),
        .dram_req_ready(dram_req_ready),
        .dram_rsp_valid(dram_rsp_valid),
        .dram_rsp_rdata(dram_rsp_rdata),
        .virtual_sw_input(64'd0),
        .virtual_key_input(8'd0),
        .virtual_seg_output(virtual_seg_output),
        .virtual_led_output(virtual_led_output),
        .irq_soft_o(irq_soft),
        .irq_timer_o(irq_timer),
        .irq_ext_o(irq_ext)
    );

    initial begin
        perip_addr = 32'h8000_0004;
        perip_wdata = 32'd0;
        perip_wen = 1'b0;
        perip_be = 4'd0;
        dut.data_irom_inst.mem[1] = 32'hcafe_babe;
        dut.data_irom_inst.mem[2] = 32'h1234_abcd;

        repeat (2) @(posedge clk);
        #1 rst = 1'b0;
        @(posedge clk);
        #1;
        if (perip_rdata !== 32'hcafe_babe)
            $fatal(1, "registered IROM output was %08x", perip_rdata);

        perip_addr = 32'h8000_0008;
        #1;
        if (perip_rdata !== 32'hcafe_babe)
            $fatal(1, "IROM output changed before register edge");
        @(posedge clk);
        #1;
        if (perip_rdata !== 32'h1234_abcd)
            $fatal(1, "second registered IROM output was %08x", perip_rdata);

        $display("[PERIP-IROM-PIPE-TB] PASS");
        $finish;
    end
endmodule
