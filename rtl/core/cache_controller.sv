module cache_controller (
    input  wire         clk,
    input  wire         rstn,

    // --- CPU 侧接口 ---
    input  wire [13:0]  cpu_pc,          // [MODIFIED] CPU 请求的地址改为 14-bit
    input  wire         cpu_read_req,    
    output wire [31:0]  cpu_data_out,    
    output wire         cpu_stall,       

    // --- Main Memory (主存) 侧接口 ---
    output wire [13:0]  mem_read_addr,   // [MODIFIED] 传给主存的地址也对应改为 14-bit
    output wire         mem_read_req,    
    input  wire         mem_read_ready,  
    input  wire [127:0] mem_read_data    
);

    // ============================================================
    // Cache 统计计数器 (通过 verilator public 导出给 C++ 测试平台)
    // ============================================================
    reg [31:0] cache_hit_count    /*verilator public*/;
    reg [31:0] cache_miss_count   /*verilator public*/;
    reg [31:0] cache_access_count /*verilator public*/;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            cache_hit_count    <= 32'b0;
            cache_miss_count   <= 32'b0;
            cache_access_count <= 32'b0;
        end else begin
            if (cpu_read_req) begin
                cache_access_count <= cache_access_count + 1;
                if (cache_hit) begin
                    cache_hit_count <= cache_hit_count + 1;
                end else begin
                    cache_miss_count <= cache_miss_count + 1;
                end
            end
        end
    end



    // 定义状态机的三个状态 
    localparam [1:0] 
        COMPARE  = 2'b00,  
        WAIT_MEM = 2'b01,
        REFILL   = 2'b10;

    reg [1:0] current_state, next_state;

    // --- [MODIFIED] 地址拆解 ---
    // 总计 14 位：Tag(2位) + Index(8位) + Offset(4位)
    wire [1:0]  pc_tag   = cpu_pc[13:12]; // Tag 变成 2 位
    wire [7:0]  pc_index = cpu_pc[11:4];  // Index 保持 8 位 (对应 256 行)
    wire [3:0]  pc_offset= cpu_pc[3:0];   // Offset 保持 4 位 (对应 16 Bytes)

    // ============================================================
    // 四路组相联 Cache 存储阵列
    // ============================================================
    // 256 组 (sets)，每组 4 路 (ways)
    // 每路 131 位: [130] = Valid, [129:128] = Tag, [127:0] = Data
    reg [130:0] cache_sram_way0 [0:255];
    reg [130:0] cache_sram_way1 [0:255];
    reg [130:0] cache_sram_way2 [0:255];
    reg [130:0] cache_sram_way3 [0:255];

    // --- 从各 Way 的 SRAM 读出的当前行数据 ---
    wire [130:0] current_line_way0 = cache_sram_way0[pc_index];
    wire [130:0] current_line_way1 = cache_sram_way1[pc_index];
    wire [130:0] current_line_way2 = cache_sram_way2[pc_index];
    wire [130:0] current_line_way3 = cache_sram_way3[pc_index];

    wire         line_valid_way0 = current_line_way0[130];
    wire         line_valid_way1 = current_line_way1[130];
    wire         line_valid_way2 = current_line_way2[130];
    wire         line_valid_way3 = current_line_way3[130];

    wire [1:0]   line_tag_way0   = current_line_way0[129:128];
    wire [1:0]   line_tag_way1   = current_line_way1[129:128];
    wire [1:0]   line_tag_way2   = current_line_way2[129:128];
    wire [1:0]   line_tag_way3   = current_line_way3[129:128];

    wire [127:0] line_data_way0  = current_line_way0[127:0];
    wire [127:0] line_data_way1  = current_line_way1[127:0];
    wire [127:0] line_data_way2  = current_line_way2[127:0];
    wire [127:0] line_data_way3  = current_line_way3[127:0];

    // --- 各 Way 的 Hit 判断 ---
    wire hit_way0 = cpu_read_req && line_valid_way0 && (line_tag_way0 == pc_tag);
    wire hit_way1 = cpu_read_req && line_valid_way1 && (line_tag_way1 == pc_tag);
    wire hit_way2 = cpu_read_req && line_valid_way2 && (line_tag_way2 == pc_tag);
    wire hit_way3 = cpu_read_req && line_valid_way3 && (line_tag_way3 == pc_tag);

    // 整体 Hit / Miss
    wire cache_hit  = hit_way0 || hit_way1 || hit_way2 || hit_way3;
    wire cache_miss = cpu_read_req && !cache_hit;

    // --- 命中哪一路的编码 (用于数据选择) ---
    reg [1:0] hit_way_id;
    always @(*) begin
        if      (hit_way0) hit_way_id = 2'd0;
        else if (hit_way1) hit_way_id = 2'd1;
        else if (hit_way2) hit_way_id = 2'd2;
        else if (hit_way3) hit_way_id = 2'd3;
        else               hit_way_id = 2'd0; // miss 时无所谓
    end

    // ============================================================
    // 伪 LRU (PLRU) 替换策略
    // ============================================================
    // 每组使用 3 位二叉树 PLRU (Tree-based Pseudo LRU)
    // 树节点: bit[2] 决定左/右子树方向, bit[1] 决定左子树的子方向, bit[0] 决定右子树的子方向
    // 0 = 指向左边/下路, 1 = 指向右边/上路
    // 初始值全 0，表示优先替换 way0
    reg [2:0] plru_tree [0:255];

    // 当前组的 PLRU 状态
    wire [2:0] plru_state = plru_tree[pc_index];

    // 根据 PLRU 树决定替换哪一路
    // 树结构:
    //        bit[2]
    //       /      \
    //   bit[1]    bit[0]
    //    /  \      /  \
    //  way0 way1 way2 way3
    reg [1:0] replace_way;
    always @(*) begin
        if (!plru_state[2]) begin
            // 走左子树
            if (!plru_state[1]) replace_way = 2'd0;
            else                replace_way = 2'd1;
        end else begin
            // 走右子树
            if (!plru_state[0]) replace_way = 2'd2;
            else                replace_way = 2'd3;
        end
    end

    // 更新 PLRU 树的组合逻辑 (命中时更新)
    reg [2:0] plru_updated_on_hit;
    always @(*) begin
        case (hit_way_id)
            2'd0: plru_updated_on_hit = {1'b1, 1'b1, plru_state[0]}; // 访问 way0: bit[2]=1(指向右), bit[1]=1(指向way1)
            2'd1: plru_updated_on_hit = {1'b1, 1'b0, plru_state[0]}; // 访问 way1: bit[2]=1(指向右), bit[1]=0(指向way0)
            2'd2: plru_updated_on_hit = {1'b0, plru_state[1], 1'b1}; // 访问 way2: bit[2]=0(指向左), bit[0]=1(指向way3)
            2'd3: plru_updated_on_hit = {1'b0, plru_state[1], 1'b0}; // 访问 way3: bit[2]=0(指向左), bit[0]=0(指向way2)
            default: plru_updated_on_hit = plru_state;
        endcase
    end

    // 更新 PLRU 树的组合逻辑 (miss 替换时更新，被替换的 way 变成最近使用)
    reg [2:0] plru_updated_on_replace;
    always @(*) begin
        case (replace_way)
            2'd0: plru_updated_on_replace = {1'b1, 1'b1, plru_state[0]};
            2'd1: plru_updated_on_replace = {1'b1, 1'b0, plru_state[0]};
            2'd2: plru_updated_on_replace = {1'b0, plru_state[1], 1'b1};
            2'd3: plru_updated_on_replace = {1'b0, plru_state[1], 1'b0};
            default: plru_updated_on_replace = plru_state;
        endcase
    end

    // 第一段：时序逻辑，更新当前状态
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            current_state <= COMPARE;
        end else begin
            current_state <= next_state;
        end
    end

    // 第二段：组合逻辑，决定次态 (Next State)
    always @(*) begin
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
            
            default: next_state = COMPARE;
        endcase
    end

    // 第三段：输出控制

    // 1. 给主存的信号
    assign mem_read_req  = (current_state == WAIT_MEM);
    // [MODIFIED] 要读取的主存块地址：去掉 offset 后补 0，对齐 16 字节边界，位宽为 14-bit
    assign mem_read_addr = {cpu_pc[13:4], 4'b0000}; 

    // 2. 给 CPU 的 Stall 信号
    assign cpu_stall = (current_state != COMPARE) || cache_miss;

    // 3. 返回给 CPU 的数据 (从命中路中选择)
    reg [127:0] hit_line_data;
    always @(*) begin
        case (hit_way_id)
            2'd0: hit_line_data = line_data_way0;
            2'd1: hit_line_data = line_data_way1;
            2'd2: hit_line_data = line_data_way2;
            2'd3: hit_line_data = line_data_way3;
            default: hit_line_data = line_data_way0;
        endcase
    end

    reg [31:0] selected_word;
    always @(*) begin
        case (pc_offset[3:2]) 
            2'b00: selected_word = hit_line_data[31:0];
            2'b01: selected_word = hit_line_data[63:32];
            2'b10: selected_word = hit_line_data[95:64];
            2'b11: selected_word = hit_line_data[127:96];
        endcase
    end
    assign cpu_data_out = selected_word;

    // 4. 对 SRAM 阵列的写入更新 (REFILL 阶段)
    // 不复位 SRAM 内容（valid 位在第一次 miss 时被填充），
    // 避免 for 循环非阻塞赋值导致 Verilator BLKLOOPINIT 错误
    always @(posedge clk) begin
        if (current_state == REFILL) begin
            // 根据替换策略选择要写入的 Way
            case (replace_way)
                2'd0: cache_sram_way0[pc_index] <= {1'b1, pc_tag, mem_read_data};
                2'd1: cache_sram_way1[pc_index] <= {1'b1, pc_tag, mem_read_data};
                2'd2: cache_sram_way2[pc_index] <= {1'b1, pc_tag, mem_read_data};
                2'd3: cache_sram_way3[pc_index] <= {1'b1, pc_tag, mem_read_data};
            endcase
        end
    end

    // 5. PLRU 树更新 (在 Hit 或 REFILL 时更新)
    // 不复位 PLRU 树内容（初始值在仿真开始时为 X，但第一次 miss 时会正确初始化）
    // 避免 for 循环非阻塞赋值导致 Verilator BLKLOOPINIT 错误
    always @(posedge clk) begin
        if (cache_hit && (current_state == COMPARE)) begin
            // 命中时更新 PLRU
            plru_tree[pc_index] <= plru_updated_on_hit;
        end else if (current_state == REFILL) begin
            // 替换时更新 PLRU
            plru_tree[pc_index] <= plru_updated_on_replace;
        end
    end

endmodule
