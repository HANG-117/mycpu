module mem_stage (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] mem_pc_i,
    input  wire [31:0] mem_instr_i,
    input  wire [31:0] alu_result_i,      // ALU 计算结果（访存地�?�?
    input  wire [31:0] mem_rs2_val_i,     // Store 要写入的源数�?
    input  wire [4:0]  mem_rd_i,
    input  wire [31:0] mem_imm_i,
    input  wire        mem_exec_i,
    input  wire        mem_load_i,
    input  wire        mem_store_i,
    input  wire        mem_branch_i,
    input  wire        mem_rd_valid_i,
           
    input  wire        mem_unsigned_i,    // 无符号加载标志（对应 ex_mem_mem_unsigned_o�?
    input  wire [1:0]  mem_size_i,        // 访存宽度（对�? ex_mem_mem_size_o�?
    input  wire        mem_read_i,        // 读使�?
    input  wire        mem_write_i,       // 写使�?

    output wire [31:0] perip_addr_o,       // 数据 RAM 地址（字对齐�?
    output reg  [31:0] perip_wdata_o,      // 写入 RAM 的数�?
    output wire        perip_wen_o,         // RAM 写使�?
    output wire [1:0]  perip_mask_o,       // 写入方式编码：直接等�? funct3[1:0]（即 mem_size_i�?
    input  wire [31:0] perip_rdata_i,      // �? RAM 读出的数�?

    output reg  [31:0] mem_result_o,      // �?终写回寄存器的数�?
    output reg         addr_exception_o,  // 地址未对齐异常标�?
    output wire        mem_stall_o,       // LSU 是否�?要停顿流水线（当前恒�?0�?
    output logic        mem_is_nop_o       // MEM阶段是否为空操作（NOP�?
);

    // 地址计算（组合�?�辑�?
    assign perip_addr_o = alu_result_i[31:0];
    assign perip_wen_o  = mem_write_i && !addr_exception_o;
    wire [1:0] addr_offset = alu_result_i[1:0]; // 字节地址偏移
    wire [2:0] funct3      = {mem_unsigned_i, mem_size_i}; // 拼接访问类型

    // 地址对齐�?�?
    always @(*) begin
        addr_exception_o = 1'b0;
        if (mem_read_i || mem_write_i) begin
            case (funct3[1:0])
                2'b10: if (addr_offset != 2'b00)  addr_exception_o = 1'b1; // 字（4 字节）需对齐
                2'b01: if (addr_offset[0] != 1'b0) addr_exception_o = 1'b1; // 半字�?2 字节）需对齐
                default: ;
            endcase
        end
    end

    // perip_mask_o：直接等�? funct3[1:0]（即 mem_size_i），�? decoder 编码决定写入方式
    // 00=SB（字节）�?01=SH（半字）�?10=SW（字�?
    assign perip_mask_o =funct3[1:0];

    // Store 写数据生成（字节/半字�?复制填充整个字）
    always @(*) begin
        perip_wdata_o = 32'b0;
        if (mem_write_i && !addr_exception_o) begin
            case (funct3[1:0])  // 只用宽度�?
                2'b00: perip_wdata_o = {4{mem_rs2_val_i[7:0]}};   // SB：字节复�? ×4
                2'b01: perip_wdata_o = {2{mem_rs2_val_i[15:0]}};  // SH：半字复�? ×2
                2'b10: perip_wdata_o = mem_rs2_val_i;              // SW：直接写
                default: ;
            endcase
        end
    end
    
    // Load 数据选择与符号扩展（纯组合�?�辑，同�?周期内完成）
    always_comb begin
        case (mem_size_i)
            2'b00:
                case(mem_unsigned_i)
                    1'b1: mem_result_o = perip_rdata_i;
                    1'b0: mem_result_o = {{24{perip_rdata_i[7]}} , perip_rdata_i[7:0]};
                endcase
            2'b01:
                case(mem_unsigned_i)
                    1'b1: mem_result_o = perip_rdata_i;
                    1'b0: mem_result_o = {{16{perip_rdata_i[15]}} , perip_rdata_i[15:0]};
                endcase
            2'b10: mem_result_o = perip_rdata_i;
            default: mem_result_o = 32'b0;
        endcase
    end

    // mem_stall_o：当前为纯组合�?�辑读取，无�?停顿
    // 保留输出端口（恒�? 0），保持接口兼容
    assign mem_stall_o = 1'b0;
    
    // MEM 阶段是否�? NOP：如果没有任何内存操作则�? NOP
    assign mem_is_nop_o = !(mem_exec_i || mem_load_i || mem_store_i);

endmodule
