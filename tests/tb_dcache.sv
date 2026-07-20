`timescale 1ns/1ps

module tb_dcache;
    localparam logic [31:0] BASE = 32'h8010_0000;

    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    logic cpu_req_valid;
    logic [31:0] cpu_req_addr;
    logic cpu_req_write;
    logic [31:0] cpu_req_wdata;
    logic [3:0] cpu_req_be;
    logic cpu_req_ready;
    logic cpu_rsp_ready;
    logic cpu_rsp_valid;
    logic [31:0] cpu_rsp_rdata;
    logic busy;
    logic probe_valid;
    logic [31:0] probe_addr;

    logic mem_req_valid;
    logic [31:0] mem_req_addr;
    logic mem_req_write;
    logic [31:0] mem_req_wdata;
    logic [3:0] mem_req_be;
    logic mem_req_ready;
    logic mem_rsp_valid;
    logic [31:0] mem_rsp_rdata;

    logic stat_load_hit;
    logic stat_load_miss;
    logic stat_store_hit;
    logic stat_store_miss;
    logic stat_refill_wait;

    integer load_hit_count = 0;
    integer load_miss_count = 0;
    integer store_hit_count = 0;
    integer store_miss_count = 0;
    integer backend_write_count = 0;

    dcache dut (
        .clk(clk), .rst(rst),
        .cpu_req_valid_i(cpu_req_valid),
        .cpu_req_addr_i(cpu_req_addr),
        .cpu_req_write_i(cpu_req_write),
        .cpu_req_wdata_i(cpu_req_wdata),
        .cpu_req_be_i(cpu_req_be),
        .cpu_rsp_ready_i(cpu_rsp_ready),
        .cpu_req_ready_o(cpu_req_ready),
        .cpu_rsp_valid_o(cpu_rsp_valid),
        .cpu_rsp_rdata_o(cpu_rsp_rdata),
        .busy_o(busy),
        .probe_valid_i(probe_valid),
        .probe_addr_i(probe_addr),
        .probe_hit_o(),
        .probe_rdata_o(),
        .mem_req_valid_o(mem_req_valid),
        .mem_req_addr_o(mem_req_addr),
        .mem_req_write_o(mem_req_write),
        .mem_req_wdata_o(mem_req_wdata),
        .mem_req_be_o(mem_req_be),
        .mem_req_ready_i(mem_req_ready),
        .mem_rsp_valid_i(mem_rsp_valid),
        .mem_rsp_rdata_i(mem_rsp_rdata),
        .stat_load_hit_o(stat_load_hit),
        .stat_load_miss_o(stat_load_miss),
        .stat_store_hit_o(stat_store_hit),
        .stat_store_miss_o(stat_store_miss),
        .stat_refill_wait_o(stat_refill_wait)
    );

    dram_backend mem (
        .clk(clk), .rst(rst),
        .req_valid_i(mem_req_valid),
        .req_addr_i(mem_req_addr),
        .req_write_i(mem_req_write),
        .req_wdata_i(mem_req_wdata),
        .req_be_i(mem_req_be),
        .req_ready_o(mem_req_ready),
        .rsp_valid_o(mem_rsp_valid),
        .rsp_rdata_o(mem_rsp_rdata)
    );

    always @(posedge clk) begin
        if (!rst) begin
            if (stat_load_hit) load_hit_count <= load_hit_count + 1;
            if (stat_load_miss) load_miss_count <= load_miss_count + 1;
            if (stat_store_hit) store_hit_count <= store_hit_count + 1;
            if (stat_store_miss) store_miss_count <= store_miss_count + 1;
            if (mem_req_valid && mem_req_ready && mem_req_write)
                backend_write_count <= backend_write_count + 1;
        end
    end

    task automatic do_load(input logic [31:0] addr, input logic [31:0] expected);
        integer timeout;
        begin
            @(negedge clk);
            probe_addr  = addr;
            probe_valid = 1'b1;
            @(posedge clk);
            #1;
            probe_valid = 1'b0;
            @(negedge clk);
            cpu_req_addr  = addr;
            cpu_req_write = 1'b0;
            cpu_req_valid = 1'b1;
            cpu_req_be    = 4'b0000;
            timeout = 0;
            #1;
            while (!cpu_rsp_valid) begin
                @(negedge clk);
                timeout = timeout + 1;
                // Reset invalidates one BRAM tag entry per cycle, so a request
                // issued immediately after reset may wait up to 256 cycles.
                if (timeout > 320)
                    $fatal(1, "load timeout at %08x state=%0d issue=%0d rsp=%0d lookup_valid=%0b lookup_line=%04x",
                           addr, dut.state_q, dut.issue_count_q,
                           dut.response_count_q, dut.lookup_valid_q,
                           dut.lookup_line_addr_q);
            end
            if (cpu_rsp_rdata !== expected)
                $fatal(1, "load %08x returned %08x, expected %08x",
                       addr, cpu_rsp_rdata, expected);
            @(posedge clk);
            #1;
            cpu_req_valid = 1'b0;
        end
    endtask

    task automatic do_store(
        input logic [31:0] addr,
        input logic [31:0] wdata,
        input logic [3:0] be
    );
        integer timeout;
        begin
            @(negedge clk);
            probe_addr  = addr;
            probe_valid = 1'b1;
            @(posedge clk);
            #1;
            probe_valid = 1'b0;
            @(negedge clk);
            cpu_req_addr  = addr;
            cpu_req_write = 1'b1;
            cpu_req_wdata = wdata;
            cpu_req_be    = be;
            cpu_req_valid = 1'b1;
            timeout = 0;
            #1;
            while (!cpu_req_ready) begin
                @(negedge clk);
                timeout = timeout + 1;
                if (timeout > 8) $fatal(1, "store lookup timeout at %08x", addr);
            end
            @(posedge clk);
            #1;
            cpu_req_valid = 1'b0;
            cpu_req_write = 1'b0;
        end
    endtask

    initial begin
        cpu_req_valid = 1'b0;
        cpu_req_addr  = BASE;
        cpu_req_write = 1'b0;
        cpu_req_wdata = 32'd0;
        cpu_req_be    = 4'd0;
        cpu_rsp_ready = 1'b1;
        probe_valid = 1'b0;
        probe_addr  = 32'd0;

        #1;
        mem.u_bram.mem[0]    = 32'h1122_3344;
        mem.u_bram.mem[1]    = 32'h5566_7788;
        mem.u_bram.mem[2]    = 32'h99aa_bbcc;
        mem.u_bram.mem[3]    = 32'hddee_ff00;
        mem.u_bram.mem[1024] = 32'hdead_beef;
        mem.u_bram.mem[2048] = 32'h0102_0304;
        mem.u_bram.mem[3072] = 32'hface_cafe;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // Reset during an outstanding miss must cancel the transaction without
        // leaving a valid half-filled line behind.
        @(negedge clk);
        cpu_req_addr  = BASE + 32'h3000;
        cpu_req_write = 1'b0;
        cpu_req_valid = 1'b1;
        cpu_req_be    = 4'b0000;
        while (!mem_req_valid) @(negedge clk);
        @(posedge clk);
        #1;
        rst = 1'b1;
        cpu_req_valid = 1'b0;
        repeat (3) @(posedge clk);
        load_hit_count = 0;
        load_miss_count = 0;
        store_hit_count = 0;
        store_miss_count = 0;
        backend_write_count = 0;
        @(negedge clk);
        rst = 1'b0;

        // Replace an in-flight miss as a trap/flush would.  The old refill may
        // drain, but its data must never be returned to the replacement load.
        @(negedge clk);
        cpu_req_addr  = BASE + 32'h3000;
        cpu_req_write = 1'b0;
        cpu_req_valid = 1'b1;
        cpu_req_be    = 4'b0000;
        while (!mem_req_valid) @(negedge clk);
        cpu_req_addr = BASE + 32'h2000;
        while (!cpu_rsp_valid) @(negedge clk);
        if (cpu_rsp_rdata !== 32'h0102_0304)
            $fatal(1, "replacement load received stale refill data %08x",
                   cpu_rsp_rdata);
        @(posedge clk);
        #1;
        cpu_req_valid = 1'b0;

        do_load(BASE,          32'h1122_3344); // cold miss
        do_load(BASE + 32'd4,  32'h5566_7788); // same-line hit
        do_store(BASE + 32'd1, 32'haaaa_aaaa, 4'b0010);
        do_load(BASE,          32'h1122_aa44); // store-hit forwarding
        do_store(BASE + 32'd2, 32'hbbbb_bbbb, 4'b1100);
        do_load(BASE,          32'hbbbb_aa44); // pending halfword write bypass
        do_store(BASE,         32'hccdd_eeff, 4'b1111);
        do_load(BASE,          32'hccdd_eeff); // pending word write bypass

        // One request per cycle: the next load is synchronously read on the
        // same edge that updates the cached store word.  It must see the store
        // through the explicit BRAM read-during-write bypass.
        @(negedge clk);
        probe_addr  = BASE;
        probe_valid = 1'b1;
        @(posedge clk); #1;
        @(negedge clk);
        cpu_req_addr  = BASE;
        cpu_req_write = 1'b1;
        cpu_req_wdata = 32'h1357_9bdf;
        cpu_req_be    = 4'b1111;
        cpu_req_valid = 1'b1;
        probe_addr    = BASE;
        probe_valid   = 1'b1;
        #1;
        if (!cpu_req_ready) $fatal(1, "back-to-back store was not accepted");
        @(posedge clk); #1;
        cpu_req_write = 1'b0;
        cpu_req_be    = 4'b0000;
        probe_valid   = 1'b0;
        #1;
        if (!cpu_rsp_valid || cpu_rsp_rdata !== 32'h1357_9bdf)
            $fatal(1, "store-to-load BRAM bypass failed: %08x", cpu_rsp_rdata);
        @(posedge clk); #1;
        cpu_req_valid = 1'b0;

        do_load(BASE + 32'h1000, 32'hdead_beef); // conflict replacement
        do_load(BASE,             32'h1357_9bdf); // conflict miss/refill

        do_store(BASE + 32'h2000, 32'hcafebabe, 4'b1111); // store miss
        do_load(BASE + 32'h2000,  32'hcafebabe);          // no-write-allocate

        // A completed refill must keep its response stable until the rest of
        // the pipeline can advance (for example while a younger DIV stalls).
        @(negedge clk);
        cpu_rsp_ready = 1'b0;
        cpu_req_addr  = BASE + 32'h3000;
        cpu_req_write = 1'b0;
        cpu_req_valid = 1'b1;
        while (!cpu_rsp_valid) @(negedge clk);
        if (cpu_rsp_rdata !== 32'hface_cafe) $fatal(1, "held response data mismatch");
        repeat (2) begin
            @(posedge clk); #1;
            if (!cpu_rsp_valid || cpu_rsp_rdata !== 32'hface_cafe)
                $fatal(1, "miss response was not held stable");
        end
        @(negedge clk);
        cpu_rsp_ready = 1'b1;
        @(posedge clk); #1;
        cpu_req_valid = 1'b0;

        if (load_hit_count != 5)
            $fatal(1, "load hit count=%0d expected=5", load_hit_count);
        if (load_miss_count != 7)
            $fatal(1, "load miss count=%0d expected=7", load_miss_count);
        if (store_hit_count != 4 || store_miss_count != 1)
            $fatal(1, "store hit/miss counts=%0d/%0d", store_hit_count, store_miss_count);
        if (backend_write_count != 5)
            $fatal(1, "backend writes=%0d expected=5", backend_write_count);

        $display("[DCACHE-TB] PASS hits=%0d misses=%0d writes=%0d",
                 load_hit_count, load_miss_count, backend_write_count);
        $finish;
    end
endmodule
