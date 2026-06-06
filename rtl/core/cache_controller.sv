module cache_controller (
    input  wire         clk,
    input  wire         rstn,

    // --- CPU 侧接口 ---
    input  wire [13:0]  cpu_pc,
    input  wire         cpu_read_req,
    output wire [31:0]  cpu_data_out,
    output wire         cpu_stall,

    // --- Main Memory / IROM 侧接口 ---
    output wire [13:0]  mem_read_addr,
    output wire         mem_read_req,
    input  wire         mem_read_ready,
    input  wire [127:0] mem_read_data
);

    // ============================================================
    // 状态机定义
    // ============================================================

    localparam [1:0]
        COMPARE  = 2'b00,
        WAIT_MEM = 2'b01,
        REFILL   = 2'b10;

    logic [1:0] current_state;
    logic [1:0] next_state;

    // ============================================================
    // 地址拆解
    //
    // 14-bit 地址：
    // [13:12] Tag
    // [11:4]  Index
    // [3:0]   Offset，16 Byte cache line
    // ============================================================

    wire [1:0] pc_tag    = cpu_pc[13:12];
    wire [7:0] pc_index  = cpu_pc[11:4];
    wire [3:0] pc_offset = cpu_pc[3:0];

    // ============================================================
    // Cache 存储体
    // cache_data、cache_tag 不复位。cache_valid 单独复位清 0
    // ============================================================

    logic [255:0] cache_valid;

    (* ram_style = "distributed" *)
    logic [1:0] cache_tag [0:255];

    (* ram_style = "distributed" *)
    logic [127:0] cache_data [0:255];

    // 当前 PC 对应的 cache line
    wire         line_valid = cache_valid[pc_index];
    wire [1:0]   line_tag   = cache_tag[pc_index];
    wire [127:0] line_data  = cache_data[pc_index];

    wire tag_match = (line_tag == pc_tag);

    wire cache_hit = (current_state == COMPARE) &&
                     cpu_read_req &&
                     line_valid &&
                     tag_match;

    wire cache_miss = (current_state == COMPARE) &&
                      cpu_read_req &&
                      (!line_valid || !tag_match);

    // ============================================================
    // Miss 地址锁存
    // 不能在 REFILL 阶段继续使用当前 cpu_pc。
    // 因为 miss 期间 PC 可能因为 trap/mret/branch redirect 改变。
    // ============================================================

    logic [13:0] miss_addr_q;

    wire [1:0] miss_tag   = miss_addr_q[13:12];
    wire [7:0] miss_index = miss_addr_q[11:4];

    // ============================================================
    // 状态寄存器、valid 复位、miss 地址锁存
    // ============================================================

    always_ff @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            current_state <= COMPARE;
            miss_addr_q   <= 14'b0;
            cache_valid   <= 256'b0;
        end else begin
            current_state <= next_state;

            // 在 miss 被发现的这个周期末锁存块首地址
            if (cache_miss) begin
                miss_addr_q <= {cpu_pc[13:4], 4'b0000};
            end

            // REFILL 阶段结束时，该行变为有效
            if (current_state == REFILL) begin
                cache_valid[miss_index] <= 1'b1;
            end
        end
    end

    // ============================================================
    // data/tag RAM 写入
    //
    // 注意：
    // 这里没有 reset。
    // 不要给 cache_data/cache_tag 加复位。
    // ============================================================

    always_ff @(posedge clk) begin
        if (current_state == REFILL) begin
            cache_tag[miss_index]  <= miss_tag;
            cache_data[miss_index] <= mem_read_data;
        end
    end

    // ============================================================
    // 次态逻辑
    // ============================================================

    always_comb begin
        next_state = current_state;

        case (current_state)
            COMPARE: begin
                if (cache_miss) begin
                    next_state = WAIT_MEM;
                end
            end

            WAIT_MEM: begin
                if (mem_read_ready) begin
                    next_state = REFILL;
                end
            end

            REFILL: begin
                next_state = COMPARE;
            end

            default: begin
                next_state = COMPARE;
            end
        endcase
    end

    // ============================================================
    // IROM / 主存接口
    // ============================================================

    assign mem_read_req  = (current_state == WAIT_MEM);
    assign mem_read_addr = miss_addr_q;

    // ============================================================
    // CPU stall
    //
    // hit 时不 stall。
    // miss 或 refill/wait 时 stall。
    // ============================================================

    assign cpu_stall = (current_state != COMPARE) || cache_miss;

    // ============================================================
    // 选出 128-bit cache line 中的一个 32-bit instruction
    // ============================================================

    logic [31:0] selected_word;

    always_comb begin
        case (pc_offset[3:2])
            2'b00: selected_word = line_data[31:0];
            2'b01: selected_word = line_data[63:32];
            2'b10: selected_word = line_data[95:64];
            2'b11: selected_word = line_data[127:96];
            default: selected_word = 32'h0000_0013;
        endcase
    end

    // miss / refill 时输出 NOP，避免仿真 X 污染。
    // 真正的有效性仍然由 if_stall + IF_ID_flush 保证。
    assign cpu_data_out = cache_hit ? selected_word : 32'h0000_0013;

endmodule