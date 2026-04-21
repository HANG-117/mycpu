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
    output wire        perip_wen_o,       
    
    // 【优雅回调】：改回原汁原味的 2-bit 掩码，只传宽度信息，不污染总线
    output wire [1:0]  perip_mask_o,       
    
    input  wire [31:0] perip_rdata_i,     // BRAM 读出的 32 位原始数据
    output reg  [31:0] mem_result_o,      
    output reg         addr_exception_o,  
    output wire        mem_stall_o,       
    output logic       mem_is_nop_o       
);

    wire [1:0] addr_offset = alu_result_i[1:0]; 
    wire [2:0] funct3      = {mem_unsigned_i, mem_size_i}; 

    // 1. 地址对齐检查逻辑
    always @(*) begin
        addr_exception_o = 1'b0;
        if (mem_read_i || mem_write_i) begin
            case (funct3[1:0])
                2'b10: if (addr_offset != 2'b00)  addr_exception_o = 1'b1; 
                2'b01: if (addr_offset[0] != 1'b0) addr_exception_o = 1'b1; 
                default: ;
            endcase
        end
    end

    // 2. Load 指令 1拍延迟吸收状态机 (适配 BRAM 同步读)
    logic mem_wait_q;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            mem_wait_q <= 1'b0;
        end else if (mem_read_i && !addr_exception_o && !mem_wait_q) begin
            mem_wait_q <= 1'b1; 
        end else begin
            mem_wait_q <= 1'b0; 
        end
    end
    
    assign mem_stall_o = mem_read_i && !addr_exception_o && !mem_wait_q;

    // 3. 访存控制信号生成
    assign perip_addr_o = alu_result_i; 
    assign perip_wen_o  = mem_write_i && !addr_exception_o;
    
    // 直接透传 2-bit 大小给总线，把 4-bit 解码任务交给 dram_driver
    assign perip_mask_o = funct3[1:0];

    // 4. Store 写数据生成（字节/半字在全总线上铺满复制）
    always @(*) begin
        perip_wdata_o = 32'b0;
        if (mem_write_i && !addr_exception_o) begin
            case (funct3[1:0])
                2'b00: perip_wdata_o = {4{mem_rs2_val_i[7:0]}};   // SB铺满
                2'b01: perip_wdata_o = {2{mem_rs2_val_i[15:0]}};  // SH铺满
                2'b10: perip_wdata_o = mem_rs2_val_i;             // SW直接写
                default: ;
            endcase
        end
    end
    
    // 5. Load 数据对齐与符号扩展 (纯硬件物理实现，必须保留！)
    logic [31:0] shifted_rdata;
    always_comb begin
        case (addr_offset)
            2'b00: shifted_rdata = perip_rdata_i;
            2'b01: shifted_rdata = perip_rdata_i >> 8;
            2'b10: shifted_rdata = perip_rdata_i >> 16;
            2'b11: shifted_rdata = perip_rdata_i >> 24;
        endcase
    end

    always_comb begin
        case (mem_size_i)
            2'b00: // LB/LBU
                if (mem_unsigned_i) mem_result_o = {24'b0, shifted_rdata[7:0]}; 
                else                mem_result_o = {{24{shifted_rdata[7]}} , shifted_rdata[7:0]}; 
            2'b01: // LH/LHU
                if (mem_unsigned_i) mem_result_o = {16'b0, shifted_rdata[15:0]}; 
                else                mem_result_o = {{16{shifted_rdata[15]}} , shifted_rdata[15:0]}; 
            2'b10: // LW
                mem_result_o = shifted_rdata; 
            default: mem_result_o = 32'b0;
        endcase
    end

    assign mem_is_nop_o = !(mem_exec_i || mem_load_i || mem_store_i);

endmodule