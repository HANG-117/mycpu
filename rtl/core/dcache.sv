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

    // 给 EX2 的只读提前探测口。它不改变 cache 状态，也不接受 miss；
    // 仅用于把命中数据提前锁存到 EX/MEM，避免 MEM→EX1 长旁路。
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

    wire [7:0] cpu_index = cpu_req_addr_i[11:4];
    wire [5:0] cpu_tag   = cpu_req_addr_i[17:12];
    wire [1:0] cpu_word  = cpu_req_addr_i[3:2];
    wire       cpu_hit   = !cache_init_busy_q && valid_mem[cpu_index] &&
                            (tag_mem[cpu_index] == cpu_tag);

    wire [7:0] probe_index = probe_addr_i[11:4];
    wire [5:0] probe_tag   = probe_addr_i[17:12];
    wire [1:0] probe_word  = probe_addr_i[3:2];
    wire       cpu_probe_same_word_addr = (cpu_req_addr_i[31:2] == probe_addr_i[31:2]);

    wire [31:0] data_word0 = {data_w0_b3[cpu_index], data_w0_b2[cpu_index],
                              data_w0_b1[cpu_index], data_w0_b0[cpu_index]};
    wire [31:0] data_word1 = {data_w1_b3[cpu_index], data_w1_b2[cpu_index],
                              data_w1_b1[cpu_index], data_w1_b0[cpu_index]};
    wire [31:0] data_word2 = {data_w2_b3[cpu_index], data_w2_b2[cpu_index],
                              data_w2_b1[cpu_index], data_w2_b0[cpu_index]};
    wire [31:0] data_word3 = {data_w3_b3[cpu_index], data_w3_b2[cpu_index],
                              data_w3_b1[cpu_index], data_w3_b0[cpu_index]};

    logic [31:0] cpu_hit_data;
    logic [31:0] cpu_hit_data_raw;
    logic [31:0] probe_data_word0;
    logic [31:0] probe_data_word1;
    logic [31:0] probe_data_word2;
    logic [31:0] probe_data_word3;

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
            (wr_cmd_index_q == cpu_index) &&
            (wr_cmd_word_q == cpu_word)) begin
            cpu_hit_data = apply_be(cpu_hit_data_raw, wr_cmd_data_q, wr_cmd_be_q);
        end
    end

    // 不复用 cpu_rsp_valid_o / FSM 条件，命中判断和数据 mux 只依赖
    // tag/data LUTRAM，缩短 EX2→EX/MEM 的提前读路径。
    always_comb begin
        probe_data_word0 = {data_w0_b3[probe_index], data_w0_b2[probe_index],
                            data_w0_b1[probe_index], data_w0_b0[probe_index]};
        probe_data_word1 = {data_w1_b3[probe_index], data_w1_b2[probe_index],
                            data_w1_b1[probe_index], data_w1_b0[probe_index]};
        probe_data_word2 = {data_w2_b3[probe_index], data_w2_b2[probe_index],
                            data_w2_b1[probe_index], data_w2_b0[probe_index]};
        probe_data_word3 = {data_w3_b3[probe_index], data_w3_b2[probe_index],
                            data_w3_b1[probe_index], data_w3_b0[probe_index]};

        // store 的数据阵列写入由 wr_cmd_valid_q 延后一拍完成；在当前
        // store 请求或待写入期间不能提前读，否则可能捕获旧 cache line。
        probe_hit_o   = probe_valid_i && !cache_init_busy_q &&
                        (state_q == S_IDLE) && valid_mem[probe_index] &&
                        (tag_mem[probe_index] == probe_tag);
        unique case (probe_word)
            2'd0: probe_rdata_o = probe_data_word0;
            2'd1: probe_rdata_o = probe_data_word1;
            2'd2: probe_rdata_o = probe_data_word2;
            default: probe_rdata_o = probe_data_word3;
        endcase

        // store 的实际 LUTRAM 写入可能尚未发生。对同一 cache word 做
        // byte-enable 覆盖，保证 store→load 紧邻时仍读到新值，无需回退。
        if (wr_cmd_valid_q && (wr_cmd_index_q == probe_index) &&
            (wr_cmd_word_q == probe_word)) begin
            probe_rdata_o = apply_be(probe_rdata_o, wr_cmd_data_q, wr_cmd_be_q);
        end
        // Do not gate this same-cycle store overlay with cpu_hit: probe_hit_o
        // already carries the tag/valid decision, while probe_rdata_o should
        // stay on the shorter address/data path for early load bypass timing.
        if (cpu_req_valid_i && cpu_req_write_i && cpu_probe_same_word_addr) begin
            probe_rdata_o = apply_be(probe_rdata_o, cpu_req_wdata_i, cpu_req_be_i);
        end

        // Never expose uninitialized LUTRAM contents while the reset sweep
        // is in progress.  The core will hold a DCache request until ready.
        if (cache_init_busy_q) begin
            probe_hit_o   = 1'b0;
            probe_rdata_o = 32'd0;
        end
    end

    logic [31:0] miss_addr_q;
    logic [7:0]  miss_index_q;
    logic [5:0]  miss_tag_q;
    logic [1:0]  miss_word_q;
    logic [2:0]  issue_count_q;
    logic [2:0]  response_count_q;
    logic [31:0] miss_word_data_q;

    wire load_hit_req  = !cache_init_busy_q && (state_q == S_IDLE) &&
                         cpu_req_valid_i && !cpu_req_write_i && cpu_hit;
    wire load_miss_req = !cache_init_busy_q && (state_q == S_IDLE) &&
                         cpu_req_valid_i && !cpu_req_write_i && !cpu_hit;
    wire store_req     = !cache_init_busy_q && (state_q == S_IDLE) &&
                         cpu_req_valid_i && cpu_req_write_i;
    wire store_fire    = store_req && mem_req_ready_i;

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
                        end else if (cpu_hit) begin
                            cpu_req_ready_o = 1'b1;
                            cpu_rsp_valid_o = 1'b1;
                            cpu_rsp_rdata_o = cpu_hit_data;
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
    end

    assign busy_o = cache_init_busy_q || (state_q != S_IDLE);

    assign stat_load_hit_o  = load_hit_req && cpu_rsp_ready_i;
    assign stat_load_miss_o = load_miss_req;
    assign stat_store_hit_o = store_fire && cpu_hit;
    assign stat_store_miss_o = store_fire && !cpu_hit;
    assign stat_refill_wait_o = (state_q == S_REFILL) ||
                                (state_q == S_REFILL_COMMIT);

    logic        wr_cmd_valid_q;
    logic [7:0]  wr_cmd_index_q;
    logic [1:0]  wr_cmd_word_q;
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
            valid_mem[cpu_index] <= 1'b0;
        end else if (state_q == S_REFILL_COMMIT) begin
            valid_mem[miss_index_q] <= 1'b1;
        end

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
            cache_init_busy_q <= 1'b1;
            cache_init_index_q <= 8'd0;
            miss_addr_q      <= 32'd0;
            miss_index_q     <= 8'd0;
            miss_tag_q       <= 6'd0;
            miss_word_q      <= 2'd0;
            issue_count_q    <= 3'd0;
            response_count_q <= 3'd0;
            miss_word_data_q <= 32'd0;
            wr_cmd_valid_q   <= 1'b0;
            wr_cmd_index_q   <= 8'd0;
            wr_cmd_word_q    <= 2'd0;
            wr_cmd_data_q    <= 32'd0;
            wr_cmd_be_q      <= 4'b0000;
            wr_cmd_tag_valid_q <= 1'b0;
            wr_cmd_tag_q     <= 6'd0;
        end else begin
            wr_cmd_valid_q     <= 1'b0;
            wr_cmd_tag_valid_q <= 1'b0;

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
                        state_q <= S_RESP;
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

`ifdef VERILATOR
    always_ff @(posedge clk) begin
        if (!rst) begin
            assert (!(mem_rsp_valid_i && state_q != S_REFILL))
                else $fatal(1, "DCache received an unexpected DRAM response");
            assert (!(cpu_req_valid_i && cpu_req_addr_i[31:18] != DRAM_BASE[31:18]))
                else $fatal(1, "Non-DRAM request entered DCache: %08x", cpu_req_addr_i);
        end
    end
`endif

endmodule
