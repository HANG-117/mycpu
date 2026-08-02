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
    logic load_blocked_by_store;
    logic commit_store_valid;
    cpu_rob_pkg::rob_tag_t commit_store_tag;
    logic [31:0] commit_store_addr;
    logic [31:0] commit_store_wdata;
    logic [3:0] commit_store_be;
    logic commit_store_is_mmio;
    wire commit_store_ready;
    cpu_rob_pkg::rob_tag_t commit_store_done_tag;
    logic [7:0] commit_store_epoch;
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
    wire mem_result_valid;
    wire current_result_fire;
    wire current_token_fire;
    logic pending_load_tag_live;
    wire pending_load_tag_query_valid;
    cpu_rob_pkg::rob_tag_t pending_load_tag_query;
    wire dcache_refill_wait;
    logic downstream_ready;

    mem_stage dut (
        .clk(clk), .rst(rst),
        .ex_mem_valid_i(ex_valid),
        .request_enable_i(request_enable),
        .store_enable_i(store_enable),
        .load_blocked_by_store_i(load_blocked_by_store),
        .load_forward_valid_i(1'b0),
        .load_forward_data_i(32'd0),
        .downstream_ready_i(downstream_ready),
        .miss_detach_enable_i(1'b1),
        .commit_store_valid_i(commit_store_valid),
        .commit_store_tag_i(commit_store_tag),
        .commit_store_addr_i(commit_store_addr),
        .commit_store_wdata_i(commit_store_wdata),
        .commit_store_be_i(commit_store_be),
        .commit_store_is_mmio_i(commit_store_is_mmio),
        .commit_store_ready_o(commit_store_ready),
        .commit_store_done_tag_o(commit_store_done_tag),
        .commit_store_epoch_o(commit_store_epoch),
        .pending_load_tag_live_i(pending_load_tag_live),
        .pending_load_tag_query_valid_o(pending_load_tag_query_valid),
        .pending_load_tag_query_o(pending_load_tag_query),
        .early_probe_valid_i(1'b0),
        .early_probe_addr_i(32'b0),
        .early_probe_hit_o(),
        .early_probe_rdata_o(),
        .data_i(data_i), .ctrl_i(ctrl_i),
        .data_o(data_o), .ctrl_o(ctrl_o),
        .result_valid_o(mem_result_valid),
        .result_forward_valid_o(),
        .current_result_fire_o(current_result_fire),
        .current_token_fire_o(current_token_fire),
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
        .dcache_refill_wait_o(dcache_refill_wait),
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

    task automatic set_addr_sideband(input logic [31:0] addr);
        begin
            data_i.alu_result   = addr;
            data_i.lsu_addr     = addr;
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
        load_blocked_by_store = 1'b0;
        commit_store_valid = 1'b0;
        commit_store_tag = '0;
        commit_store_addr = 32'd0;
        commit_store_wdata = 32'd0;
        commit_store_be = 4'd0;
        commit_store_is_mmio = 1'b0;
        downstream_ready = 1'b1;
        pending_load_tag_live = 1'b1;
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
        data_i.rob_tag = cpu_rob_pkg::rob_tag_t'(12'h015);
        data_i.pc = 32'h8000_0100;
        data_i.instr = 32'h0000_2283;
        data_i.rd = 5'd5;
        #1;
        if (!mem_stall) $fatal(1, "cold load did not stall");
        while (!mem_allowin) @(negedge clk);
        if (mem_result_valid || !current_token_fire)
            $fatal(1, "cold miss was not detached without a false WB result");
        @(posedge clk); #1;

        // The detached miss remains identified by tag 0x015 while an
        // independent younger ALU token passes through the ordinary MEM path.
        data_i = '0;
        ctrl_i = '0;
        data_i.rob_tag = cpu_rob_pkg::rob_tag_t'(12'h016);
        data_i.pc = 32'h8000_0104;
        data_i.instr = 32'h0010_0313;
        data_i.rd = 5'd6;
        data_i.alu_result = 32'hcafe_0016;
        ctrl_i.rd_valid = 1'b1;
        ctrl_i.wb_sel = 3'b000;
        ex_valid = 1'b1;
        #1;
        if (!mem_result_valid || !current_token_fire ||
            data_o.rob_tag !== cpu_rob_pkg::rob_tag_t'(12'h016))
            $fatal(1, "independent younger token did not bypass detached miss");
        @(posedge clk); #1 ex_valid = 1'b0; #1;

        while (!mem_result_valid) @(negedge clk);
        if (data_o.rob_tag !== cpu_rob_pkg::rob_tag_t'(12'h015) ||
            data_o.dram_rdata !== 32'h1234_5678)
            $fatal(1, "tagged cold load completion mismatch tag=%03x data=%08x",
                   data_o.rob_tag, data_o.dram_rdata);
        if (current_token_fire)
            $fatal(1, "detached response was misreported as current-token fire");
        @(posedge clk); #1;

        // A recovery-killed detached load remains as a tombstone until the
        // cache returns.  Its response must be accepted and discarded without
        // creating a MEM/WB result, then the slot becomes reusable.
        while (dcache_refill_wait) begin
            @(negedge clk); #1;
        end
        @(negedge clk);
        start_load(BASE + 32'h40);
        data_i.rob_tag = cpu_rob_pkg::rob_tag_t'(12'h017);
        #1;
        while (!current_token_fire) begin
            if (mem_result_valid)
                $fatal(1, "second cold miss produced a result before detach");
            @(negedge clk); #1;
        end
        if (!current_token_fire || mem_result_valid)
            $fatal(1, "second cold miss did not detach cleanly");
        @(posedge clk); #1 ex_valid = 1'b0;
        pending_load_tag_live = 1'b0;
        #1;
        if (!pending_load_tag_query_valid ||
            pending_load_tag_query !== cpu_rob_pkg::rob_tag_t'(12'h017))
            $fatal(1, "detached killed load lost its tombstone tag");
        while (pending_load_tag_query_valid) begin
            @(negedge clk); #1;
            if (mem_result_valid)
                $fatal(1, "killed detached load produced a WB result");
        end
        pending_load_tag_live = 1'b1;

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
        if (perip_wen || dram_req_valid)
            $fatal(1, "killed younger MMIO store produced a side effect");
        @(posedge clk); #1 ex_valid = 1'b0;
        store_enable = 1'b1;

        // A live pipeline store completes only as ROB metadata.  The MMIO
        // write itself must wait for a separate oldest-head commit request.
        @(negedge clk);
        data_i = '0;
        ctrl_i = '0;
        set_addr_sideband(32'h8020_0040);
        data_i.rs2_val = 32'h1122_3344;
        ctrl_i.store = 1'b1;
        ctrl_i.mem_size = 2'b10;
        ex_valid = 1'b1;
        #1;
        if (perip_wen || dram_req_valid || mem_stall ||
            !mem_allowin || !mem_result_valid)
            $fatal(1, "pipeline MMIO store produced a side effect or stalled");
        if (data_o.store_wdata !== 32'h1122_3344 ||
            data_o.store_be !== 4'b1111 || !data_o.store_is_mmio)
            $fatal(1, "MMIO store completion metadata mismatch");
        @(posedge clk); #1 ex_valid = 1'b0;
        @(negedge clk);
        commit_store_valid = 1'b1;
        commit_store_tag = cpu_rob_pkg::rob_tag_t'(1);
        commit_store_addr = 32'h8020_0040;
        commit_store_wdata = 32'h1122_3344;
        commit_store_be = 4'b1111;
        commit_store_is_mmio = 1'b1;
        #1;
        if (commit_store_ready || !perip_wen ||
            perip_addr !== 32'h8020_0040 ||
            perip_wdata !== 32'h1122_3344 || perip_be !== 4'b1111)
            $fatal(1, "ROB-head MMIO store did not fire with saved metadata");
        @(posedge clk); #1;
        if (!commit_store_ready ||
            commit_store_done_tag !== cpu_rob_pkg::rob_tag_t'(1) ||
            perip_wen)
            $fatal(1, "MMIO store did not receive one registered acknowledgement");
        @(posedge clk); #1;

        // A second ready store can become lane0 without valid dropping between
        // heads.  The completed tag must clear before the next sink fire.
        commit_store_tag = cpu_rob_pkg::rob_tag_t'(2);
        commit_store_addr = 32'h8020_0020;
        commit_store_wdata = 32'h5566_7788;
        #1;
        if (commit_store_ready || !perip_wen ||
            perip_addr !== 32'h8020_0020 ||
            perip_wdata !== 32'h5566_7788)
            $fatal(1, "back-to-back store did not issue after prior acknowledgement");
        @(posedge clk); #1;
        if (!commit_store_ready ||
            commit_store_done_tag !== cpu_rob_pkg::rob_tag_t'(2) ||
            perip_wen)
            $fatal(1, "back-to-back store acknowledgement tag mismatch");
        @(posedge clk); #1;
        commit_store_valid = 1'b0;
        #1;
        if (commit_store_ready || perip_wen)
            $fatal(1, "deasserted store offer repeated an MMIO write");

        @(negedge clk);
        start_load(BASE);
        #1;
        // The main array is asynchronous-read, so a hit now completes in the
        // request cycle.  Misses still use the registered refill response.
        if (mem_stall)
            $fatal(1, "main-cache hit inserted an avoidable MEM bubble");
        if (data_o.dram_rdata !== 32'h1234_5678)
            $fatal(1, "cache hit returned %08x", data_o.dram_rdata);
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        start_load(32'h8020_0040);
        #1;
        if (mem_stall || dram_req_valid || data_o.perip_rdata !== 32'h1357_2468)
            $fatal(1, "MMIO load entered DCache or stalled");
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        data_i = '0;
        ctrl_i = '0;
        set_addr_sideband(BASE);
        data_i.rs2_val = 32'ha5a5_5a5a;
        ctrl_i.store = 1'b1;
        ctrl_i.mem_size = 2'b10;
        ex_valid = 1'b1;
        #1;
        if (dram_req_valid || perip_wen || mem_stall ||
            !mem_allowin || !mem_result_valid)
            $fatal(1, "pipeline cached store produced a side effect or stalled");
        if (data_o.store_wdata !== 32'ha5a5_5a5a ||
            data_o.store_be !== 4'b1111 || data_o.store_is_mmio)
            $fatal(1, "cached store completion metadata mismatch");
        @(posedge clk); #1 ex_valid = 1'b0;

        @(negedge clk);
        start_load(BASE);
        // Model an EX2 L0 hit captured before the older store commits.  This
        // value must be discarded after the load has waited behind the store.
        data_i.load_hit_early = 1'b1;
        data_i.load_rdata_early = 32'h1234_5678;
        data_i.load_store_epoch = commit_store_epoch;
        load_blocked_by_store = 1'b1;
        #1;
        if (!mem_stall || dram_req_valid)
            $fatal(1, "younger load crossed an uncommitted store");
        commit_store_valid = 1'b1;
        commit_store_tag = cpu_rob_pkg::rob_tag_t'(3);
        commit_store_addr = BASE;
        commit_store_wdata = 32'ha5a5_5a5a;
        commit_store_be = 4'b1111;
        commit_store_is_mmio = 1'b0;
        #1;
        if (commit_store_ready || !dram_req_valid || !dram_req_write)
            $fatal(1, "ROB-head cached store was not accepted");
        @(posedge clk); #1;
        if (!commit_store_ready ||
            commit_store_done_tag !== cpu_rob_pkg::rob_tag_t'(3) ||
            dram_req_valid)
            $fatal(1, "cached store acknowledgement was not registered once");
        @(posedge clk); #1;
        commit_store_valid = 1'b0;
        load_blocked_by_store = 1'b0;
        #1;
        if (commit_store_ready || dram_req_valid)
            $fatal(1, "deasserted cached store offer repeated a write");
        @(negedge clk);
        while (mem_stall) @(negedge clk);
        if (data_o.dram_rdata !== 32'ha5a5_5a5a)
            $fatal(1, "store-hit data was not visible to next load");

        $display("[MEM-DCACHE-TB] PASS");
        $finish;
    end
endmodule
