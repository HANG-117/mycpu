`timescale 1ns/1ps

import cpu_ex_pkg::*;
import cpu_mem_pkg::*;

module tb_mem_stage_bram;
    localparam logic [31:0] BASE = 32'h8010_0000;

    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    logic ex_valid;
    logic request_enable;
    logic store_enable;
    logic probe_valid;
    logic [31:0] probe_addr;
    ex_mem_data_t data_i;
    ex_mem_ctrl_t ctrl_i;
    mem_wb_data_t data_o;
    mem_wb_ctrl_t ctrl_o;

    wire [31:0] perip_addr;
    wire [31:0] perip_wdata;
    wire perip_wen;
    wire [3:0] perip_be;
    logic [31:0] perip_rdata;

    logic dram_req_valid;
    logic [31:0] dram_req_addr;
    logic dram_req_write;
    logic [31:0] dram_req_wdata;
    logic [3:0] dram_req_be;
    logic dram_req_ready;
    logic dram_rsp_valid;
    logic [31:0] dram_rsp_rdata;
    wire mem_stall;
    wire mem_allowin;
    logic load_fwd_valid;
    logic [4:0] load_fwd_rd;
    logic [31:0] load_fwd_data;

    mem_stage dut (
        .clk(clk), .rst(rst),
        .ex_mem_valid_i(ex_valid),
        .request_enable_i(request_enable),
        .store_enable_i(store_enable),
        .dram_probe_valid_i(probe_valid),
        .dram_probe_addr_i(probe_addr),
        .data_i(data_i), .ctrl_i(ctrl_i),
        .data_o(data_o), .ctrl_o(ctrl_o),
        .perip_addr_o(perip_addr),
        .perip_wdata_o(perip_wdata),
        .perip_wen_o(perip_wen),
        .perip_wea_o(perip_be),
        .perip_rdata_i(perip_rdata),
        .dram_req_valid_o(dram_req_valid),
        .dram_req_addr_o(dram_req_addr),
        .dram_req_write_o(dram_req_write),
        .dram_req_wdata_o(dram_req_wdata),
        .dram_req_be_o(dram_req_be),
        .dram_req_ready_i(dram_req_ready),
        .dram_rsp_valid_i(dram_rsp_valid),
        .dram_rsp_rdata_i(dram_rsp_rdata),
        .dcache_load_hit_o(), .dcache_load_miss_o(),
        .dcache_store_hit_o(), .dcache_store_miss_o(),
        .dcache_refill_wait_o(),
        .load_fwd_valid_o(load_fwd_valid),
        .load_fwd_rd_o(load_fwd_rd),
        .load_fwd_data_o(load_fwd_data),
        .mem_stall_o(mem_stall),
        .allowin_o(mem_allowin)
    );

    dram_backend mem (
        .clk(clk), .rst(rst),
        .req_valid_i(dram_req_valid),
        .req_addr_i(dram_req_addr),
        .req_write_i(dram_req_write),
        .req_wdata_i(dram_req_wdata),
        .req_be_i(dram_req_be),
        .req_ready_o(dram_req_ready),
        .rsp_valid_o(dram_rsp_valid),
        .rsp_rdata_o(dram_rsp_rdata)
    );

    task automatic clear_mem_packet;
        begin
            ex_valid = 1'b0;
            data_i = '0;
            ctrl_i = '0;
        end
    endtask

    task automatic set_load(
        input logic [31:0] addr,
        input logic [1:0] size,
        input logic is_unsigned,
        input logic [4:0] rd
    );
        begin
            data_i = '0;
            ctrl_i = '0;
            data_i.alu_result = addr;
            data_i.rd = rd;
            ctrl_i.load = 1'b1;
            ctrl_i.rd_valid = 1'b1;
            ctrl_i.wb_sel = 3'b001;
            ctrl_i.mem_size = size;
            ctrl_i.mem_unsigned = is_unsigned;
            ex_valid = 1'b1;
        end
    endtask

    task automatic set_store(
        input logic [31:0] addr,
        input logic [31:0] wdata,
        input logic [1:0] size
    );
        begin
            data_i = '0;
            ctrl_i = '0;
            data_i.alu_result = addr;
            data_i.rs2_val = wdata;
            ctrl_i.store = 1'b1;
            ctrl_i.mem_size = size;
            ex_valid = 1'b1;
        end
    endtask

    initial begin
        ex_valid = 1'b0;
        request_enable = 1'b1;
        store_enable = 1'b1;
        probe_valid = 1'b0;
        probe_addr = 32'd0;
        data_i = '0;
        ctrl_i = '0;
        perip_rdata = 32'h1357_2468;

        #1;
        mem.u_bram.mem[0] = 32'h1234_5678;
        mem.u_bram.mem[1] = 32'h89ab_cdef;
        repeat (3) @(posedge clk);
        @(negedge clk) rst = 1'b0;

        // A killed younger load in MEM must not hold the older trap boundary.
        request_enable = 1'b0;
        set_load(BASE, 2'b10, 1'b0, 5'd3);
        #1;
        if (dram_req_valid || mem_stall)
            $fatal(1, "killed load issued a non-speculative request or stalled");
        clear_mem_packet();
        request_enable = 1'b1;

        // EX2 read at one edge, matching MEM data/valid immediately afterwards.
        probe_addr = BASE;
        probe_valid = 1'b1;
        #1;
        if (!dram_req_valid || dram_req_write || dram_req_addr != BASE)
            $fatal(1, "EX2 load was not presented to direct BRAM");
        @(posedge clk); #1;
        probe_valid = 1'b0;
        set_load(BASE, 2'b10, 1'b0, 5'd5);
        #1;
        if (!dram_rsp_valid || mem_stall || data_o.dram_rdata !== 32'h1234_5678)
            $fatal(1, "one-clock load response mismatch %08x", data_o.dram_rdata);
        if (!load_fwd_valid || load_fwd_rd != 5'd5 ||
            load_fwd_data !== 32'h1234_5678)
            $fatal(1, "one-clock load was not forwardable");

        // Back-to-back loads must sustain one result per cycle.
        probe_addr = BASE + 32'd4;
        probe_valid = 1'b1;
        #1;
        if (mem_stall || !dram_req_valid || dram_req_write)
            $fatal(1, "back-to-back load request was not accepted");
        @(posedge clk); #1;
        probe_valid = 1'b0;
        set_load(BASE + 32'd4, 2'b01, 1'b0, 5'd6);
        #1;
        if (mem_stall || data_o.dram_rdata !== 32'h89ab_cdef)
            $fatal(1, "back-to-back load returned %08x", data_o.dram_rdata);
        if (!load_fwd_valid || load_fwd_data !== 32'hffff_cdef)
            $fatal(1, "halfword load formatting failed: %08x", load_fwd_data);

        // MMIO loads use the peripheral value even though the harmless EX2
        // speculative read also exercised the BRAM address port.
        clear_mem_packet();
        probe_addr = 32'h8020_0040;
        probe_valid = 1'b1;
        @(posedge clk); #1;
        probe_valid = 1'b0;
        set_load(32'h8020_0040, 2'b10, 1'b0, 5'd7);
        #1;
        if (mem_stall || load_fwd_data !== 32'h1357_2468)
            $fatal(1, "MMIO load did not bypass BRAM data");

        // A killed store must have no architectural side effect.
        @(negedge clk);
        probe_valid = 1'b0;
        set_store(BASE, 32'hdead_beef, 2'b10);
        store_enable = 1'b0;
        #1;
        if (dram_req_valid || perip_wen)
            $fatal(1, "killed store escaped precise MEM gating");
        clear_mem_packet();
        store_enable = 1'b1;

        // Precise store and a younger load share one port.  The store fires
        // once, the pipe holds for one cycle, then the load read is accepted.
        @(negedge clk);
        set_store(BASE, 32'ha5a5_5a5a, 2'b10);
        probe_addr = BASE + 32'd4;
        probe_valid = 1'b1;
        #1;
        if (!dram_req_valid || !dram_req_write || !mem_stall || mem_allowin)
            $fatal(1, "store/load conflict was not serialized");
        @(posedge clk); #1;
        if (!dram_req_valid || dram_req_write || mem_stall || !mem_allowin)
            $fatal(1, "held younger load was not accepted after store");
        @(posedge clk); #1;
        probe_valid = 1'b0;
        set_load(BASE + 32'd4, 2'b10, 1'b0, 5'd8);
        #1;
        if (mem_stall || data_o.dram_rdata !== 32'h89ab_cdef)
            $fatal(1, "serialized load response mismatch");

        // Read the just-written location on the following access.
        clear_mem_packet();
        probe_addr = BASE;
        probe_valid = 1'b1;
        @(posedge clk); #1;
        probe_valid = 1'b0;
        set_load(BASE, 2'b10, 1'b0, 5'd9);
        #1;
        if (mem_stall || load_fwd_data !== 32'ha5a5_5a5a)
            $fatal(1, "store data was not visible to following load: %08x",
                   load_fwd_data);

        $display("[MEM-BRAM-TB] PASS");
        $finish;
    end
endmodule
