`timescale 1ns / 1ps

module cpu_lsq #(
    parameter int DEPTH = 8
) (
    input  logic                              clk_i,
    input  logic                              rst_i,
    input  logic                              flush_i,

    input  logic                              alloc_valid_i,
    output logic                              alloc_ready_o,
    input  cpu_rob_pkg::rob_tag_t             alloc_tag_i,
    input  logic                              alloc_is_load_i,
    input  logic                              alloc_is_store_i,

    input  logic                              update_valid_i,
    input  cpu_rob_pkg::rob_tag_t             update_tag_i,
    input  logic [31:0]                       update_addr_i,
    input  logic [31:0]                       update_wdata_i,
    input  logic [3:0]                        update_be_i,
    input  logic                              update_is_mmio_i,
    input  logic                              update_exception_i,

    input  logic                              retire0_valid_i,
    input  cpu_rob_pkg::rob_tag_t             retire0_tag_i,
    input  logic                              retire1_valid_i,
    input  cpu_rob_pkg::rob_tag_t             retire1_tag_i,

    input  logic                              recover_valid_i,
    input  logic [cpu_rob_pkg::ROB_INDEX_WIDTH-1:0]
                                                recover_head_index_i,
    input  logic [cpu_rob_pkg::ROB_INDEX_WIDTH-1:0]
                                                recover_index_i,

    input  logic                              load_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t             load_query_tag_i,
    input  logic [29:0]                       load_query_word_i,
    input  logic [3:0]                        load_query_be_i,
    input  logic                              load_query_is_dram_i,
    output logic                              load_blocked_o,
    output logic                              load_forward_valid_o,
    output logic [31:0]                       load_forward_data_o,

    input  logic                              early_load_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t             early_load_query_tag_i,
    input  logic [29:0]                       early_load_query_word_i,
    input  logic [3:0]                        early_load_query_be_i,
    input  logic                              early_load_query_is_dram_i,
    output logic                              early_load_blocked_o,

    input  logic                              store_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t             store_query_tag_i,
    output logic                              store_query_ready_o,
    output logic [31:0]                       store_query_addr_o,
    output logic [31:0]                       store_query_wdata_o,
    output logic [3:0]                        store_query_be_o,
    output logic                              store_query_is_mmio_o,

    output logic [$clog2(DEPTH+1)-1:0]        count_o
);

    import cpu_rob_pkg::*;

    localparam int COUNT_WIDTH = $clog2(DEPTH + 1);

    typedef struct packed {
        logic       valid;
        rob_tag_t   tag;
        logic       is_load;
        logic       is_store;
        logic       addr_valid;
        logic [31:0] addr;
        logic [31:0] wdata;
        logic [3:0] be;
        logic       is_mmio;
        logic       exception_valid;
    } lsq_entry_t;

    lsq_entry_t entries_q [0:DEPTH-1];
    lsq_entry_t entries_d [0:DEPTH-1];
    logic [COUNT_WIDTH-1:0] count_q;
    logic [COUNT_WIDTH-1:0] count_d;
    logic alloc_fire;
    logic retire_frees_slot;
    logic reset_seen_q;

    logic load_query_live;
    integer load_query_index;
    logic [3:0] load_forward_mask;
    logic load_hard_block;
    logic early_load_query_live;
    integer early_load_query_index;
    integer update_match_count;

    function automatic logic [31:0] merge_store_bytes(
        input logic [31:0] base,
        input logic [31:0] store_data,
        input logic [3:0] store_be
    );
        logic [31:0] merged;
        begin
            merged = base;
            for (int byte_i = 0; byte_i < 4; byte_i = byte_i + 1) begin
                if (store_be[byte_i])
                    merged[byte_i*8 +: 8] = store_data[byte_i*8 +: 8];
            end
            merge_store_bytes = merged;
        end
    endfunction

    always_comb begin
        retire_frees_slot = 1'b0;
        for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1) begin
            if (entries_q[entry_i].valid &&
                ((retire0_valid_i &&
                  (entries_q[entry_i].tag == retire0_tag_i)) ||
                 (retire1_valid_i &&
                  (entries_q[entry_i].tag == retire1_tag_i))))
                retire_frees_slot = 1'b1;
        end
    end

    // Keep resource ready independent from the upstream valid offer. Splitting
    // these equations from the retirement scan also prevents tools from
    // conservatively folding alloc_fire back into the ready cone.
    assign alloc_ready_o = !flush_i && !recover_valid_i &&
        ((count_q < COUNT_WIDTH'(DEPTH)) || retire_frees_slot);
    assign alloc_fire = alloc_valid_i && alloc_ready_o;
    assign count_o = count_q;

    // Store-to-load ordering and forwarding walk only older compact entries.
    // The queue is kept in program order, so a later matching store overwrites
    // bytes from an earlier one and produces the youngest visible value.
    always_comb begin
        load_query_live = 1'b0;
        load_query_index = 0;
        for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1) begin
            if (entries_q[entry_i].valid &&
                entries_q[entry_i].is_load &&
                (entries_q[entry_i].tag == load_query_tag_i)) begin
                load_query_live = 1'b1;
                load_query_index = entry_i;
            end
        end

        load_blocked_o = 1'b0;
        load_forward_valid_o = 1'b0;
        load_forward_data_o = 32'd0;
        load_forward_mask = 4'b0000;
        load_hard_block = 1'b0;
        if (load_query_valid_i && load_query_live) begin
            for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1) begin
                if ((entry_i < load_query_index) &&
                    entries_q[entry_i].valid &&
                    entries_q[entry_i].is_store) begin
                    if (!entries_q[entry_i].addr_valid) begin
                        load_hard_block = 1'b1;
                    end else if (!entries_q[entry_i].exception_valid) begin
                        if (!load_query_is_dram_i ||
                            entries_q[entry_i].is_mmio) begin
                            load_hard_block = 1'b1;
                        end else if
                           (entries_q[entry_i].addr[31:2] ==
                            load_query_word_i) begin
                            load_forward_data_o = merge_store_bytes(
                                load_forward_data_o,
                                entries_q[entry_i].wdata,
                                entries_q[entry_i].be);
                            load_forward_mask = load_forward_mask |
                                                entries_q[entry_i].be;
                        end
                    end
                end
            end

            if (load_hard_block) begin
                load_blocked_o = 1'b1;
            end else if (((load_forward_mask & load_query_be_i) ==
                          load_query_be_i) && (|load_query_be_i)) begin
                load_forward_valid_o = 1'b1;
            end else if (|(load_forward_mask & load_query_be_i)) begin
                // Partial overlap requires a cache-response byte merge/replay
                // path. Keep the load ordered until that path is active.
                load_blocked_o = 1'b1;
            end
        end
    end

    // The EX2 early D-cache result may become a producer before the MEM query
    // above is consumed.  Give it an independent read-only age/alias query so
    // LSQ authority does not retain a hidden dependency on the ROB copy.
    always_comb begin
        early_load_query_live = 1'b0;
        early_load_query_index = 0;
        for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1) begin
            if (entries_q[entry_i].valid &&
                entries_q[entry_i].is_load &&
                (entries_q[entry_i].tag == early_load_query_tag_i)) begin
                early_load_query_live = 1'b1;
                early_load_query_index = entry_i;
            end
        end

        early_load_blocked_o = 1'b0;
        if (early_load_query_valid_i && early_load_query_live) begin
            for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1) begin
                if ((entry_i < early_load_query_index) &&
                    entries_q[entry_i].valid &&
                    entries_q[entry_i].is_store) begin
                    if (!entries_q[entry_i].addr_valid ||
                        (!entries_q[entry_i].exception_valid &&
                         (!early_load_query_is_dram_i ||
                          entries_q[entry_i].is_mmio ||
                          ((entries_q[entry_i].addr[31:2] ==
                            early_load_query_word_i) &&
                           (|(entries_q[entry_i].be &
                              early_load_query_be_i))))))
                        early_load_blocked_o = 1'b1;
                end
            end
        end
    end

    always_comb begin
        store_query_ready_o = 1'b0;
        store_query_addr_o = 32'd0;
        store_query_wdata_o = 32'd0;
        store_query_be_o = 4'b0000;
        store_query_is_mmio_o = 1'b0;
        if (store_query_valid_i) begin
            for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1) begin
                if (entries_q[entry_i].valid &&
                    entries_q[entry_i].is_store &&
                    (entries_q[entry_i].tag == store_query_tag_i)) begin
                    store_query_ready_o = entries_q[entry_i].addr_valid;
                    store_query_addr_o = entries_q[entry_i].addr;
                    store_query_wdata_o = entries_q[entry_i].wdata;
                    store_query_be_o = entries_q[entry_i].be;
                    store_query_is_mmio_o = entries_q[entry_i].is_mmio;
                end
            end
        end
    end

    always_comb begin
        integer compact_count;
        logic keep_entry;
        logic [ROB_INDEX_WIDTH-1:0] entry_distance;
        logic [ROB_INDEX_WIDTH-1:0] recovery_distance;
        lsq_entry_t scan_entry;

        compact_count = 0;
        count_d = '0;
        entry_distance = '0;
        recovery_distance = recover_index_i - recover_head_index_i;
        update_match_count = 0;
        for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1)
            entries_d[entry_i] = '0;

        for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1) begin
            scan_entry = entries_q[entry_i];
            if (update_valid_i && scan_entry.valid &&
                (scan_entry.tag == update_tag_i)) begin
                scan_entry.addr_valid = 1'b1;
                scan_entry.addr = update_addr_i;
                scan_entry.wdata = update_wdata_i;
                scan_entry.be = update_be_i;
                scan_entry.is_mmio = update_is_mmio_i;
                scan_entry.exception_valid = update_exception_i;
                update_match_count = update_match_count + 1;
            end

            keep_entry = scan_entry.valid && !flush_i;
            if (keep_entry &&
                ((retire0_valid_i && (scan_entry.tag == retire0_tag_i)) ||
                 (retire1_valid_i && (scan_entry.tag == retire1_tag_i))))
                keep_entry = 1'b0;
            if (keep_entry && recover_valid_i) begin
                entry_distance =
                    scan_entry.tag[ROB_INDEX_WIDTH-1:0] -
                    recover_head_index_i;
                if (entry_distance > recovery_distance)
                    keep_entry = 1'b0;
            end

            if (keep_entry) begin
                entries_d[compact_count] = scan_entry;
                compact_count = compact_count + 1;
            end
        end

        if (alloc_fire) begin
            entries_d[compact_count].valid = 1'b1;
            entries_d[compact_count].tag = alloc_tag_i;
            entries_d[compact_count].is_load = alloc_is_load_i;
            entries_d[compact_count].is_store = alloc_is_store_i;
            compact_count = compact_count + 1;
        end
        count_d = COUNT_WIDTH'(compact_count);
    end

    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            count_q <= '0;
            reset_seen_q <= 1'b1;
            for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1)
                entries_q[entry_i] <= '0;
        end else begin
            count_q <= count_d;
            for (int entry_i = 0; entry_i < DEPTH; entry_i = entry_i + 1)
                entries_q[entry_i] <= entries_d[entry_i];
        end
    end

`ifdef VERILATOR
    always_ff @(posedge clk_i) begin
        if (!rst_i && reset_seen_q) begin
            assert (count_q <= COUNT_WIDTH'(DEPTH))
                else $fatal(1, "LSQ occupancy exceeded depth");
            if (alloc_fire)
                assert (alloc_is_load_i ^ alloc_is_store_i)
                    else $fatal(1, "LSQ allocation is not exactly load/store");
            if (update_valid_i && !flush_i && !recover_valid_i)
                assert (update_match_count == 1)
                    else $fatal(1, "LSQ update tag is not exactly one live entry");
            for (int left_i = 0; left_i < DEPTH; left_i = left_i + 1) begin
                for (int right_i = left_i + 1;
                     right_i < DEPTH; right_i = right_i + 1) begin
                    if (entries_q[left_i].valid && entries_q[right_i].valid)
                        assert (entries_q[left_i].tag != entries_q[right_i].tag)
                            else $fatal(1, "LSQ contains duplicate ROB tags");
                end
            end
        end
    end
`endif

endmodule
