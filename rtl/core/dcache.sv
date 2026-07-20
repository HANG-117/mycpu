module dcache (
    input  logic        clk,
    input  logic        rst,

    input  logic        cpu_req_valid_i,
    input  logic [31:0] cpu_req_addr_i,
    input  logic        cpu_req_write_i,
    input  logic [31:0] cpu_req_wdata_i,
    input  logic [3:0]  cpu_req_be_i,
    input  logic        cpu_rsp_ready_i,
    output logic        cpu_req_ready_o,
    output logic        cpu_rsp_valid_o,
    output logic [31:0] cpu_rsp_rdata_o,
    output logic        busy_o,

    // EX1/EX2 prelookup address.  The synchronous result is consumed
    // internally when the matching EX/MEM packet reaches MEM.
    input  logic        probe_valid_i,
    input  logic [31:0] probe_addr_i,
    output logic        probe_hit_o,
    output logic [31:0] probe_rdata_o,

    output logic        mem_req_valid_o,
    output logic [31:0] mem_req_addr_o,
    output logic        mem_req_write_o,
    output logic [31:0] mem_req_wdata_o,
    output logic [3:0]  mem_req_be_o,
    input  logic        mem_req_ready_i,
    input  logic        mem_rsp_valid_i,
    input  logic [31:0] mem_rsp_rdata_i,

    output logic        stat_load_hit_o,
    output logic        stat_load_miss_o,
    output logic        stat_store_hit_o,
    output logic        stat_store_miss_o,
    output logic        stat_refill_wait_o
);
    localparam logic [13:0] DRAM_REGION = 14'h2004;

    typedef enum logic [1:0] {
        S_IDLE,
        S_LOOKUP,
        S_REFILL,
        S_RESP
    } state_t;

    state_t state_q;

    // 256 direct-mapped lines x 16 bytes = 4 KiB.  Splitting the line into
    // four word banks gives Vivado a conventional synchronous-read BRAM
    // template and keeps refill/store writes to one bank per cycle.
    (* ram_style = "block" *) logic [31:0] data_w0_mem [0:255];
    (* ram_style = "block" *) logic [31:0] data_w1_mem [0:255];
    (* ram_style = "block" *) logic [31:0] data_w2_mem [0:255];
    (* ram_style = "block" *) logic [31:0] data_w3_mem [0:255];
    // {valid, tag[5:0]}.  This memory is swept after reset because block RAM
    // contents themselves must not have a reset port.
    (* ram_style = "block" *) logic [6:0] tag_valid_mem [0:255];

    logic       cache_init_busy_q;
    logic [7:0] cache_init_index_q;

    logic [31:0] req_addr_q;
    logic        req_write_q;
    logic [31:0] req_wdata_q;
    logic [3:0]  req_be_q;
    logic [7:0]  req_index_q;
    logic [5:0]  req_tag_q;
    logic [1:0]  req_word_q;

    logic [6:0]  lookup_tag_valid_q;
    logic [31:0] lookup_w0_q;
    logic [31:0] lookup_w1_q;
    logic [31:0] lookup_w2_q;
    logic [31:0] lookup_w3_q;
    logic [13:0] lookup_line_addr_q;
    logic        lookup_valid_q;
    logic [31:0] lookup_word_raw;
    logic [31:0] lookup_word;
    logic [31:0] store_word_merged;
    logic        lookup_hit;
    logic        lookup_read_en;
    logic [31:0] lookup_read_addr;
    logic        fast_lookup_available;
    logic        active_request_matches;
    logic        fast_request_finishes;
    logic        lookup_request_finishes;
    logic        resp_request_finishes;

    logic [7:0]  active_index;
    logic [5:0]  active_tag;
    logic [1:0]  active_word;
    logic [31:0] active_wdata;
    logic [3:0]  active_be;

    // A store and the next lookup may touch the same BRAM word on one edge.
    // This registered overlay makes that read-during-write behavior explicit
    // instead of relying on a vendor-specific BRAM mode.
    logic        store_bypass_valid_q;
    logic [7:0]  store_bypass_index_q;
    logic [5:0]  store_bypass_tag_q;
    logic [1:0]  store_bypass_word_q;
    logic [31:0] store_bypass_data_q;
    logic [3:0]  store_bypass_be_q;
    logic        store_cache_write_fire;

    logic [31:0] miss_addr_q;
    logic [7:0]  miss_index_q;
    logic [5:0]  miss_tag_q;
    logic [1:0]  miss_word_q;
    logic [2:0]  issue_count_q;
    logic [2:0]  response_count_q;
    logic [31:0] miss_word_data_q;

    logic        cache_word_we;
    logic [7:0]  cache_word_windex;
    logic [1:0]  cache_word_wword;
    logic [31:0] cache_word_wdata;
    logic        cache_tag_we;
    logic [7:0]  cache_tag_windex;
    logic [6:0]  cache_tag_wdata;

    wire [7:0] cpu_index = cpu_req_addr_i[11:4];
    wire [5:0] cpu_tag   = cpu_req_addr_i[17:12];
    wire [1:0] cpu_word  = cpu_req_addr_i[3:2];
    wire [7:0] lookup_read_index = lookup_read_addr[11:4];

    function automatic logic [31:0] apply_be(
        input logic [31:0] base,
        input logic [31:0] overlay,
        input logic [3:0]  be
    );
        logic [31:0] result;
        begin
            result = base;
            if (be[0]) result[7:0]   = overlay[7:0];
            if (be[1]) result[15:8]  = overlay[15:8];
            if (be[2]) result[23:16] = overlay[23:16];
            if (be[3]) result[31:24] = overlay[31:24];
            return result;
        end
    endfunction

    assign fast_lookup_available = !cache_init_busy_q &&
                                   (state_q == S_IDLE) &&
                                   cpu_req_valid_i && lookup_valid_q &&
                                   (lookup_line_addr_q == cpu_req_addr_i[17:4]);

    assign active_index = (state_q == S_IDLE) ? cpu_index : req_index_q;
    assign active_tag   = (state_q == S_IDLE) ? cpu_tag   : req_tag_q;
    assign active_word  = (state_q == S_IDLE) ? cpu_word  : req_word_q;
    assign active_wdata = (state_q == S_IDLE) ? cpu_req_wdata_i : req_wdata_q;
    assign active_be    = (state_q == S_IDLE) ? cpu_req_be_i    : req_be_q;

    assign lookup_hit = lookup_tag_valid_q[6] &&
                        (lookup_tag_valid_q[5:0] == active_tag);
    // A trap/flush may replace the stalled MEM packet before a refill drains.
    // Never complete an old cache transaction against a different packet.
    assign active_request_matches = cpu_req_valid_i &&
                                    (cpu_req_addr_i == req_addr_q) &&
                                    (cpu_req_write_i == req_write_q) &&
                                    (!req_write_q ||
                                     ((cpu_req_wdata_i == req_wdata_q) &&
                                      (cpu_req_be_i == req_be_q)));

    always_comb begin
        unique case (active_word)
            2'd0:    lookup_word_raw = lookup_w0_q;
            2'd1:    lookup_word_raw = lookup_w1_q;
            2'd2:    lookup_word_raw = lookup_w2_q;
            default: lookup_word_raw = lookup_w3_q;
        endcase

        lookup_word = lookup_word_raw;
        if (store_bypass_valid_q &&
            (store_bypass_index_q == active_index) &&
            (store_bypass_tag_q == active_tag) &&
            (store_bypass_word_q == active_word)) begin
            lookup_word = apply_be(lookup_word_raw,
                                   store_bypass_data_q,
                                   store_bypass_be_q);
        end
        store_word_merged = apply_be(lookup_word, active_wdata, active_be);
    end

    assign fast_request_finishes = fast_lookup_available &&
                                   (cpu_req_write_i
                                    ? mem_req_ready_i
                                    : (lookup_hit && cpu_rsp_ready_i));
    assign lookup_request_finishes = (state_q == S_LOOKUP) &&
                                     active_request_matches &&
                                     (req_write_q
                                      ? mem_req_ready_i
                                      : (lookup_hit && cpu_rsp_ready_i));
    assign resp_request_finishes = (state_q == S_RESP) &&
                                   active_request_matches && cpu_rsp_ready_i;

    // Normal traffic reads the next EX1/EX2 address while the current MEM request
    // completes.  A missing/overwritten prelookup falls back to the current
    // CPU address and pays one lookup cycle, preserving correctness.
    always_comb begin
        lookup_read_en   = 1'b0;
        lookup_read_addr = 32'd0;

        if (!cache_init_busy_q) begin
            if ((state_q == S_IDLE) && cpu_req_valid_i &&
                (!fast_lookup_available ||
                 (cpu_req_write_i && !mem_req_ready_i))) begin
                lookup_read_en   = 1'b1;
                lookup_read_addr = cpu_req_addr_i;
            end else if (probe_valid_i &&
                         (((state_q == S_IDLE) &&
                           (!cpu_req_valid_i || fast_request_finishes)) ||
                          lookup_request_finishes ||
                          resp_request_finishes)) begin
                lookup_read_en   = 1'b1;
                lookup_read_addr = probe_addr_i;
            end
        end
    end

    // Synchronous BRAM read ports.  The EX1/EX2 prelookup is captured on the
    // same edge that moves the packet into EX/MEM, so MEM sees registered
    // tag/data.
    always_ff @(posedge clk) begin
        if (rst) begin
            lookup_tag_valid_q <= 7'd0;
            lookup_w0_q        <= 32'd0;
            lookup_w1_q        <= 32'd0;
            lookup_w2_q        <= 32'd0;
            lookup_w3_q        <= 32'd0;
            lookup_line_addr_q <= 14'd0;
            lookup_valid_q     <= 1'b0;
        end else begin
            if (lookup_read_en) begin
                lookup_tag_valid_q <= tag_valid_mem[lookup_read_index];
                lookup_w0_q        <= data_w0_mem[lookup_read_index];
                lookup_w1_q        <= data_w1_mem[lookup_read_index];
                lookup_w2_q        <= data_w2_mem[lookup_read_index];
                lookup_w3_q        <= data_w3_mem[lookup_read_index];
                lookup_line_addr_q <= lookup_read_addr[17:4];
                lookup_valid_q     <= 1'b1;
            end

            if (cache_init_busy_q) begin
                tag_valid_mem[cache_init_index_q] <= 7'd0;
            end else if (cache_tag_we) begin
                tag_valid_mem[cache_tag_windex] <= cache_tag_wdata;
            end

            if (cache_word_we) begin
                unique case (cache_word_wword)
                    2'd0:    data_w0_mem[cache_word_windex] <= cache_word_wdata;
                    2'd1:    data_w1_mem[cache_word_windex] <= cache_word_wdata;
                    2'd2:    data_w2_mem[cache_word_windex] <= cache_word_wdata;
                    default: data_w3_mem[cache_word_windex] <= cache_word_wdata;
                endcase
            end
        end
    end

    // Cache-array write commands are derived locally from registered lookup
    // results or ordered refill responses.
    always_comb begin
        cache_word_we     = 1'b0;
        cache_word_windex = 8'd0;
        cache_word_wword  = 2'd0;
        cache_word_wdata  = 32'd0;
        cache_tag_we      = 1'b0;
        cache_tag_windex  = 8'd0;
        cache_tag_wdata   = 7'd0;

        if (store_cache_write_fire) begin
            cache_word_we     = 1'b1;
            cache_word_windex = active_index;
            cache_word_wword  = active_word;
            cache_word_wdata  = store_word_merged;
        end else if ((state_q == S_REFILL) && mem_rsp_valid_i) begin
            cache_word_we     = 1'b1;
            cache_word_windex = miss_index_q;
            cache_word_wword  = response_count_q[1:0];
            cache_word_wdata  = mem_rsp_rdata_i;

            if (response_count_q == 3'd3) begin
                cache_tag_we     = 1'b1;
                cache_tag_windex = miss_index_q;
                cache_tag_wdata  = {1'b1, miss_tag_q};
            end
        end
    end

    assign store_cache_write_fire =
        (((state_q == S_IDLE) && fast_lookup_available) ||
         ((state_q == S_LOOKUP) && active_request_matches)) &&
        ((state_q == S_IDLE) ? cpu_req_write_i : req_write_q) &&
        lookup_hit && mem_req_ready_i;

    always_ff @(posedge clk) begin
        if (rst) begin
            store_bypass_valid_q <= 1'b0;
            store_bypass_index_q <= 8'd0;
            store_bypass_tag_q   <= 6'd0;
            store_bypass_word_q  <= 2'd0;
            store_bypass_data_q  <= 32'd0;
            store_bypass_be_q    <= 4'd0;
        end else begin
            store_bypass_valid_q <= store_cache_write_fire;
            if (store_cache_write_fire) begin
                store_bypass_index_q <= active_index;
                store_bypass_tag_q   <= active_tag;
                store_bypass_word_q  <= active_word;
                store_bypass_data_q  <= active_wdata;
                store_bypass_be_q    <= active_be;
            end
        end
    end

    always_comb begin
        cpu_req_ready_o = 1'b0;
        cpu_rsp_valid_o = 1'b0;
        cpu_rsp_rdata_o = 32'd0;

        mem_req_valid_o = 1'b0;
        mem_req_addr_o  = 32'd0;
        mem_req_write_o = 1'b0;
        mem_req_wdata_o = 32'd0;
        mem_req_be_o    = 4'd0;

        if (!cache_init_busy_q) begin
            unique case (state_q)
                S_IDLE: begin
                    if (fast_lookup_available) begin
                        if (cpu_req_write_i) begin
                            mem_req_valid_o = 1'b1;
                            mem_req_addr_o  = cpu_req_addr_i;
                            mem_req_write_o = 1'b1;
                            mem_req_wdata_o = cpu_req_wdata_i;
                            mem_req_be_o    = cpu_req_be_i;
                            cpu_req_ready_o = mem_req_ready_i;
                        end else if (lookup_hit) begin
                            cpu_req_ready_o = 1'b1;
                            cpu_rsp_valid_o = 1'b1;
                            cpu_rsp_rdata_o = lookup_word;
                        end
                    end
                end

                S_LOOKUP: begin
                    // The external valid remains asserted while MEM is held.
                    // Its removal means a trap killed this younger request.
                    if (active_request_matches) begin
                        if (req_write_q) begin
                            mem_req_valid_o = 1'b1;
                            mem_req_addr_o  = req_addr_q;
                            mem_req_write_o = 1'b1;
                            mem_req_wdata_o = req_wdata_q;
                            mem_req_be_o    = req_be_q;
                            cpu_req_ready_o = mem_req_ready_i;
                        end else if (lookup_hit) begin
                            cpu_req_ready_o = 1'b1;
                            cpu_rsp_valid_o = 1'b1;
                            cpu_rsp_rdata_o = lookup_word;
                        end
                    end
                end

                S_REFILL: begin
                    if (issue_count_q < 3'd4) begin
                        mem_req_valid_o = 1'b1;
                        mem_req_addr_o  = {miss_addr_q[31:4], 4'b0000} +
                                          {27'd0, issue_count_q, 2'b00};
                        mem_req_write_o = 1'b0;
                        mem_req_be_o    = 4'b0000;
                    end
                end

                S_RESP: begin
                    if (active_request_matches) begin
                        cpu_req_ready_o = 1'b1;
                        cpu_rsp_valid_o = 1'b1;
                        cpu_rsp_rdata_o = miss_word_data_q;
                    end
                end

                default: begin
                end
            endcase
        end
    end

    assign busy_o = cache_init_busy_q || (state_q != S_IDLE);

    // The probe is a prelookup address port; its result is consumed internally
    // by the following MEM request rather than combinationally in EX2.
    assign probe_hit_o   = 1'b0;
    assign probe_rdata_o = 32'd0;

    assign stat_load_hit_o =
        (((state_q == S_IDLE) && fast_lookup_available && !cpu_req_write_i) ||
         ((state_q == S_LOOKUP) && active_request_matches && !req_write_q)) &&
        lookup_hit && cpu_rsp_ready_i;
    assign stat_load_miss_o =
        (((state_q == S_IDLE) && fast_lookup_available && !cpu_req_write_i) ||
         ((state_q == S_LOOKUP) && active_request_matches && !req_write_q)) &&
        !lookup_hit;
    assign stat_store_hit_o =
        (((state_q == S_IDLE) && fast_lookup_available && cpu_req_write_i) ||
         ((state_q == S_LOOKUP) && active_request_matches && req_write_q)) &&
        lookup_hit && mem_req_ready_i;
    assign stat_store_miss_o =
        (((state_q == S_IDLE) && fast_lookup_available && cpu_req_write_i) ||
         ((state_q == S_LOOKUP) && active_request_matches && req_write_q)) &&
        !lookup_hit && mem_req_ready_i;
    assign stat_refill_wait_o = (state_q == S_REFILL);

    always_ff @(posedge clk) begin
        if (rst) begin
            state_q              <= S_IDLE;
            cache_init_busy_q    <= 1'b1;
            cache_init_index_q   <= 8'd0;
            req_addr_q           <= 32'd0;
            req_write_q          <= 1'b0;
            req_wdata_q          <= 32'd0;
            req_be_q             <= 4'd0;
            req_index_q          <= 8'd0;
            req_tag_q            <= 6'd0;
            req_word_q           <= 2'd0;
            miss_addr_q          <= 32'd0;
            miss_index_q         <= 8'd0;
            miss_tag_q           <= 6'd0;
            miss_word_q          <= 2'd0;
            issue_count_q        <= 3'd0;
            response_count_q     <= 3'd0;
            miss_word_data_q     <= 32'd0;
        end else begin
            if (cache_init_busy_q) begin
                state_q <= S_IDLE;
                if (cache_init_index_q == 8'hff) begin
                    cache_init_busy_q  <= 1'b0;
                    cache_init_index_q <= 8'd0;
                end else begin
                    cache_init_index_q <= cache_init_index_q + 8'd1;
                end
            end else begin
                unique case (state_q)
                    S_IDLE: begin
                        if (cpu_req_valid_i) begin
                            if (!fast_lookup_available) begin
                                req_addr_q  <= cpu_req_addr_i;
                                req_write_q <= cpu_req_write_i;
                                req_wdata_q <= cpu_req_wdata_i;
                                req_be_q    <= cpu_req_be_i;
                                req_index_q <= cpu_index;
                                req_tag_q   <= cpu_tag;
                                req_word_q  <= cpu_word;
                                state_q     <= S_LOOKUP;
                            end else if (cpu_req_write_i) begin
                                if (!mem_req_ready_i) begin
                                    req_addr_q  <= cpu_req_addr_i;
                                    req_write_q <= 1'b1;
                                    req_wdata_q <= cpu_req_wdata_i;
                                    req_be_q    <= cpu_req_be_i;
                                    req_index_q <= cpu_index;
                                    req_tag_q   <= cpu_tag;
                                    req_word_q  <= cpu_word;
                                    state_q     <= S_LOOKUP;
                                end
                            end else if (!lookup_hit) begin
                                req_addr_q         <= cpu_req_addr_i;
                                req_write_q        <= 1'b0;
                                req_wdata_q        <= cpu_req_wdata_i;
                                req_be_q           <= cpu_req_be_i;
                                req_index_q        <= cpu_index;
                                req_tag_q          <= cpu_tag;
                                req_word_q         <= cpu_word;
                                miss_addr_q      <= cpu_req_addr_i;
                                miss_index_q     <= cpu_index;
                                miss_tag_q       <= cpu_tag;
                                miss_word_q      <= cpu_word;
                                issue_count_q    <= 3'd0;
                                response_count_q <= 3'd0;
                                state_q          <= S_REFILL;
                            end
                        end
                    end

                    S_LOOKUP: begin
                        if (!active_request_matches) begin
                            state_q <= S_IDLE;
                        end else if (req_write_q) begin
                            if (mem_req_ready_i)
                                state_q <= S_IDLE;
                        end else if (lookup_hit) begin
                            if (cpu_rsp_ready_i)
                                state_q <= S_IDLE;
                        end else begin
                            miss_addr_q      <= req_addr_q;
                            miss_index_q     <= req_index_q;
                            miss_tag_q       <= req_tag_q;
                            miss_word_q      <= req_word_q;
                            issue_count_q    <= 3'd0;
                            response_count_q <= 3'd0;
                            state_q          <= S_REFILL;
                        end
                    end

                    S_REFILL: begin
                        if (mem_req_valid_o && mem_req_ready_i)
                            issue_count_q <= issue_count_q + 3'd1;

                        if (mem_rsp_valid_i) begin
                            if (response_count_q[1:0] == miss_word_q)
                                miss_word_data_q <= mem_rsp_rdata_i;

                            if (response_count_q == 3'd3) begin
                                state_q <= S_RESP;
                            end else begin
                                response_count_q <= response_count_q + 3'd1;
                            end
                        end
                    end

                    S_RESP: begin
                        if (!active_request_matches || cpu_rsp_ready_i)
                            state_q <= S_IDLE;
                    end

                    default: state_q <= S_IDLE;
                endcase
            end
        end
    end

`ifdef VERILATOR
    always_ff @(posedge clk) begin
        if (!rst) begin
            assert (!(mem_rsp_valid_i && state_q != S_REFILL))
                else $fatal(1, "DCache received an unexpected DRAM response");
            assert (!(cpu_req_valid_i &&
                      cpu_req_addr_i[31:18] != DRAM_REGION))
                else $fatal(1, "Non-DRAM request entered DCache: %08x",
                            cpu_req_addr_i);
        end
    end
`endif

endmodule
