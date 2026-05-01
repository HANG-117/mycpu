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
    output wire        perip_wen_o,       // 外设写使能信号，1位有效
    output logic [3:0] perip_wea_o,       // 控制具体写的哪些字节，4位标准信号
    output wire  [1:0] perip_mask_o,      // 数据旧接口的2位掩码（兼容旧设备用）
    
    input  wire [31:0] perip_rdata_i,
    
    output reg  [31:0] mem_result_o,      
    output reg         addr_exception_o,  
    output wire        mem_stall_o,       
    output logic       mem_is_nop_o       
);

    wire [1:0] addr_offset = alu_result_i[1:0];

    // ====================================================================
    // 1. 暂停状态机（模拟 BRAM 的1周期读取延迟）
    // ====================================================================
    logic mem_wait_q;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) mem_wait_q <= 1'b0;
        else if (mem_load_i && !mem_wait_q) mem_wait_q <= 1'b1;
        else mem_wait_q <= 1'b0;
    end
    assign mem_stall_o = mem_load_i && !mem_wait_q;

    // ====================================================================
    // 2. 生成内存访问信号
    // ====================================================================
    assign perip_addr_o = alu_result_i & 32'hfffffffc; // 地址4字节对齐
    assign perip_wen_o  = mem_store_i && !mem_stall_o; // 防止暂停时重复产生写信号
    assign perip_mask_o = mem_size_i;                  // 原始 size 透传

    // ====================================================================
    // 3. Vivado硬件直连方式：Store操作（写内存）
    // 关键是对 perip_rdata_i 的读写同时使用。广播写数据 + 数据广播
    // ====================================================================

    // 3.1 生成4-bit标准字节写使能
    always_comb begin
        perip_wea_o = 4'b0000;
        if (mem_store_i) begin
            case (mem_size_i)
                2'b00: perip_wea_o = 4'b0001 << addr_offset;                 // SB: 写入1个字节
                2'b01: perip_wea_o = 4'b0011 << {addr_offset[1], 1'b0};      // SH: 写入2个字节
                2'b10: perip_wea_o = 4'b1111;                                // SW: 4字节全写
                default: perip_wea_o = 4'b0000;
            endcase
        end
    end

    // 3.2 广播写数据（同时读写）
    always_comb begin
        case (mem_size_i)
            // SB: 把单字节复制4份到32位，BRAM硬件只会写入对应的1个字节
            2'b00: perip_wdata_o = {4{mem_rs2_val_i[7:0]}};
            // SH: 把低半字复制2份到32位，BRAM硬件只会写入对应的2个字节
            2'b01: perip_wdata_o = {2{mem_rs2_val_i[15:0]}};
            // SW: 全中原样传递
            default: perip_wdata_o = mem_rs2_val_i;
        endcase
    end

    // ====================================================================
    // 4. Load 操作 (读内存) - 暴力单层 LUT 拍平版
    // ====================================================================
    logic [7:0]  selected_byte;
    logic [15:0] selected_half;

    // 强迫综合器使用单级 LUT6 提取 Byte，杜绝移位器生成的 MUXF7/F8
    always_comb begin
        case (addr_offset)
            2'b00: selected_byte = perip_rdata_i[7:0];
            2'b01: selected_byte = perip_rdata_i[15:8];
            2'b10: selected_byte = perip_rdata_i[23:16];
            2'b11: selected_byte = perip_rdata_i[31:24];
        endcase
    end

    // 强迫综合器使用单级 LUT 提取 Half-word
    assign selected_half = (addr_offset[1] == 1'b0) ? perip_rdata_i[15:0] : perip_rdata_i[31:16];

    // 【核心魔术】：无条件格式化，彻底砍掉 if (mem_load_i) 的控制层级延迟
    // 去除与 alu_result_i 的冗余 MUX，WBU 会根据指令类型自行选择拿哪根线的数据
    always_comb begin
        case (mem_size_i)
            2'b00: mem_result_o = mem_unsigned_i ? {24'b0, selected_byte} : {{24{selected_byte[7]}}, selected_byte};
            2'b01: mem_result_o = mem_unsigned_i ? {16'b0, selected_half} : {{16{selected_half[15]}}, selected_half};
            default: mem_result_o = perip_rdata_i; // SW 指令直接输出，0 延迟
        endcase
    end

    // ====================================================================
    // 5. 异常检测与地址对齐
    // ====================================================================
    always_comb begin
        addr_exception_o = 1'b0;
        if (mem_load_i || mem_store_i) begin
            case (mem_size_i)
                2'b10: if (addr_offset != 2'b00)   addr_exception_o = 1'b1; // Word未对齐
                2'b01: if (addr_offset[0] != 1'b0) addr_exception_o = 1'b1; // Half-word未对齐
                default: ;
            endcase
        end
    end

    // 标记当前指令是否为NOP
    assign mem_is_nop_o = !(mem_load_i || mem_store_i);

endmodule