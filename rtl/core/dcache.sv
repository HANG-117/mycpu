module dcache #(
    parameter int CPU_REQ_ID_WIDTH = 12
) (
    input  logic        clk,
    input  logic        rst,

    input  logic        cpu_req_valid_i,
    input  logic [31:0] cpu_req_addr_i,
    input  logic [7:0]  cpu_req_index_i,
    input  logic [5:0]  cpu_req_tag_i,
    input  logic [1:0]  cpu_req_word_i,
    input  logic [5:0]  cpu_req_l0_index_i,
    input  logic [9:0]  cpu_req_l0_tag_i,
    input  logic [CPU_REQ_ID_WIDTH-1:0] cpu_req_id_i,
    input  logic        cpu_req_write_i,
    input  logic [31:0] cpu_req_wdata_i,
    input  logic [3:0]  cpu_req_be_i,
    input  logic        cpu_rsp_ready_i,
    output logic        cpu_req_ready_o,
    output logic        cpu_rsp_valid_o,
    output logic [31:0] cpu_rsp_rdata_o,
    output logic [CPU_REQ_ID_WIDTH-1:0] cpu_rsp_id_o,
    output logic        cpu_rsp_forwardable_o,
    output logic        busy_o,

    // 给 EX2 的只读提前探测口。它不改变 cache 状态，也不接受 miss；
    // 仅用于把命中数据提前锁存到 EX/MEM，避免 MEM→EX1 长旁路。
    input  logic        probe_valid_i,
    input  logic [31:0] probe_addr_i,
    output logic        probe_hit_o,
    output logic [31:0] probe_rdata_o,

    // Independent main-array read used when a committed store owns the normal
    // request port.  It is lookup-only: misses never allocate/refill here.
    input  logic        concurrent_probe_valid_i,
    input  logic [31:0] concurrent_probe_addr_i,
    output logic        concurrent_probe_hit_o,
    output logic [31:0] concurrent_probe_rdata_o,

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

    typedef enum logic [1:0] {
        S_IDLE,
        S_REFILL,
        S_REFILL_COMMIT,
        S_RESP
    } state_t;

    state_t state_q;

    // A packed, resettable valid vector turns valid_q[cpu_index] into a
    // 256:1 LUT mux.  Keep validity in a reset-free LUTRAM instead, then
    // clear it one entry per cycle after reset before accepting requests.
    (* ram_style = "distributed" *) logic valid_mem [0:255];
    logic       cache_init_busy_q;
    logic [7:0] cache_init_index_q;
    (* ram_style = "distributed" *) logic [5:0]  tag_mem   [0:255];

    // A small word-granular L0 supplies the EX2 load-use bypass.  The former
    // early port addressed every bank of the 4 KiB cache and created a 600+
    // fanout address net.  This 16-entry value cache is coherent with all CPU
    // stores and is filled by both main-cache hits and refills.
    // 64 entries map directly to RAM64 primitives: one LUTRAM level, while
    // retaining far less address fanout than the 4 KiB main-cache early port.
    // A small XOR hash prevents similarly aligned stack/array regions from
    // evicting one another.  The ten-bit tag includes every high bit used by
    // the hash, so tag+index still uniquely identify address bits [17:2].
    logic [63:0] l0_valid_q;
    (* ram_style = "distributed" *) logic [9:0]  l0_tag  [0:63];
    (* ram_style = "distributed" *) logic [31:0] l0_data [0:63];
    logic        l0_update_valid_q;
    logic        l0_update_fill_q;
    logic [5:0]  l0_update_index_q;
    logic [9:0]  l0_update_tag_q;
    logic [31:0] l0_update_data_q;

    // Keep every byte lane as an independent 256x8 asynchronous-read RAM.
    // Xilinx distributed RAM has no reset port, so all RAMs, including the
    // valid table, are written only from the reset-free block below.
    (* ram_style = "distributed" *) logic [7:0] data_w0_b0 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w0_b1 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w0_b2 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w0_b3 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w1_b0 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w1_b1 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w1_b2 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w1_b3 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w2_b0 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w2_b1 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w2_b2 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w2_b3 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w3_b0 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w3_b1 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w3_b2 [0:255];
    (* ram_style = "distributed" *) logic [7:0] data_w3_b3 [0:255];

    (* keep = "true", max_fanout = "32" *) wire [7:0] cpu_meta_index = cpu_req_index_i;
    (* keep = "true", max_fanout = "32" *) wire [7:0] cpu_w0_index   = cpu_req_index_i;
    (* keep = "true", max_fanout = "32" *) wire [7:0] cpu_w1_index   = cpu_req_index_i;
    (* keep = "true", max_fanout = "32" *) wire [7:0] cpu_w2_index   = cpu_req_index_i;
    (* keep = "true", max_fanout = "32" *) wire [7:0] cpu_w3_index   = cpu_req_index_i;
    wire [5:0] cpu_tag   = cpu_req_tag_i;
    wire [1:0] cpu_word  = cpu_req_word_i;
    wire       cpu_hit   = !cache_init_busy_q && valid_mem[cpu_meta_index] &&
                            (tag_mem[cpu_meta_index] == cpu_tag);

    (* keep = "true", max_fanout = "24" *) wire [5:0] probe_l0_tag_index  =
                                                   probe_addr_i[7:2] ^ probe_addr_i[13:8];
    (* keep = "true", max_fanout = "24" *) wire [5:0] probe_l0_data_index =
                                                   probe_addr_i[7:2] ^ probe_addr_i[13:8];
    wire [9:0] probe_l0_tag   = probe_addr_i[17:8];
    wire        probe_l0_hit   = l0_valid_q[probe_l0_tag_index] &&
                                 (l0_tag[probe_l0_tag_index] == probe_l0_tag);
    wire        probe_l0_pending_index =
                    l0_update_valid_q && (l0_update_index_q == probe_l0_tag_index);
    wire        probe_l0_pending_hit =
                    probe_l0_pending_index && l0_update_fill_q &&
                    (l0_update_tag_q == probe_l0_tag);
    wire [31:0] data_word0 = {data_w0_b3[cpu_w0_index], data_w0_b2[cpu_w0_index],
                              data_w0_b1[cpu_w0_index], data_w0_b0[cpu_w0_index]};
    wire [31:0] data_word1 = {data_w1_b3[cpu_w1_index], data_w1_b2[cpu_w1_index],
                              data_w1_b1[cpu_w1_index], data_w1_b0[cpu_w1_index]};
    wire [31:0] data_word2 = {data_w2_b3[cpu_w2_index], data_w2_b2[cpu_w2_index],
                              data_w2_b1[cpu_w2_index], data_w2_b0[cpu_w2_index]};
    wire [31:0] data_word3 = {data_w3_b3[cpu_w3_index], data_w3_b2[cpu_w3_index],
                              data_w3_b1[cpu_w3_index], data_w3_b0[cpu_w3_index]};

    logic [31:0] cpu_hit_data;
    logic [31:0] cpu_hit_data_raw;
    wire [7:0] concurrent_index = concurrent_probe_addr_i[11:4];
    wire [5:0] concurrent_tag   = concurrent_probe_addr_i[17:12];
    wire [1:0] concurrent_word  = concurrent_probe_addr_i[3:2];
    wire concurrent_hit = !cache_init_busy_q && valid_mem[concurrent_index] &&
                          (tag_mem[concurrent_index] == concurrent_tag);
    wire [31:0] concurrent_word0 =
        {data_w0_b3[concurrent_index], data_w0_b2[concurrent_index],
         data_w0_b1[concurrent_index], data_w0_b0[concurrent_index]};
    wire [31:0] concurrent_word1 =
        {data_w1_b3[concurrent_index], data_w1_b2[concurrent_index],
         data_w1_b1[concurrent_index], data_w1_b0[concurrent_index]};
    wire [31:0] concurrent_word2 =
        {data_w2_b3[concurrent_index], data_w2_b2[concurrent_index],
         data_w2_b1[concurrent_index], data_w2_b0[concurrent_index]};
    wire [31:0] concurrent_word3 =
        {data_w3_b3[concurrent_index], data_w3_b2[concurrent_index],
         data_w3_b1[concurrent_index], data_w3_b0[concurrent_index]};
    logic [31:0] concurrent_hit_data_raw;
    logic [31:0] concurrent_hit_data;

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
        case (cpu_word)
            2'd0: cpu_hit_data_raw = data_word0;
            2'd1: cpu_hit_data_raw = data_word1;
            2'd2: cpu_hit_data_raw = data_word2;
            default: cpu_hit_data_raw = data_word3;
        endcase

        cpu_hit_data = cpu_hit_data_raw;
        if (wr_cmd_valid_q &&
            (wr_cmd_index_q == cpu_meta_index) &&
            (wr_cmd_word_q == cpu_word)) begin
            cpu_hit_data = apply_be(cpu_hit_data_raw, wr_cmd_data_q, wr_cmd_be_q);
        end
    end

    always_comb begin
        unique case (concurrent_word)
            2'd0: concurrent_hit_data_raw = concurrent_word0;
            2'd1: concurrent_hit_data_raw = concurrent_word1;
            2'd2: concurrent_hit_data_raw = concurrent_word2;
            default: concurrent_hit_data_raw = concurrent_word3;
        endcase

        concurrent_hit_data = concurrent_hit_data_raw;
        if (wr_cmd_valid_q &&
            (wr_cmd_index_q == concurrent_index) &&
            (wr_cmd_word_q == concurrent_word)) begin
            concurrent_hit_data = apply_be(
                concurrent_hit_data_raw, wr_cmd_data_q, wr_cmd_be_q
            );
        end
        concurrent_probe_hit_o = concurrent_probe_valid_i && concurrent_hit;
        concurrent_probe_rdata_o = concurrent_probe_valid_i
            ? concurrent_hit_data : 32'd0;
    end

    // A probe beside a newly accepted miss still sees the pre-refill L0
    // contents because state_q changes only at the clock edge.  Suppress that
    // snapshot as well as every probe while the refill owns the cache; the
    // younger load will replay through the normal request path after refill.
    wire probe_safe = !cache_init_busy_q && (state_q == S_IDLE) &&
                      !(cpu_req_valid_i && !cpu_req_write_i && !cpu_hit);

    // The early path reads only the tiny L0.  Main-cache lookup is deliberately
    // kept off all pipeline ready/CE signals and returns through S_RESP.
    always_comb begin
        if (probe_valid_i && probe_safe && probe_l0_pending_index) begin
            probe_hit_o   = probe_l0_pending_hit;
            probe_rdata_o = probe_l0_pending_hit ? l0_update_data_q : 32'd0;
        end else begin
            probe_hit_o   = probe_valid_i && probe_safe && probe_l0_hit;
            probe_rdata_o = (probe_valid_i && probe_safe)
                ? l0_data[probe_l0_data_index] : 32'd0;
        end
    end

    logic [31:0] miss_addr_q;
    logic [CPU_REQ_ID_WIDTH-1:0] miss_id_q;
    logic [7:0]  miss_index_q;
    logic [5:0]  miss_tag_q;
    logic [1:0]  miss_word_q;
    logic [2:0]  issue_count_q;
    logic [2:0]  response_count_q;
    logic [31:0] miss_word_data_q;
    logic        miss_rsp_pending_q;
    logic        miss_rsp_sent_q;
    wire [5:0]   miss_l0_index = miss_addr_q[7:2] ^ miss_addr_q[13:8];
    wire [9:0]   miss_l0_tag   = miss_addr_q[17:8];

    wire load_hit_req  = !cache_init_busy_q && (state_q == S_IDLE) &&
                         cpu_req_valid_i && !cpu_req_write_i && cpu_hit;
    wire load_hit_fire = load_hit_req && cpu_rsp_ready_i;
    wire load_miss_req = !cache_init_busy_q && (state_q == S_IDLE) &&
                         cpu_req_valid_i && !cpu_req_write_i && !cpu_hit;
    wire store_req     = !cache_init_busy_q && (state_q == S_IDLE) &&
                         cpu_req_valid_i && cpu_req_write_i;
    wire store_fire    = store_req && mem_req_ready_i && cpu_rsp_ready_i;

    always_comb begin
        cpu_req_ready_o = 1'b0;
        cpu_rsp_valid_o = 1'b0;
        cpu_rsp_rdata_o = 32'd0;
        cpu_rsp_id_o = miss_id_q;
        cpu_rsp_forwardable_o = 1'b0;

        mem_req_valid_o = 1'b0;
        mem_req_addr_o  = 32'd0;
        mem_req_write_o = 1'b0;
        mem_req_wdata_o = 32'd0;
        mem_req_be_o    = 4'd0;

        if (!cache_init_busy_q) begin
            case (state_q)
                S_IDLE: begin
                    if (cpu_req_valid_i) begin
                        if (cpu_req_write_i) begin
                            mem_req_valid_o = cpu_rsp_ready_i;
                            mem_req_addr_o  = cpu_req_addr_i;
                            mem_req_write_o = 1'b1;
                            mem_req_wdata_o = cpu_req_wdata_i;
                            mem_req_be_o    = cpu_req_be_i;
                            cpu_req_ready_o = mem_req_ready_i && cpu_rsp_ready_i;
                        end else begin
                            if (cpu_hit) begin
                                // The data RAM is already asynchronous-read.
                                // Return a main-cache hit in this cycle instead
                                // of inserting an unconditional S_RESP bubble.
                                // A held pipeline token keeps address/data
                                // stable until the consumer is ready.
                                cpu_req_ready_o = cpu_rsp_ready_i;
                                cpu_rsp_valid_o = 1'b1;
                                cpu_rsp_rdata_o = cpu_hit_data;
                                cpu_rsp_id_o = cpu_req_id_i;
                                cpu_rsp_forwardable_o = 1'b1;
                            end else begin
                                cpu_req_ready_o = 1'b1;
                            end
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

                    if (miss_rsp_pending_q && !miss_rsp_sent_q) begin
                        cpu_rsp_valid_o = 1'b1;
                        cpu_rsp_rdata_o = miss_word_data_q;
                        cpu_rsp_forwardable_o = 1'b1;
                    end
                end

                S_REFILL_COMMIT: begin
                    if (miss_rsp_pending_q && !miss_rsp_sent_q) begin
                        cpu_rsp_valid_o = 1'b1;
                        cpu_rsp_rdata_o = miss_word_data_q;
                        cpu_rsp_forwardable_o = 1'b1;
                    end
                end

                S_RESP: begin
                    // Keep the response stable until the rest of the pipeline can
                    // advance; a younger MUL/DIV must not make us drop the data.
                    // This state is still occupied by the accepted load.  It
                    // must not acknowledge a newly selected ROB-head store:
                    // store_req/store_fire only exist in S_IDLE, so asserting
                    // request-ready here would retire that store without ever
                    // applying it to the cache or backend.
                    cpu_req_ready_o = 1'b0;
                    cpu_rsp_valid_o = 1'b1;
                    cpu_rsp_rdata_o = miss_word_data_q;
                    cpu_rsp_forwardable_o = 1'b1;
                end

                default: begin
                end
            endcase
        end
    end

    assign busy_o = cache_init_busy_q || (state_q != S_IDLE);

    assign stat_load_hit_o  = load_hit_fire;
    assign stat_load_miss_o = load_miss_req;
    assign stat_store_hit_o = store_fire && cpu_hit;
    assign stat_store_miss_o = store_fire && !cpu_hit;
    assign stat_refill_wait_o = (state_q == S_REFILL) ||
                                (state_q == S_REFILL_COMMIT);

    logic        wr_cmd_valid_q;
    logic [7:0]  wr_cmd_index_q;
    (* keep = "true", equivalent_register_removal = "no", max_fanout = "64" *) logic [7:0] wr_cmd_w0_index_q;
    (* keep = "true", equivalent_register_removal = "no", max_fanout = "64" *) logic [7:0] wr_cmd_w1_index_q;
    (* keep = "true", equivalent_register_removal = "no", max_fanout = "64" *) logic [7:0] wr_cmd_w2_index_q;
    (* keep = "true", equivalent_register_removal = "no", max_fanout = "64" *) logic [7:0] wr_cmd_w3_index_q;
    (* keep = "true", equivalent_register_removal = "no", max_fanout = "32" *) logic [7:0] wr_cmd_tag_index_q;
    logic [1:0]  wr_cmd_word_q;
    logic        wr_cmd_w0_valid_q;
    logic        wr_cmd_w1_valid_q;
    logic        wr_cmd_w2_valid_q;
    logic        wr_cmd_w3_valid_q;
    logic [3:0]  wr_cmd_w0_be_q;
    logic [3:0]  wr_cmd_w1_be_q;
    logic [3:0]  wr_cmd_w2_be_q;
    logic [3:0]  wr_cmd_w3_be_q;
    logic [31:0] wr_cmd_data_q;
    logic [3:0]  wr_cmd_be_q;
    logic        wr_cmd_tag_valid_q;
    logic [5:0]  wr_cmd_tag_q;

    // No reset is allowed in this block.  This exact asynchronous-read /
    // synchronous-write form is required for LUTRAM inference on 7-series.
    always_ff @(posedge clk) begin
        if (cache_init_busy_q) begin
            valid_mem[cache_init_index_q] <= 1'b0;
        end else if ((state_q == S_IDLE) && load_miss_req) begin
            valid_mem[cpu_meta_index] <= 1'b0;
        end else if (state_q == S_REFILL_COMMIT) begin
            valid_mem[miss_index_q] <= 1'b1;
        end

        if (wr_cmd_w0_valid_q) begin
            if (wr_cmd_w0_be_q[0]) data_w0_b0[wr_cmd_w0_index_q] <= wr_cmd_data_q[7:0];
            if (wr_cmd_w0_be_q[1]) data_w0_b1[wr_cmd_w0_index_q] <= wr_cmd_data_q[15:8];
            if (wr_cmd_w0_be_q[2]) data_w0_b2[wr_cmd_w0_index_q] <= wr_cmd_data_q[23:16];
            if (wr_cmd_w0_be_q[3]) data_w0_b3[wr_cmd_w0_index_q] <= wr_cmd_data_q[31:24];
        end
        if (wr_cmd_w1_valid_q) begin
            if (wr_cmd_w1_be_q[0]) data_w1_b0[wr_cmd_w1_index_q] <= wr_cmd_data_q[7:0];
            if (wr_cmd_w1_be_q[1]) data_w1_b1[wr_cmd_w1_index_q] <= wr_cmd_data_q[15:8];
            if (wr_cmd_w1_be_q[2]) data_w1_b2[wr_cmd_w1_index_q] <= wr_cmd_data_q[23:16];
            if (wr_cmd_w1_be_q[3]) data_w1_b3[wr_cmd_w1_index_q] <= wr_cmd_data_q[31:24];
        end
        if (wr_cmd_w2_valid_q) begin
            if (wr_cmd_w2_be_q[0]) data_w2_b0[wr_cmd_w2_index_q] <= wr_cmd_data_q[7:0];
            if (wr_cmd_w2_be_q[1]) data_w2_b1[wr_cmd_w2_index_q] <= wr_cmd_data_q[15:8];
            if (wr_cmd_w2_be_q[2]) data_w2_b2[wr_cmd_w2_index_q] <= wr_cmd_data_q[23:16];
            if (wr_cmd_w2_be_q[3]) data_w2_b3[wr_cmd_w2_index_q] <= wr_cmd_data_q[31:24];
        end
        if (wr_cmd_w3_valid_q) begin
            if (wr_cmd_w3_be_q[0]) data_w3_b0[wr_cmd_w3_index_q] <= wr_cmd_data_q[7:0];
            if (wr_cmd_w3_be_q[1]) data_w3_b1[wr_cmd_w3_index_q] <= wr_cmd_data_q[15:8];
            if (wr_cmd_w3_be_q[2]) data_w3_b2[wr_cmd_w3_index_q] <= wr_cmd_data_q[23:16];
            if (wr_cmd_w3_be_q[3]) data_w3_b3[wr_cmd_w3_index_q] <= wr_cmd_data_q[31:24];
        end

        if (wr_cmd_tag_valid_q) begin
            tag_mem[wr_cmd_tag_index_q] <= wr_cmd_tag_q;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state_q          <= S_IDLE;
            cache_init_busy_q <= 1'b1;
            cache_init_index_q <= 8'd0;
            miss_addr_q      <= 32'd0;
            miss_id_q        <= '0;
            miss_index_q     <= 8'd0;
            miss_tag_q       <= 6'd0;
            miss_word_q      <= 2'd0;
            issue_count_q    <= 3'd0;
            response_count_q <= 3'd0;
            miss_word_data_q <= 32'd0;
            miss_rsp_pending_q <= 1'b0;
            miss_rsp_sent_q  <= 1'b0;
            wr_cmd_valid_q   <= 1'b0;
            wr_cmd_index_q   <= 8'd0;
            wr_cmd_w0_index_q <= 8'd0;
            wr_cmd_w1_index_q <= 8'd0;
            wr_cmd_w2_index_q <= 8'd0;
            wr_cmd_w3_index_q <= 8'd0;
            wr_cmd_tag_index_q <= 8'd0;
            wr_cmd_word_q    <= 2'd0;
            wr_cmd_w0_valid_q <= 1'b0;
            wr_cmd_w1_valid_q <= 1'b0;
            wr_cmd_w2_valid_q <= 1'b0;
            wr_cmd_w3_valid_q <= 1'b0;
            wr_cmd_w0_be_q <= 4'b0000;
            wr_cmd_w1_be_q <= 4'b0000;
            wr_cmd_w2_be_q <= 4'b0000;
            wr_cmd_w3_be_q <= 4'b0000;
            wr_cmd_data_q    <= 32'd0;
            wr_cmd_be_q      <= 4'b0000;
            wr_cmd_tag_valid_q <= 1'b0;
            wr_cmd_tag_q     <= 6'd0;
        end else begin
            wr_cmd_valid_q     <= 1'b0;
            wr_cmd_tag_valid_q <= 1'b0;
            wr_cmd_w0_valid_q  <= 1'b0;
            wr_cmd_w1_valid_q  <= 1'b0;
            wr_cmd_w2_valid_q  <= 1'b0;
            wr_cmd_w3_valid_q  <= 1'b0;

            if (cache_init_busy_q) begin
                if (cache_init_index_q == 8'hff) begin
                    cache_init_busy_q  <= 1'b0;
                    cache_init_index_q <= 8'd0;
                end else begin
                    cache_init_index_q <= cache_init_index_q + 8'd1;
                end
            end else begin
                case (state_q)
                    S_IDLE: begin
                        if (store_fire && cpu_hit) begin
                            wr_cmd_valid_q <= 1'b1;
                            wr_cmd_index_q <= cpu_meta_index;
                            wr_cmd_w0_index_q <= cpu_meta_index;
                            wr_cmd_w1_index_q <= cpu_meta_index;
                            wr_cmd_w2_index_q <= cpu_meta_index;
                            wr_cmd_w3_index_q <= cpu_meta_index;
                            wr_cmd_tag_index_q <= cpu_meta_index;
                            wr_cmd_word_q  <= cpu_word;
                            wr_cmd_w0_valid_q <= (cpu_word == 2'd0);
                            wr_cmd_w1_valid_q <= (cpu_word == 2'd1);
                            wr_cmd_w2_valid_q <= (cpu_word == 2'd2);
                            wr_cmd_w3_valid_q <= (cpu_word == 2'd3);
                            wr_cmd_w0_be_q <= cpu_req_be_i;
                            wr_cmd_w1_be_q <= cpu_req_be_i;
                            wr_cmd_w2_be_q <= cpu_req_be_i;
                            wr_cmd_w3_be_q <= cpu_req_be_i;
                            wr_cmd_data_q  <= cpu_req_wdata_i;
                            wr_cmd_be_q    <= cpu_req_be_i;
                        end

                        if (load_miss_req) begin
                            miss_addr_q      <= cpu_req_addr_i;
                            miss_id_q        <= cpu_req_id_i;
                            miss_index_q     <= cpu_meta_index;
                            miss_tag_q       <= cpu_tag;
                            miss_word_q      <= cpu_word;
                            issue_count_q    <= 3'd0;
                            response_count_q <= 3'd0;
                            miss_rsp_pending_q <= 1'b0;
                            miss_rsp_sent_q  <= 1'b0;
                            state_q          <= S_REFILL;
                        end
                    end

                    S_REFILL: begin
                        if (miss_rsp_pending_q && !miss_rsp_sent_q &&
                            cpu_rsp_ready_i) begin
                            miss_rsp_sent_q <= 1'b1;
                        end

                        if (mem_req_valid_o && mem_req_ready_i) begin
                            issue_count_q <= issue_count_q + 3'd1;
                        end

                        if (mem_rsp_valid_i) begin
                            wr_cmd_valid_q <= 1'b1;
                            wr_cmd_index_q <= miss_index_q;
                            wr_cmd_w0_index_q <= miss_index_q;
                            wr_cmd_w1_index_q <= miss_index_q;
                            wr_cmd_w2_index_q <= miss_index_q;
                            wr_cmd_w3_index_q <= miss_index_q;
                            wr_cmd_tag_index_q <= miss_index_q;
                            wr_cmd_word_q  <= response_count_q[1:0];
                            wr_cmd_w0_valid_q <= (response_count_q[1:0] == 2'd0);
                            wr_cmd_w1_valid_q <= (response_count_q[1:0] == 2'd1);
                            wr_cmd_w2_valid_q <= (response_count_q[1:0] == 2'd2);
                            wr_cmd_w3_valid_q <= (response_count_q[1:0] == 2'd3);
                            wr_cmd_w0_be_q <= 4'b1111;
                            wr_cmd_w1_be_q <= 4'b1111;
                            wr_cmd_w2_be_q <= 4'b1111;
                            wr_cmd_w3_be_q <= 4'b1111;
                            wr_cmd_data_q  <= mem_rsp_rdata_i;
                            wr_cmd_be_q    <= 4'b1111;

                            if (response_count_q[1:0] == miss_word_q) begin
                                miss_word_data_q <= mem_rsp_rdata_i;
                                miss_rsp_pending_q <= 1'b1;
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
                        if (miss_rsp_sent_q ||
                            (miss_rsp_pending_q && cpu_rsp_ready_i)) begin
                            miss_rsp_sent_q <= 1'b1;
                            state_q <= S_IDLE;
                        end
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
    end

    // L0 coherence.  Only the valid vector is reset; tag/data retain the
    // reset-free distributed-RAM inference pattern and are ignored when invalid.
    always_ff @(posedge clk) begin
        if (rst) begin
            l0_valid_q <= 64'b0;
            l0_update_valid_q <= 1'b0;
            l0_update_fill_q  <= 1'b0;
            l0_update_index_q <= 6'd0;
            l0_update_tag_q   <= 10'd0;
            l0_update_data_q  <= 32'd0;
        end else begin
            if (l0_update_valid_q) begin
                if (l0_update_fill_q) begin
                    l0_tag[l0_update_index_q] <= l0_update_tag_q;
                    l0_data[l0_update_index_q] <= l0_update_data_q;
                    l0_valid_q[l0_update_index_q] <= 1'b1;
                end else begin
                    l0_valid_q[l0_update_index_q] <= 1'b0;
                end
            end

            l0_update_valid_q <= 1'b0;

            if (store_fire) begin
                l0_update_valid_q <= 1'b1;
                l0_update_fill_q  <= (cpu_req_be_i == 4'b1111);
                l0_update_index_q <= cpu_req_l0_index_i;
                l0_update_tag_q   <= cpu_req_l0_tag_i;
                l0_update_data_q  <= cpu_req_wdata_i;
            end else if (load_hit_fire) begin
                l0_update_valid_q <= 1'b1;
                l0_update_fill_q  <= 1'b1;
                l0_update_index_q <= cpu_req_l0_index_i;
                l0_update_tag_q   <= cpu_req_l0_tag_i;
                l0_update_data_q  <= cpu_hit_data;
            end else if (state_q == S_REFILL_COMMIT) begin
                l0_update_valid_q <= 1'b1;
                l0_update_fill_q  <= 1'b1;
                l0_update_index_q <= miss_l0_index;
                l0_update_tag_q   <= miss_l0_tag;
                l0_update_data_q  <= miss_word_data_q;
            end
        end
    end

`ifdef VERILATOR
    always_ff @(posedge clk) begin
        if (!rst) begin
            assert (!(mem_rsp_valid_i && state_q != S_REFILL))
                else $fatal(1, "DCache received an unexpected DRAM response");
            assert (!(cpu_req_valid_i && cpu_req_addr_i[31:18] != DRAM_BASE[31:18]))
                else $fatal(1, "Non-DRAM request entered DCache: %08x", cpu_req_addr_i);
            if ($test$plusargs("store_debug")) begin
                if (store_fire)
                    $display("[DCACHE-STORE-FIRE] addr=0x%08h hit=%0b index=0x%02h word=%0d data=0x%08h be=%b",
                             cpu_req_addr_i, cpu_hit, cpu_meta_index,
                             cpu_word, cpu_req_wdata_i, cpu_req_be_i);
                if (wr_cmd_valid_q)
                    $display("[DCACHE-WR-APPLY] index=0x%02h word=%0d data=0x%08h be=%b",
                             wr_cmd_index_q, wr_cmd_word_q,
                             wr_cmd_data_q, wr_cmd_be_q);
                if (load_hit_req)
                    $display("[DCACHE-LOAD-HIT] addr=0x%08h index=0x%02h word=%0d raw=0x%08h data=0x%08h",
                             cpu_req_addr_i, cpu_meta_index, cpu_word,
                             cpu_hit_data_raw, cpu_hit_data);
            end
        end
    end
`endif

endmodule
