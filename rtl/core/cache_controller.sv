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

    // --- [MODIFIED] SRAM 存储阵列声明 ---
    // 256 行，每行 131 位宽
    // [130] = Valid, [129:128] = Tag, [127:0] = Data
    reg [130:0] cache_sram [0:255]; 

    // --- [MODIFIED] 从 SRAM 读出的当前行数据 ---
    wire [130:0] current_line = cache_sram[pc_index];
    wire         line_valid   = current_line[130];
    wire [1:0]   line_tag     = current_line[129:128];
    wire [127:0] line_data    = current_line[127:0];

    // Hit 的条件：有效位为 1，且 Tag 匹配，且 CPU 确实发起了读请求
    wire cache_hit  = cpu_read_req && line_valid && (line_tag == pc_tag);
    wire cache_miss = cpu_read_req && (!line_valid || (line_tag != pc_tag));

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

    // 3. 返回给 CPU 的数据
    reg [31:0] selected_word;
    always @(*) begin
        case (pc_offset[3:2]) 
            2'b00: selected_word = line_data[31:0];
            2'b01: selected_word = line_data[63:32];
            2'b10: selected_word = line_data[95:64];
            2'b11: selected_word = line_data[127:96];
        endcase
    end
    assign cpu_data_out = selected_word;

    // 4. 对 SRAM 阵列的写入更新 
    integer i;
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            for (i = 0; i < 256; i = i + 1) begin
                cache_sram[i] <= 131'b0; // [MODIFIED] 复位宽度改为 131 位
            end
        end else if (current_state == REFILL) begin
            // 拼接方式：1位 Valid(1'b1) + 2位 Tag + 128位 Data
            cache_sram[pc_index] <= {1'b1, pc_tag, mem_read_data};
        end
    end

endmodule