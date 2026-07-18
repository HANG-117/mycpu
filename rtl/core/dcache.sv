module dcache #(
    parameter int INDEX_BITS = 8
) (
    input  logic        clk,
    input  logic        rst,

    input  logic        lookup_valid_i,
    input  logic [31:0] lookup_addr_i,
    output logic        lookup_hit_o,
    output logic [31:0] lookup_rdata_o,

    input  logic        cpu_req_valid_i,
    input  logic [31:0] cpu_req_addr_i,
    input  logic        cpu_req_write_i,
    input  logic        cpu_req_lookup_hit_i,
    input  logic [31:0] cpu_req_wdata_i,
    input  logic [3:0]  cpu_req_be_i,
    input  logic        cpu_rsp_ready_i,
    output logic        cpu_req_ready_o,
    output logic        cpu_rsp_valid_o,
    output logic [31:0] cpu_rsp_rdata_o,
    output logic        busy_o,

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
    localparam logic [31:0] DRAM_BASE = 32'h8010_0000;
    localparam int LINE_COUNT = 1 << INDEX_BITS;
    localparam int TAG_BITS   = 18 - (4 + INDEX_BITS);

    initial begin
        assert (INDEX_BITS > 0 && INDEX_BITS <= 13)
            else $fatal(1, "Unsupported DCache INDEX_BITS=%0d", INDEX_BITS);
    end

    typedef enum logic [1:0] {
        S_IDLE,
        S_REFILL,
        S_REFILL_COMMIT,
        S_RESP
    } state_t;

    state_t state_q;

    logic [LINE_COUNT-1:0] valid_q;
    (* ram_style = "distributed" *) logic [TAG_BITS-1:0]  tag_mem   [0:LINE_COUNT-1];

    // Keep every byte lane as an independent asynchronous-read RAM.
    // Xilinx distributed RAM has no reset port, so these arrays are written
    // only from the reset-free block below.  valid_q is the sole validity
    // guard after reset.
    (* ram_style = "distributed" *) logic [7:0] data_w0_b0 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w0_b1 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w0_b2 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w0_b3 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w1_b0 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w1_b1 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w1_b2 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w1_b3 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w2_b0 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w2_b1 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w2_b2 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w2_b3 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w3_b0 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w3_b1 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w3_b2 [0:LINE_COUNT-1];
    (* ram_style = "distributed" *) logic [7:0] data_w3_b3 [0:LINE_COUNT-1];

    wire [INDEX_BITS-1:0] cpu_index = cpu_req_addr_i[4 + INDEX_BITS - 1:4];
    wire [TAG_BITS-1:0]   cpu_tag   = cpu_req_addr_i[17:4 + INDEX_BITS];
    wire [1:0]            cpu_word  = cpu_req_addr_i[3:2];
    wire [INDEX_BITS-1:0] lookup_index = lookup_addr_i[4 + INDEX_BITS - 1:4];
    wire [TAG_BITS-1:0]   lookup_tag   = lookup_addr_i[17:4 + INDEX_BITS];
    wire [1:0]            lookup_word  = lookup_addr_i[3:2];

    wire lookup_hit = lookup_valid_i &&
                      valid_q[lookup_index] &&
                      (tag_mem[lookup_index] == lookup_tag);

    wire [31:0] data_word0 = {data_w0_b3[lookup_index], data_w0_b2[lookup_index],
                              data_w0_b1[lookup_index], data_w0_b0[lookup_index]};
    wire [31:0] data_word1 = {data_w1_b3[lookup_index], data_w1_b2[lookup_index],
                              data_w1_b1[lookup_index], data_w1_b0[lookup_index]};
    wire [31:0] data_word2 = {data_w2_b3[lookup_index], data_w2_b2[lookup_index],
                              data_w2_b1[lookup_index], data_w2_b0[lookup_index]};
    wire [31:0] data_word3 = {data_w3_b3[lookup_index], data_w3_b2[lookup_index],
                              data_w3_b1[lookup_index], data_w3_b0[lookup_index]};

    logic [31:0] cpu_hit_data;
    logic [31:0] cpu_hit_data_raw;
    logic        wr_cmd_valid_q;
    logic [INDEX_BITS-1:0] wr_cmd_index_q;
    logic [1:0]  wr_cmd_word_q;
    logic [31:0] wr_cmd_data_q;
    logic [3:0]  wr_cmd_be_q;
    logic        wr_cmd_tag_valid_q;
    logic [TAG_BITS-1:0] wr_cmd_tag_q;

    wire load_hit_req  = (state_q == S_IDLE) && cpu_req_valid_i && !cpu_req_write_i && cpu_req_lookup_hit_i;
    wire load_miss_req = (state_q == S_IDLE) && cpu_req_valid_i && !cpu_req_write_i && !cpu_req_lookup_hit_i;
    wire store_req     = (state_q == S_IDLE) && cpu_req_valid_i && cpu_req_write_i;
    wire store_fire    = store_req && mem_req_ready_i;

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

    always_comb begin
        case (lookup_word)
            2'd0: cpu_hit_data_raw = data_word0;
            2'd1: cpu_hit_data_raw = data_word1;
            2'd2: cpu_hit_data_raw = data_word2;
            default: cpu_hit_data_raw = data_word3;
        endcase

        cpu_hit_data = cpu_hit_data_raw;
        if (wr_cmd_valid_q &&
            (wr_cmd_index_q == lookup_index) &&
            (wr_cmd_word_q == lookup_word)) begin
            cpu_hit_data = apply_be(cpu_hit_data_raw, wr_cmd_data_q, wr_cmd_be_q);
        end

        // A store in MEM and the following load lookup in EX2 share the same
        // cycle.  The synchronous LUTRAM write is not visible until the edge,
        // so overlay the accepted store explicitly for architectural
        // store-to-load ordering.
        if (store_fire && cpu_req_lookup_hit_i &&
            (cpu_req_addr_i[17:2] == lookup_addr_i[17:2])) begin
            cpu_hit_data = apply_be(cpu_hit_data, cpu_req_wdata_i, cpu_req_be_i);
        end
    end

    assign lookup_hit_o   = lookup_hit;
    assign lookup_rdata_o = cpu_hit_data;

    logic [31:0] miss_addr_q;
    logic [INDEX_BITS-1:0] miss_index_q;
    logic [TAG_BITS-1:0]   miss_tag_q;
    logic [1:0]  miss_word_q;
    logic [2:0]  issue_count_q;
    logic [2:0]  response_count_q;
    logic [31:0] miss_word_data_q;

    always_comb begin
        cpu_req_ready_o = 1'b0;
        cpu_rsp_valid_o = 1'b0;
        cpu_rsp_rdata_o = 32'd0;

        mem_req_valid_o = 1'b0;
        mem_req_addr_o  = 32'd0;
        mem_req_write_o = 1'b0;
        mem_req_wdata_o = 32'd0;
        mem_req_be_o    = 4'd0;

        case (state_q)
            S_IDLE: begin
                if (cpu_req_valid_i) begin
                    if (cpu_req_write_i) begin
                        mem_req_valid_o = 1'b1;
                        mem_req_addr_o  = cpu_req_addr_i;
                        mem_req_write_o = 1'b1;
                        mem_req_wdata_o = cpu_req_wdata_i;
                        mem_req_be_o    = cpu_req_be_i;
                        cpu_req_ready_o = mem_req_ready_i;
                    end else if (cpu_req_lookup_hit_i) begin
                        cpu_req_ready_o = 1'b1;
                        cpu_rsp_valid_o = 1'b1;
                        // Hit data was captured into EX/MEM by the early
                        // lookup.  Only the response-valid handshake matters
                        // on this transaction port.
                        cpu_rsp_rdata_o = 32'b0;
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
                // Keep the response stable until the rest of the pipeline can
                // advance; a younger MUL/DIV must not make us drop the data.
                cpu_req_ready_o = 1'b1;
                cpu_rsp_valid_o = 1'b1;
                cpu_rsp_rdata_o = miss_word_data_q;
            end

            default: begin
            end
        endcase
    end

    assign busy_o = (state_q != S_IDLE);

    assign stat_load_hit_o  = load_hit_req && cpu_rsp_ready_i;
    assign stat_load_miss_o = load_miss_req;
    assign stat_store_hit_o = store_fire && cpu_req_lookup_hit_i;
    assign stat_store_miss_o = store_fire && !cpu_req_lookup_hit_i;
    assign stat_refill_wait_o = (state_q == S_REFILL) ||
                                (state_q == S_REFILL_COMMIT);

    // No reset is allowed in this block.  This exact asynchronous-read /
    // synchronous-write form is required for LUTRAM inference on 7-series.
    always_ff @(posedge clk) begin
        if (wr_cmd_valid_q) begin
            case (wr_cmd_word_q)
                2'd0: begin
                    if (wr_cmd_be_q[0]) data_w0_b0[wr_cmd_index_q] <= wr_cmd_data_q[7:0];
                    if (wr_cmd_be_q[1]) data_w0_b1[wr_cmd_index_q] <= wr_cmd_data_q[15:8];
                    if (wr_cmd_be_q[2]) data_w0_b2[wr_cmd_index_q] <= wr_cmd_data_q[23:16];
                    if (wr_cmd_be_q[3]) data_w0_b3[wr_cmd_index_q] <= wr_cmd_data_q[31:24];
                end
                2'd1: begin
                    if (wr_cmd_be_q[0]) data_w1_b0[wr_cmd_index_q] <= wr_cmd_data_q[7:0];
                    if (wr_cmd_be_q[1]) data_w1_b1[wr_cmd_index_q] <= wr_cmd_data_q[15:8];
                    if (wr_cmd_be_q[2]) data_w1_b2[wr_cmd_index_q] <= wr_cmd_data_q[23:16];
                    if (wr_cmd_be_q[3]) data_w1_b3[wr_cmd_index_q] <= wr_cmd_data_q[31:24];
                end
                2'd2: begin
                    if (wr_cmd_be_q[0]) data_w2_b0[wr_cmd_index_q] <= wr_cmd_data_q[7:0];
                    if (wr_cmd_be_q[1]) data_w2_b1[wr_cmd_index_q] <= wr_cmd_data_q[15:8];
                    if (wr_cmd_be_q[2]) data_w2_b2[wr_cmd_index_q] <= wr_cmd_data_q[23:16];
                    if (wr_cmd_be_q[3]) data_w2_b3[wr_cmd_index_q] <= wr_cmd_data_q[31:24];
                end
                default: begin
                    if (wr_cmd_be_q[0]) data_w3_b0[wr_cmd_index_q] <= wr_cmd_data_q[7:0];
                    if (wr_cmd_be_q[1]) data_w3_b1[wr_cmd_index_q] <= wr_cmd_data_q[15:8];
                    if (wr_cmd_be_q[2]) data_w3_b2[wr_cmd_index_q] <= wr_cmd_data_q[23:16];
                    if (wr_cmd_be_q[3]) data_w3_b3[wr_cmd_index_q] <= wr_cmd_data_q[31:24];
                end
            endcase
        end

        if (wr_cmd_tag_valid_q) begin
            tag_mem[wr_cmd_index_q] <= wr_cmd_tag_q;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state_q          <= S_IDLE;
            valid_q          <= '0;
            miss_addr_q      <= 32'd0;
            miss_index_q     <= '0;
            miss_tag_q       <= '0;
            miss_word_q      <= 2'd0;
            issue_count_q    <= 3'd0;
            response_count_q <= 3'd0;
            miss_word_data_q <= 32'd0;
            wr_cmd_valid_q   <= 1'b0;
            wr_cmd_index_q   <= '0;
            wr_cmd_word_q    <= 2'd0;
            wr_cmd_data_q    <= 32'd0;
            wr_cmd_be_q      <= 4'b0000;
            wr_cmd_tag_valid_q <= 1'b0;
            wr_cmd_tag_q     <= '0;
        end else begin
            wr_cmd_valid_q     <= 1'b0;
            wr_cmd_tag_valid_q <= 1'b0;

            case (state_q)
                S_IDLE: begin
                    if (store_fire && cpu_req_lookup_hit_i) begin
                        wr_cmd_valid_q <= 1'b1;
                        wr_cmd_index_q <= cpu_index;
                        wr_cmd_word_q  <= cpu_word;
                        wr_cmd_data_q  <= cpu_req_wdata_i;
                        wr_cmd_be_q    <= cpu_req_be_i;
                    end

                    if (load_miss_req) begin
                        miss_addr_q      <= cpu_req_addr_i;
                        miss_index_q     <= cpu_index;
                        miss_tag_q       <= cpu_tag;
                        miss_word_q      <= cpu_word;
                        issue_count_q    <= 3'd0;
                        response_count_q <= 3'd0;
                        valid_q[cpu_index] <= 1'b0;
                        state_q          <= S_REFILL;
                    end
                end

                S_REFILL: begin
                    if (mem_req_valid_o && mem_req_ready_i) begin
                        issue_count_q <= issue_count_q + 3'd1;
                    end

                    if (mem_rsp_valid_i) begin
                        wr_cmd_valid_q <= 1'b1;
                        wr_cmd_index_q <= miss_index_q;
                        wr_cmd_word_q  <= response_count_q[1:0];
                        wr_cmd_data_q  <= mem_rsp_rdata_i;
                        wr_cmd_be_q    <= 4'b1111;

                        if (response_count_q[1:0] == miss_word_q) begin
                            miss_word_data_q <= mem_rsp_rdata_i;
                        end

                        if (response_count_q == 3'd3) begin
                            wr_cmd_tag_valid_q <= 1'b1;
                            wr_cmd_tag_q       <= miss_tag_q;
                            state_q            <= S_REFILL_COMMIT;
                        end else begin
                            response_count_q <= response_count_q + 3'd1;
                        end
                    end
                end

                S_REFILL_COMMIT: begin
                    valid_q[miss_index_q] <= 1'b1;
                    state_q               <= S_RESP;
                end

                S_RESP: begin
                    if (cpu_rsp_ready_i) begin
                        state_q <= S_IDLE;
                    end
                end

                default: state_q <= S_IDLE;
            endcase
        end
    end

`ifdef VERILATOR
    always_ff @(posedge clk) begin
        if (!rst) begin
            assert (!(mem_rsp_valid_i && state_q != S_REFILL))
                else $fatal(1, "DCache received an unexpected DRAM response");
            assert (!(cpu_req_valid_i && cpu_req_addr_i[31:18] != DRAM_BASE[31:18]))
                else $fatal(1, "Non-DRAM request entered DCache: %08x", cpu_req_addr_i);
            assert (!(lookup_hit_o && !lookup_valid_i))
                else $fatal(1, "DCache lookup hit without a valid lookup request");
            if (cpu_req_valid_i && cpu_req_lookup_hit_i) begin
                assert (valid_q[cpu_index] && (tag_mem[cpu_index] == cpu_tag))
                    else $fatal(1, "Registered DCache hit metadata mismatched request %08x",
                                cpu_req_addr_i);
            end
        end
    end
`endif

endmodule
