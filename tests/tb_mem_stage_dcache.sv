`timescale 1ns/1ps

import cpu_ex_pkg::*;
import cpu_mem_pkg::*;

module tb_mem_stage_dcache;
    localparam logic [31:0] BASE = 32'h8010_0000;

    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    logic ex_valid;
    logic request_enable;
    logic store_enable;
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
    logic load_fwd_valid;
    logic [31:0] load_fwd_data;
    wire mem_stall;
    logic early_lookup_valid;
    logic [31:0] early_lookup_addr;
    logic early_lookup_hit;
    logic [31:0] early_lookup_rdata;

    mem_stage dut (
        .clk(clk), .rst(rst),
        .ex_mem_valid_i(ex_valid),
        .request_enable_i(request_enable),
        .store_enable_i(store_enable),
        .data_i(data_i), .ctrl_i(ctrl_i),
        .early_lookup_valid_i(early_lookup_valid),
        .early_lookup_addr_i(early_lookup_addr),
        .early_lookup_hit_o(early_lookup_hit),
        .early_lookup_rdata_o(early_lookup_rdata),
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
        .load_fwd_data_o(load_fwd_data),
        .mem_stall_o(mem_stall)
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

    task automatic start_load(input logic [31:0] addr);
        begin
            data_i = '0;
            ctrl_i = '0;
            data_i.alu_result = addr;
            early_lookup_addr = addr;
            early_lookup_valid = 1'b1;
            #1;
            data_i.dcache_lookup_hit = early_lookup_hit;
            data_i.load_result = early_lookup_rdata;
            ctrl_i.load = 1'b1;
            ctrl_i.rd_valid = 1'b1;
            ctrl_i.wb_sel = 3'b001;
            ctrl_i.mem_size = 2'b10;
            ex_valid = 1'b1;
        end
    endtask

    initial begin
        ex_valid = 1'b0;
        request_enable = 1'b1;
        store_enable = 1'b1;
        data_i = '0;
        ctrl_i = '0;
        perip_rdata = 32'h1357_2468;
        early_lookup_valid = 1'b0;
        early_lookup_addr = BASE;

        #1 mem.u_bram.mem[0] = 32'h1234_5678;
        repeat (3) @(posedge clk);
        @(negedge clk) rst = 1'b0;

        // Models an older WB trap candidate: a younger DRAM load must neither
        // start a refill nor create an LSU stall that could block the trap.
        request_enable = 1'b0;
        start_load(BASE);
        #1;
        if (dram_req_valid || mem_stall)
            $fatal(1, "killed younger load started a request or stalled WB");
        @(posedge clk); #1 ex_valid = 1'b0;
        request_enable = 1'b1;

        start_load(BASE);
        #1;
        if (!mem_stall) $fatal(1, "cold load did not stall");
        while (mem_stall) @(negedge clk);
        if (data_o.dram_rdata !== 32'h1234_5678)
            $fatal(1, "cold load returned %08x", data_o.dram_rdata);
        if (data_o.wb_value !== 32'h1234_5678)
            $fatal(1, "cold load registered WB value was %08x", data_o.wb_value);
        if (!load_fwd_valid || load_fwd_data !== 32'h1234_5678)
            $fatal(1, "cold load did not produce forward data");
        @(posedge clk); #1 ex_valid = 1'b0;

        // The same trap candidate must suppress an uncached/MMIO store side
        // effect as well as a cached DRAM store.
        @(negedge clk);
        data_i = '0;
        ctrl_i = '0;
        data_i.alu_result = 32'h8020_0040;
        data_i.rs2_val = 32'hffff_ffff;
        ctrl_i.store = 1'b1;
        ctrl_i.mem_size = 2'b10;
        early_lookup_addr = data_i.alu_result;
        early_lookup_valid = 1'b1;
        #1 data_i.dcache_lookup_hit = early_lookup_hit;
        ex_valid = 1'b1;
        store_enable = 1'b0;
        #1;
        if (perip_wen || dram_req_valid)
            $fatal(1, "killed younger MMIO store produced a side effect");
        @(posedge clk); #1 ex_valid = 1'b0;
        store_enable = 1'b1;

        @(negedge clk);
        start_load(BASE);
        #1;
        if (mem_stall || data_o.dram_rdata !== 32'h1234_5678)
            $fatal(1, "cache hit was not zero-stall");
        if (data_o.wb_value !== 32'h1234_5678)
            $fatal(1, "cache-hit WB value was %08x", data_o.wb_value);
        if (!load_fwd_valid || load_fwd_data !== 32'h1234_5678)
            $fatal(1, "cache hit did not produce forward data");
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        start_load(32'h8020_0040);
        #1;
        if (mem_stall || dram_req_valid || data_o.perip_rdata !== 32'h1357_2468)
            $fatal(1, "MMIO load entered DCache or stalled");
        if (data_o.wb_value !== 32'h1357_2468)
            $fatal(1, "MMIO load WB value was %08x", data_o.wb_value);
        if (load_fwd_valid)
            $fatal(1, "MMIO load incorrectly produced DCache forward data");
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        perip_rdata = 32'hcafe_babe;
        start_load(32'h8000_0004);
        data_i.pc = 32'h8000_0100;
        data_i.instr = 32'h0000_2083;
        data_i.rd = 5'd1;
        #1;
        if (!mem_stall || dram_req_valid || load_fwd_valid)
            $fatal(1, "IROM load did not enter one-cycle slow path");
        @(posedge clk);
        #1;
        if (mem_stall)
            $fatal(1, "IROM load stalled for more than one cycle");
        if (data_o.perip_rdata !== 32'hcafe_babe || data_o.wb_value !== 32'hcafe_babe)
            $fatal(1, "IROM load used %08x/%08x instead of registered data",
                   data_o.perip_rdata, data_o.wb_value);
        if (load_fwd_valid)
            $fatal(1, "IROM load incorrectly produced DCache forward data");
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        perip_rdata = 32'h1234_abcd;
        start_load(32'h8000_0004);
        data_i.pc = 32'h8000_0200;
        data_i.instr = 32'h0000_2283;
        data_i.rd = 5'd5;
        #1;
        if (!mem_stall)
            $fatal(1, "consecutive IROM load did not restart its wait cycle");
        @(posedge clk);
        #1;
        if (mem_stall || data_o.wb_value !== 32'h1234_abcd)
            $fatal(1, "second IROM load did not use its own registered data");
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        data_i = '0;
        ctrl_i = '0;
        data_i.alu_result = BASE;
        data_i.rs2_val = 32'ha5a5_5a5a;
        ctrl_i.store = 1'b1;
        ctrl_i.mem_size = 2'b10;
        early_lookup_addr = BASE;
        early_lookup_valid = 1'b1;
        #1 data_i.dcache_lookup_hit = early_lookup_hit;
        ex_valid = 1'b1;
        store_enable = 1'b0;
        #1;
        if (dram_req_valid || perip_wen)
            $fatal(1, "held store produced a side effect");
        repeat (2) @(posedge clk);
        @(negedge clk);
        store_enable = 1'b1;
        #1;
        if (mem_stall || !dram_req_valid || !dram_req_write)
            $fatal(1, "write-through store was not accepted");
        if (!early_lookup_hit || early_lookup_rdata !== 32'ha5a5_5a5a)
            $fatal(1, "same-cycle MEM store -> EX2 lookup bypass failed");
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        start_load(BASE);
        #1;
        if (mem_stall || data_o.dram_rdata !== 32'ha5a5_5a5a)
            $fatal(1, "store-hit data was not visible to next load");
        if (data_o.wb_value !== 32'ha5a5_5a5a)
            $fatal(1, "store-hit next-load WB value was %08x", data_o.wb_value);
        if (!load_fwd_valid || load_fwd_data !== 32'ha5a5_5a5a)
            $fatal(1, "store-hit next load did not produce forward data");

        $display("[MEM-DCACHE-TB] PASS");
        $finish;
    end
endmodule
