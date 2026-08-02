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
    logic [11:0] cpu_req_id;
    logic cpu_req_ready;
    logic cpu_rsp_ready;
    logic cpu_rsp_valid;
    logic [31:0] cpu_rsp_rdata;
    logic [11:0] cpu_rsp_id;
    logic busy;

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
        .cpu_req_index_i(cpu_req_addr[11:4]),
        .cpu_req_tag_i(cpu_req_addr[17:12]),
        .cpu_req_word_i(cpu_req_addr[3:2]),
        .cpu_req_l0_index_i(cpu_req_addr[7:2] ^ cpu_req_addr[13:8]),
        .cpu_req_l0_tag_i(cpu_req_addr[17:8]),
        .cpu_req_id_i(cpu_req_id),
        .cpu_req_write_i(cpu_req_write),
        .cpu_req_wdata_i(cpu_req_wdata),
        .cpu_req_be_i(cpu_req_be),
        .cpu_rsp_ready_i(cpu_rsp_ready),
        .cpu_req_ready_o(cpu_req_ready),
        .cpu_rsp_valid_o(cpu_rsp_valid),
        .cpu_rsp_rdata_o(cpu_rsp_rdata),
        .cpu_rsp_id_o(cpu_rsp_id),
        .cpu_rsp_forwardable_o(),
        .busy_o(busy),
        .probe_valid_i(1'b0),
        .probe_addr_i(32'b0),
        .probe_hit_o(),
        .probe_rdata_o(),
        .concurrent_probe_valid_i(1'b0),
        .concurrent_probe_addr_i(32'b0),
        .concurrent_probe_hit_o(),
        .concurrent_probe_rdata_o(),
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
            cpu_req_addr  = addr;
            cpu_req_write = 1'b0;
            cpu_req_valid = 1'b1;
            cpu_req_be    = 4'b0000;
            cpu_req_id    = addr[13:2];
            timeout = 0;
            #1;
            while (!cpu_rsp_valid) begin
                @(negedge clk);
                timeout = timeout + 1;
                if (timeout > 20) $fatal(1, "load timeout at %08x", addr);
            end
            if (cpu_rsp_rdata !== expected)
                $fatal(1, "load %08x returned %08x, expected %08x",
                       addr, cpu_rsp_rdata, expected);
            if (cpu_rsp_id !== addr[13:2])
                $fatal(1, "load %08x response id=%03x expected=%03x",
                       addr, cpu_rsp_id, addr[13:2]);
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
                if (timeout > 20) $fatal(1, "store timeout at %08x", addr);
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
        cpu_req_id    = 12'd0;
        cpu_rsp_ready = 1'b1;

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
        cpu_req_id    = 12'h3a5;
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
        // Reset restarts the 256-entry valid-bit sweep.  Do not charge that
        // deterministic initialization latency to an individual cache request.
        while (busy) @(negedge clk);

        do_load(BASE,          32'h1122_3344); // cold miss
        do_load(BASE + 32'd4,  32'h5566_7788); // same-line hit
        do_store(BASE + 32'd1, 32'haaaa_aaaa, 4'b0010);
        do_load(BASE,          32'h1122_aa44); // store-hit forwarding
        do_store(BASE + 32'd2, 32'hbbbb_bbbb, 4'b1100);
        do_load(BASE,          32'hbbbb_aa44); // pending halfword write bypass
        do_store(BASE,         32'hccdd_eeff, 4'b1111);
        do_load(BASE,          32'hccdd_eeff); // pending word write bypass

        do_load(BASE + 32'h1000, 32'hdead_beef); // conflict replacement
        do_load(BASE,             32'hccdd_eeff); // conflict miss/refill

        do_store(BASE + 32'h2000, 32'hcafebabe, 4'b1111); // store miss
        do_load(BASE + 32'h2000,  32'hcafebabe);          // no-write-allocate

        // A completed refill must keep its response stable until the rest of
        // the pipeline can advance (for example while a younger DIV stalls).
        @(negedge clk);
        cpu_rsp_ready = 1'b0;
        cpu_req_addr  = BASE + 32'h3000;
        cpu_req_id    = 12'h3a5;
        cpu_req_write = 1'b0;
        cpu_req_valid = 1'b1;
        while (!cpu_rsp_valid) @(negedge clk);
        if (cpu_rsp_rdata !== 32'hface_cafe || cpu_rsp_id !== 12'h3a5)
            $fatal(1, "held response data/id mismatch");
        // The response state still owns the single CPU port.  A store selected
        // while that response is held must not receive a false ready pulse.
        @(negedge clk);
        cpu_req_addr  = BASE + 32'h2004;
        cpu_req_id    = 12'hc7e;
        cpu_req_write = 1'b1;
        cpu_req_wdata = 32'h1234_5678;
        cpu_req_be    = 4'b1111;
        #1;
        if (cpu_req_ready)
            $fatal(1, "store was acknowledged while a load response was held");
        repeat (2) begin
            @(posedge clk); #1;
            if (!cpu_rsp_valid || cpu_rsp_rdata !== 32'hface_cafe ||
                cpu_rsp_id !== 12'h3a5)
                $fatal(1, "miss response data/id was not held stable");
        end
        @(negedge clk);
        cpu_rsp_ready = 1'b1;
        @(posedge clk); #1;
        cpu_req_valid = 1'b0;
        cpu_req_write = 1'b0;

        if (load_hit_count != 4)
            $fatal(1, "load hit count=%0d expected=4", load_hit_count);
        if (load_miss_count != 5)
            $fatal(1, "load miss count=%0d expected=5", load_miss_count);
        if (store_hit_count != 3 || store_miss_count != 1)
            $fatal(1, "store hit/miss counts=%0d/%0d", store_hit_count, store_miss_count);
        if (backend_write_count != 4)
            $fatal(1, "backend writes=%0d expected=4", backend_write_count);

        $display("[DCACHE-TB] PASS hits=%0d misses=%0d writes=%0d",
                 load_hit_count, load_miss_count, backend_write_count);
        $finish;
    end
endmodule
