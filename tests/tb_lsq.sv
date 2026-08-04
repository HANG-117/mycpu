`timescale 1ns/1ps

module tb_lsq;
    import cpu_rob_pkg::*;

    localparam int DEPTH = 4;

    logic clk;
    logic rst = 1'b1;
    logic flush;
    logic alloc_valid;
    logic alloc_ready;
    rob_tag_t alloc_tag;
    logic alloc_is_load;
    logic alloc_is_store;
    logic update_valid;
    rob_tag_t update_tag;
    logic [31:0] update_addr;
    logic [31:0] update_wdata;
    logic [3:0] update_be;
    logic update_is_mmio;
    logic update_exception;
    logic retire0_valid;
    rob_tag_t retire0_tag;
    logic retire1_valid;
    rob_tag_t retire1_tag;
    logic recover_valid;
    logic [ROB_INDEX_WIDTH-1:0] recover_head_index;
    logic [ROB_INDEX_WIDTH-1:0] recover_index;
    logic load_query_valid;
    rob_tag_t load_query_tag;
    logic [29:0] load_query_word;
    logic [3:0] load_query_be;
    logic load_query_is_dram;
    logic load_blocked;
    logic load_forward_valid;
    logic [31:0] load_forward_data;
    logic early_load_query_valid;
    rob_tag_t early_load_query_tag;
    logic [29:0] early_load_query_word;
    logic [3:0] early_load_query_be;
    logic early_load_query_is_dram;
    logic early_load_blocked;
    logic store_query_valid;
    rob_tag_t store_query_tag;
    logic store_query_ready;
    logic [31:0] store_query_addr;
    logic [31:0] store_query_wdata;
    logic [3:0] store_query_be;
    logic store_query_is_mmio;
    logic [$clog2(DEPTH+1)-1:0] count;

    cpu_lsq #(.DEPTH(DEPTH)) dut (
        .clk_i(clk),
        .rst_i(rst),
        .flush_i(flush),
        .alloc_valid_i(alloc_valid),
        .alloc_ready_o(alloc_ready),
        .alloc_tag_i(alloc_tag),
        .alloc_is_load_i(alloc_is_load),
        .alloc_is_store_i(alloc_is_store),
        .update_valid_i(update_valid),
        .update_tag_i(update_tag),
        .update_addr_i(update_addr),
        .update_wdata_i(update_wdata),
        .update_be_i(update_be),
        .update_is_mmio_i(update_is_mmio),
        .update_exception_i(update_exception),
        .retire0_valid_i(retire0_valid),
        .retire0_tag_i(retire0_tag),
        .retire1_valid_i(retire1_valid),
        .retire1_tag_i(retire1_tag),
        .recover_valid_i(recover_valid),
        .recover_head_index_i(recover_head_index),
        .recover_index_i(recover_index),
        .load_query_valid_i(load_query_valid),
        .load_query_tag_i(load_query_tag),
        .load_query_word_i(load_query_word),
        .load_query_be_i(load_query_be),
        .load_query_is_dram_i(load_query_is_dram),
        .load_blocked_o(load_blocked),
        .load_forward_valid_o(load_forward_valid),
        .load_forward_data_o(load_forward_data),
        .early_load_query_valid_i(early_load_query_valid),
        .early_load_query_tag_i(early_load_query_tag),
        .early_load_query_word_i(early_load_query_word),
        .early_load_query_be_i(early_load_query_be),
        .early_load_query_is_dram_i(early_load_query_is_dram),
        .early_load_blocked_o(early_load_blocked),
        .store_query_valid_i(store_query_valid),
        .store_query_tag_i(store_query_tag),
        .store_query_ready_o(store_query_ready),
        .store_query_addr_o(store_query_addr),
        .store_query_wdata_o(store_query_wdata),
        .store_query_be_o(store_query_be),
        .store_query_is_mmio_o(store_query_is_mmio),
        .count_o(count)
    );

    always #5 clk = ~clk;

    function automatic rob_tag_t make_tag(
        input logic [ROB_GENERATION_WIDTH-1:0] generation,
        input logic [ROB_INDEX_WIDTH-1:0] index
    );
        make_tag = {ROB_GENERATION_WIDTH'(generation),
                    ROB_INDEX_WIDTH'(index)};
    endfunction

    task automatic tick;
        @(posedge clk);
        #1;
    endtask

    task automatic query_early_load(
        input rob_tag_t tag,
        input logic [29:0] word_addr,
        input logic [3:0] be
    );
        early_load_query_valid = 1'b1;
        early_load_query_tag = tag;
        early_load_query_word = word_addr;
        early_load_query_be = be;
        early_load_query_is_dram = 1'b1;
        #1;
    endtask

    task automatic allocate(
        input rob_tag_t tag,
        input logic is_load
    );
        @(negedge clk);
        alloc_valid = 1'b1;
        alloc_tag = tag;
        alloc_is_load = is_load;
        alloc_is_store = !is_load;
        #1;
        if (!alloc_ready)
            $fatal(1, "LSQ unexpectedly rejected allocation");
        tick();
        alloc_valid = 1'b0;
    endtask

    task automatic update_entry(
        input rob_tag_t tag,
        input logic [31:0] addr,
        input logic [31:0] wdata,
        input logic [3:0] be,
        input logic is_mmio
    );
        @(negedge clk);
        update_valid = 1'b1;
        update_tag = tag;
        update_addr = addr;
        update_wdata = wdata;
        update_be = be;
        update_is_mmio = is_mmio;
        update_exception = 1'b0;
        tick();
        update_valid = 1'b0;
    endtask

    task automatic query_load(
        input rob_tag_t tag,
        input logic [29:0] word_addr,
        input logic [3:0] be
    );
        load_query_valid = 1'b1;
        load_query_tag = tag;
        load_query_word = word_addr;
        load_query_be = be;
        load_query_is_dram = 1'b1;
        #1;
    endtask

    initial begin
        clk = 1'b0;
        flush = 1'b0;
        alloc_valid = 1'b0;
        alloc_tag = '0;
        alloc_is_load = 1'b0;
        alloc_is_store = 1'b0;
        update_valid = 1'b0;
        update_tag = '0;
        update_addr = '0;
        update_wdata = '0;
        update_be = '0;
        update_is_mmio = 1'b0;
        update_exception = 1'b0;
        retire0_valid = 1'b0;
        retire0_tag = '0;
        retire1_valid = 1'b0;
        retire1_tag = '0;
        recover_valid = 1'b0;
        recover_head_index = '0;
        recover_index = '0;
        load_query_valid = 1'b0;
        load_query_tag = '0;
        load_query_word = '0;
        load_query_be = '0;
        load_query_is_dram = 1'b1;
        early_load_query_valid = 1'b0;
        early_load_query_tag = '0;
        early_load_query_word = '0;
        early_load_query_be = '0;
        early_load_query_is_dram = 1'b1;
        store_query_valid = 1'b0;
        store_query_tag = '0;

        repeat (2) tick();
        rst = 1'b0;
        tick();
        if (count != 0)
            $fatal(1, "LSQ not empty after reset");

        // Unknown older stores block a younger load. Two known stores may
        // supply complementary byte lanes; youngest-by-age bytes win.
        allocate(make_tag(1, 1), 1'b0);
        allocate(make_tag(1, 2), 1'b0);
        allocate(make_tag(1, 3), 1'b1);
        query_load(make_tag(1, 3), 30'h000_0400, 4'b1111);
        if (!load_blocked || load_forward_valid)
            $fatal(1, "unknown older store did not block load");
        query_early_load(make_tag(1, 3), 30'h000_0400, 4'b1111);
        if (!early_load_blocked)
            $fatal(1, "early query missed unknown older store");

        update_entry(make_tag(1, 1), 32'h1000,
                     32'h0000_bbaa, 4'b0011, 1'b0);
        query_load(make_tag(1, 3), 30'h000_0400, 4'b1111);
        if (!load_blocked || load_forward_valid)
            $fatal(1, "partial store overlap did not block load");

        update_entry(make_tag(1, 2), 32'h1000,
                     32'hddcc_0000, 4'b1100, 1'b0);
        query_load(make_tag(1, 3), 30'h000_0400, 4'b1111);
        if (load_blocked || !load_forward_valid ||
            load_forward_data != 32'hddcc_bbaa)
            $fatal(1, "multi-store byte forwarding failed");
        query_early_load(make_tag(1, 3), 30'h000_0400, 4'b1111);
        if (!early_load_blocked)
            $fatal(1, "early query allowed an aliased older store");

        query_load(make_tag(1, 3), 30'h000_0800, 4'b1111);
        if (load_blocked || load_forward_valid)
            $fatal(1, "known non-alias stores incorrectly blocked load");
        query_early_load(make_tag(1, 3), 30'h000_0800, 4'b1111);
        if (early_load_blocked)
            $fatal(1, "early query blocked known non-alias stores");

        update_entry(make_tag(1, 2), 32'h1000,
                     32'hddcc_0000, 4'b1100, 1'b1);
        query_load(make_tag(1, 3), 30'h000_0400, 4'b1111);
        if (!load_blocked || load_forward_valid)
            $fatal(1, "older MMIO store did not remain an ordering barrier");

        // Exact-tag store query exposes metadata only after address update.
        store_query_valid = 1'b1;
        store_query_tag = make_tag(1, 2);
        #1;
        if (!store_query_ready || store_query_addr != 32'h1000 ||
            store_query_wdata != 32'hddcc_0000 || store_query_be != 4'b1100 ||
            !store_query_is_mmio)
            $fatal(1, "store commit query returned wrong metadata");
        store_query_valid = 1'b0;
        load_query_valid = 1'b0;
        early_load_query_valid = 1'b0;

        // Dual retirement compacts the surviving load. A same-cycle
        // allocation may reuse the freed capacity while the queue was full.
        allocate(make_tag(1, 4), 1'b1);
        @(negedge clk);
        if (int'(count) != DEPTH || alloc_ready)
            $fatal(1, "LSQ full-state contract failed");
        retire0_valid = 1'b1;
        retire0_tag = make_tag(1, 1);
        retire1_valid = 1'b1;
        retire1_tag = make_tag(1, 2);
        alloc_valid = 1'b1;
        alloc_tag = make_tag(1, 5);
        alloc_is_load = 1'b0;
        alloc_is_store = 1'b1;
        #1;
        if (!alloc_ready)
            $fatal(1, "LSQ did not allow retire/allocate exchange");
        tick();
        retire0_valid = 1'b0;
        retire1_valid = 1'b0;
        alloc_valid = 1'b0;
        if (count != 3)
            $fatal(1, "dual retire plus allocation count is wrong");

        // The newly allocated unknown store is younger than tag4 and must not
        // affect tag4's query; age, not physical array position, is decisive.
        query_load(make_tag(1, 4), 30'h000_0800, 4'b1111);
        if (load_blocked || load_forward_valid)
            $fatal(1, "younger store incorrectly constrained older load");
        load_query_valid = 1'b0;

        // Flush and then exercise ROB-index wrap recovery: head=14 and
        // recovery index=0 keep 14,15,0 while killing younger index=1.
        @(negedge clk);
        flush = 1'b1;
        tick();
        flush = 1'b0;
        allocate(make_tag(2, 14), 1'b0);
        allocate(make_tag(2, 15), 1'b1);
        allocate(make_tag(3, 0), 1'b0);
        allocate(make_tag(3, 1), 1'b1);
        @(negedge clk);
        recover_head_index = ROB_INDEX_WIDTH'(14);
        recover_index = ROB_INDEX_WIDTH'(0);
        recover_valid = 1'b1;
        #1;
        if (alloc_ready)
            $fatal(1, "LSQ accepted allocation during recovery");
        tick();
        recover_valid = 1'b0;
        if (count != 3)
            $fatal(1, "LSQ wrap recovery kept wrong number of entries");

        store_query_valid = 1'b1;
        store_query_tag = make_tag(3, 1);
        #1;
        if (store_query_ready)
            $fatal(1, "killed recovery tag remained queryable");
        store_query_valid = 1'b0;

        @(negedge clk);
        flush = 1'b1;
        tick();
        flush = 1'b0;
        if (count != 0)
            $fatal(1, "LSQ flush did not clear queue");

        $display("[LSQ-TEST] PASS");
        $finish;
    end

endmodule
