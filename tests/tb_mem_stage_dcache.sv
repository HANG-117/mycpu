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
    wire perip_ren;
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
    logic downstream_ready;
    logic [31:0] load_rdata_forward;

    mem_stage dut (
        .clk(clk), .rst(rst),
        .ex_mem_valid_i(ex_valid),
        .request_enable_i(request_enable),
        .store_enable_i(store_enable),
        .downstream_ready_i(downstream_ready),
        .early_probe_valid_i(1'b0),
        .early_probe_addr_i(32'b0),
        .early_probe_hit_o(),
        .early_probe_rdata_o(),
        .diag_r0_valid_i(1'b0),
        .diag_r4_valid_i(1'b0),
        .diag_r0_i(32'b0),
        .diag_r4_i(32'b0),
        .data_i(data_i), .ctrl_i(ctrl_i),
        .data_o(data_o), .ctrl_o(ctrl_o),
        .result_valid_o(),
        .result_forward_valid_o(),
        .load_rdata_forward_o(load_rdata_forward),
        .perip_addr_o(perip_addr),
        .perip_wdata_o(perip_wdata),
        .perip_wen_o(perip_wen),
        .perip_ren_o(perip_ren),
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
        .mem_stall_o(mem_stall),
        .allowin_o()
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

    task automatic set_addr_sideband(input logic [31:0] addr);
        begin
            data_i.alu_result   = addr;
            data_i.addr_offset  = addr[1:0];
            data_i.dcache_index = addr[11:4];
            data_i.dcache_tag   = addr[17:12];
            data_i.dcache_word  = addr[3:2];
            data_i.l0_index     = addr[7:2] ^ addr[13:8];
            data_i.l0_tag       = addr[17:8];
            data_i.is_dram      = (addr[31:18] == 14'h2004);
        end
    endtask

    task automatic start_load(input logic [31:0] addr);
        begin
            data_i = '0;
            ctrl_i = '0;
            set_addr_sideband(addr);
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
        downstream_ready = 1'b1;
        data_i = '0;
        ctrl_i = '0;
        perip_rdata = 32'h1357_2468;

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
        if (load_rdata_forward !== 32'h1234_5678 ||
            data_o.wb_value !== 32'h1234_5678)
            $fatal(1, "cold load returned raw=%08x wb=%08x",
                   load_rdata_forward, data_o.wb_value);
        @(posedge clk); #1 ex_valid = 1'b0;

        // The same trap candidate must suppress an uncached/MMIO store side
        // effect as well as a cached DRAM store.
        @(negedge clk);
        data_i = '0;
        ctrl_i = '0;
        set_addr_sideband(32'h8020_0040);
        data_i.rs2_val = 32'hffff_ffff;
        ctrl_i.store = 1'b1;
        ctrl_i.mem_size = 2'b10;
        ex_valid = 1'b1;
        store_enable = 1'b0;
        #1;
        if (perip_wen || (dram_req_valid && dram_req_write))
            $fatal(1, "killed younger MMIO store produced a side effect");
        @(posedge clk); #1 ex_valid = 1'b0;
        store_enable = 1'b1;

        @(negedge clk);
        start_load(BASE);
        #1;
        // The large main cache deliberately returns through its registered
        // response state.  The EX2 L0 probe supplies the zero-stall common
        // case in the integrated core; this standalone MEM request exercises
        // the safe one-cycle fallback.
        if (!mem_stall)
            $fatal(1, "registered cache-hit response did not hold MEM");
        while (mem_stall) @(negedge clk);
        if (load_rdata_forward !== 32'h1234_5678 ||
            data_o.wb_value !== 32'h1234_5678)
            $fatal(1, "cache hit returned raw=%08x wb=%08x",
                   load_rdata_forward, data_o.wb_value);
        @(posedge clk); #1 ex_valid = 1'b0;

        // Merely presenting RXDATA on the address bus is not an MMIO read and
        // must never consume a UART FIFO byte.
        @(negedge clk);
        data_i = '0;
        ctrl_i = '0;
        set_addr_sideband(32'h8020_0064);
        ex_valid = 1'b1;
        #1;
        if (perip_ren)
            $fatal(1, "UART RXDATA address without a load asserted perip_ren");
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        start_load(32'h8020_0064);
        #1;
        if (!mem_stall || dram_req_valid || perip_ren)
            $fatal(1, "MMIO load was not isolated by its capture cycle");
        @(negedge clk); #1;
        if (mem_stall || data_o.wb_value !== 32'h1357_2468)
            $fatal(1, "registered MMIO load returned %08x", data_o.wb_value);
        if (!perip_ren)
            $fatal(1, "completing UART RXDATA load did not assert perip_ren");
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        data_i = '0;
        ctrl_i = '0;
        set_addr_sideband(BASE);
        data_i.rs2_val = 32'ha5a5_5a5a;
        ctrl_i.store = 1'b1;
        ctrl_i.mem_size = 2'b10;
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
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        start_load(BASE);
        #1;
        while (mem_stall) @(negedge clk);
        if (load_rdata_forward !== 32'ha5a5_5a5a ||
            data_o.wb_value !== 32'ha5a5_5a5a)
            $fatal(1, "store-hit data was not visible to next load");

        $display("[MEM-DCACHE-TB] PASS");
        $finish;
    end
endmodule
