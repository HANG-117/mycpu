module mem_stage (
    input  wire        clk,
    input  wire        rst,
    
    input  wire [31:0] mem_pc_i,
    input  wire [31:0] mem_instr_i,
    input  wire [31:0] alu_result_i,
    input  wire [31:0] mem_rs2_val_i,
    input  wire [4:0]  mem_rd_i,
    input  wire [31:0] mem_imm_i,
    input  wire        mem_exec_i,
    input  wire        mem_load_i,
    input  wire        mem_store_i,
    input  wire        mem_branch_i,
    input  wire        mem_rd_valid_i,
    input  wire        mem_unsigned_i,    
    input  wire [1:0]  mem_size_i,        
    input  wire        mem_read_i,        
    input  wire        mem_write_i,       

    output wire [31:0] perip_addr_o,      
    output reg  [31:0] perip_wdata_o,     
    output wire        perip_wen_o,       // 控制总写使能的 1 位开关
    output logic [3:0] perip_wea_o,       // 控制具体写哪几个字节的 4 位精准掩码
    output wire  [1:0] perip_mask_o,      // 兼容旧接口的 2 位掩码（给外设备用）
    
    input  wire [31:0] perip_rdata_i,
    
    output reg  [31:0] mem_result_o,      
    output reg         addr_exception_o,  
    output wire        mem_stall_o,       
    output logic       mem_is_nop_o       
);

    wire [1:0] addr_offset = alu_result_i[1:0];

    // ====================================================================
    // 1. 停顿状态机 (处理 BRAM 的 1 拍读取延迟)
    // ====================================================================
    logic mem_wait_q;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) mem_wait_q <= 1'b0;
        else if (mem_load_i && !mem_wait_q) mem_wait_q <= 1'b1;
        else mem_wait_q <= 1'b0;
    end
    assign mem_stall_o = mem_load_i && !mem_wait_q;

    // ====================================================================
    // 2. 物理内存基础连线
    // ====================================================================
    assign perip_addr_o = alu_result_i & 32'hfffffffc; // 地址 4 字节对齐
    assign perip_wen_o  = mem_store_i && !mem_stall_o; //防止停顿时重复触发外设写操作
    assign perip_mask_o = mem_size_i;                  // 原始 size 透传

    // ====================================================================
    // 3. Vivado 硬件直连版: Store 操作 (写内存) 
    // 彻底切断对 perip_rdata_i 的依赖，使用“掩码生成 + 数据广播”
    // ====================================================================

    // 3.1 生成 4-bit 精准字节写掩码
    always_comb begin
        perip_wea_o = 4'b0000;
        if (mem_store_i) begin
            case (mem_size_i)
                2'b00: perip_wea_o = 4'b0001 << addr_offset;                 // SB: 点亮 1 个字节
                2'b01: perip_wea_o = 4'b0011 << {addr_offset[1], 1'b0};      // SH: 点亮 2 个字节
                2'b10: perip_wea_o = 4'b1111;                                // SW: 4 字节全开
                default: perip_wea_o = 4'b0000;
            endcase
        end
    end

    // 3.2 数据无脑广播 (切断读改写)
    always_comb begin
        case (mem_size_i)
            // SB: 把最低字节复制 4 份铺满 32 位，BRAM 会根据掩码只存入对应的那 1 个字节
            2'b00: perip_wdata_o = {4{mem_rs2_val_i[7:0]}};
            // SH: 把低半字复制 2 份铺满 32 位，BRAM 会根据掩码只存入对应的 2 个字节
            2'b01: perip_wdata_o = {2{mem_rs2_val_i[15:0]}};
            // SW: 全字原样输出
            default: perip_wdata_o = mem_rs2_val_i;
        endcase
    end

    // ====================================================================
    // 4. Load 操作 (读内存) - 数据截取与符号扩展
    // ====================================================================
    logic [7:0]  selected_byte;
    logic [15:0] selected_half;

    // 动态截取字节
    assign selected_byte = (addr_offset == 2'b00) ? perip_rdata_i[7:0]   :
                           (addr_offset == 2'b01) ? perip_rdata_i[15:8]  :
                           (addr_offset == 2'b10) ? perip_rdata_i[23:16] :
                                                    perip_rdata_i[31:24];

    // 动态截取半字
    assign selected_half = (addr_offset[1] == 1'b0) ? perip_rdata_i[15:0] :
                                                      perip_rdata_i[31:16];

    always_comb begin
        if (mem_load_i) begin
            case (mem_size_i)
                2'b00: mem_result_o = mem_unsigned_i ? {24'b0, selected_byte} : {{24{selected_byte[7]}}, selected_byte};
                2'b01: mem_result_o = mem_unsigned_i ? {16'b0, selected_half} : {{16{selected_half[15]}}, selected_half};
                default: mem_result_o = perip_rdata_i;
            endcase
        end else begin
            mem_result_o = alu_result_i; // 如果不是 Load 指令，透传 ALU 结果
        end
    end

    // ====================================================================
    // 5. 异常判断与气泡标记
    // ====================================================================
    always_comb begin
        addr_exception_o = 1'b0;
        if (mem_load_i || mem_store_i) begin
            case (mem_size_i)
                2'b10: if (addr_offset != 2'b00)   addr_exception_o = 1'b1; // Word 未对齐
                2'b01: if (addr_offset[0] != 1'b0) addr_exception_o = 1'b1; // Half-word 未对齐
                default: ;
            endcase
        end
    end

    // 标记当前阶段是否为空操作
    assign mem_is_nop_o = !(mem_load_i || mem_store_i);

endmodule