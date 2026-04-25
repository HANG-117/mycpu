import cpu_pkg::*; // 导入全局结构体包

module mem_stage (
    input  wire        clk,
    input  wire        rst,
    
    // ====================================================================
    // 1. 【打包的控制流与元数据】(代替了原先十几个控制和透传信号)
    // ====================================================================
    input  ctrl_t      mem_ctrl_i,

    // ====================================================================
    // 2. 【独立的数据流】
    // ====================================================================
    input  wire [31:0] alu_result_i,
    input  wire [31:0] mem_rs2_val_i,

    // ====================================================================
    // 3. 【外设/BRAM 接口】(保持原样)
    // ====================================================================
    output wire [31:0] perip_addr_o,      
    output reg  [31:0] perip_wdata_o,     
    output wire        perip_wen_o,       
    output logic [3:0] perip_wea_o,       
    output wire [1:0]  perip_mask_o,      
    input  wire [31:0] perip_rdata_i,
    
    // ====================================================================
    // 4. 【本阶段输出结果与状态】(保持原样)
    // ====================================================================
    output reg  [31:0] mem_result_o,      
    output reg         addr_exception_o,  
    output wire        mem_stall_o,       
    output logic       mem_is_nop_o       
);

    wire [1:0] addr_offset = alu_result_i[1:0];

    // ====================================================================
    // 1. 停顿状态机 (保留原版 BRAM 延迟等待逻辑)
    // ====================================================================
    logic mem_wait_q;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) mem_wait_q <= 1'b0;
        else if (mem_ctrl_i.load && !mem_wait_q) mem_wait_q <= 1'b1;
        else mem_wait_q <= 1'b0;
    end
    assign mem_stall_o = mem_ctrl_i.load && !mem_wait_q;

    // ====================================================================
    // 2. 内存接口通用信号
    // ====================================================================
    assign perip_addr_o = alu_result_i & 32'hfffffffc; 
    assign perip_wen_o  = mem_ctrl_i.store && !mem_stall_o; 
    assign perip_mask_o = mem_ctrl_i.mem_size;                  

    // ====================================================================
    // 3. Vivado 硬件直接映射: Store 掩码与数据广播
    // ====================================================================
    // 3.1 生成 4-bit 字节掩码
    always_comb begin
        perip_wea_o = 4'b0000;
        if (mem_ctrl_i.store) begin
            case (mem_ctrl_i.mem_size)
                2'b00: perip_wea_o = 4'b0001 << addr_offset;                 // SB
                2'b01: perip_wea_o = 4'b0011 << {addr_offset[1], 1'b0};      // SH
                2'b10: perip_wea_o = 4'b1111;                                // SW
                default: perip_wea_o = 4'b0000;
            endcase
        end
    end

    // 3.2 写数据广播
    always_comb begin
        case (mem_ctrl_i.mem_size)
            2'b00: perip_wdata_o = {4{mem_rs2_val_i[7:0]}};
            2'b01: perip_wdata_o = {2{mem_rs2_val_i[15:0]}};
            default: perip_wdata_o = mem_rs2_val_i;
        endcase
    end

    // ====================================================================
    // 4. Load 逻辑 - 数据截取与符号扩展
    // ====================================================================
    logic [7:0]  selected_byte;
    logic [15:0] selected_half;

    assign selected_byte = (addr_offset == 2'b00) ? perip_rdata_i[7:0]   :
                           (addr_offset == 2'b01) ? perip_rdata_i[15:8]  :
                           (addr_offset == 2'b10) ? perip_rdata_i[23:16] :
                                                    perip_rdata_i[31:24];

    assign selected_half = (addr_offset[1] == 1'b0) ? perip_rdata_i[15:0] :
                                                      perip_rdata_i[31:16];

    always_comb begin
        if (mem_ctrl_i.load) begin
            case (mem_ctrl_i.mem_size)
                2'b00: mem_result_o = mem_ctrl_i.mem_unsigned ? {24'b0, selected_byte} : {{24{selected_byte[7]}}, selected_byte};
                2'b01: mem_result_o = mem_ctrl_i.mem_unsigned ? {16'b0, selected_half} : {{16{selected_half[15]}}, selected_half};
                default: mem_result_o = perip_rdata_i;
            endcase
        end else begin
            mem_result_o = alu_result_i; // 非 Load 指令透传 ALU 结果
        end
    end

    // ====================================================================
    // 5. 异常判断与气泡标记
    // ====================================================================
    always_comb begin
        addr_exception_o = 1'b0;
        if (mem_ctrl_i.load || mem_ctrl_i.store) begin
            case (mem_ctrl_i.mem_size)
                2'b10: if (addr_offset != 2'b00)   addr_exception_o = 1'b1; 
                2'b01: if (addr_offset[0] != 1'b0) addr_exception_o = 1'b1; 
                default: ;
            endcase
        end
    end

    assign mem_is_nop_o = !(mem_ctrl_i.load || mem_ctrl_i.store);

endmodule