module wbu import cpu_mem_pkg::*; (
    input  mem_wb_data_t data_i,
    input  mem_wb_ctrl_t ctrl_i,
    input  logic         mem_wb_valid_i,

    output logic [4:0]   reg_rd_addr_o,
    output logic         reg_rd_wen_o,
    output logic [31:0]  reg_rd_wdata_o,
    output logic [31:0]  forward_wb_data_o
);

    // ==========================================
    // 1. 处理 Load 指令的数据格式化 (截取字节/半字并扩展)
    // ==========================================
    logic [1:0]  addr_offset;
    logic [7:0]  selected_byte;
    logic [15:0] selected_half;
    logic [31:0] load_formatted_w;

    assign addr_offset = data_i.alu_result[1:0];

    always_comb begin
        // 提取 Byte
        case (addr_offset)
            2'b00: selected_byte = data_i.mem_result[7:0];
            2'b01: selected_byte = data_i.mem_result[15:8];
            2'b10: selected_byte = data_i.mem_result[23:16];
            2'b11: selected_byte = data_i.mem_result[31:24];
        endcase

        // 提取 Half-word
        selected_half = (addr_offset[1] == 1'b0) ? data_i.mem_result[15:0] : data_i.mem_result[31:16];

        // 符号/零扩展
        case (ctrl_i.mem_size)
            2'b00: load_formatted_w = ctrl_i.mem_unsigned ? {24'b0, selected_byte} : {{24{selected_byte[7]}}, selected_byte};
            2'b01: load_formatted_w = ctrl_i.mem_unsigned ? {16'b0, selected_half} : {{16{selected_half[15]}}, selected_half};
            default: load_formatted_w = data_i.mem_result; 
        endcase
    end

    // ==========================================
    // 2. 选择最终要写回通用寄存器的数据
    // ==========================================
    logic [31:0] final_wb_data;
    
    always_comb begin
        // 使用结构体 ctrl_i.wb_sel 和 data_i.xxx
        case (ctrl_i.wb_sel)
            3'b000: final_wb_data = data_i.alu_result;
            3'b001: final_wb_data = load_formatted_w; 
            3'b010: final_wb_data = data_i.pc_plus4;
            3'b011: final_wb_data = data_i.mul_result;
            3'b100: final_wb_data = data_i.div_result;
            3'b101: final_wb_data = data_i.csr_rdata;
            default: final_wb_data = data_i.alu_result;
        endcase
    end

    // ==========================================
    // 3. 输出赋值
    // ==========================================
    assign reg_rd_addr_o     = data_i.rd;
    assign reg_rd_wen_o      = ctrl_i.rd_valid & mem_wb_valid_i;
    assign reg_rd_wdata_o    = final_wb_data;
    
    assign forward_wb_data_o = final_wb_data; 

endmodule