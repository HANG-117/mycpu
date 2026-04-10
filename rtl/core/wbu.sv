module wbu (
    // 来自 MEM/WB 流水线寄存器
    input  wire [4:0]  wb_rd_i,
    input  wire        wb_rd_valid_i,
    input  wire [31:0] wb_alu_result_i,  // ALU 计算结果
    input  wire [31:0] wb_mem_result_i,  // Load 数据
    input  wire [31:0] wb_pc_plus4_i,    // PC+4（JAL/JALR 返回地址）
    input  wire [1:0]  wb_sel_i,         // 写回选择：2'b00=ALU，2'b01=MEM，2'b10=PC+4

    // 写回寄存器堆
    output wire [4:0]  reg_rd_addr_o,    // 目的寄存器地址
    output wire        reg_rd_wen_o,     // 寄存器写使能
    output wire [31:0] reg_rd_wdata_o,   // 写回数据
    output logic       wb_is_nop_o       // WB阶段是否为空操作（NOP）
);

    // 写回数据多路选择
    reg [31:0] wb_data;
    always @(*) begin
        case (wb_sel_i)
            2'b00:   wb_data = wb_alu_result_i;  // R/I/S/U 型指令：写回 ALU 结果
            2'b01:   wb_data = wb_mem_result_i;  // Load 指令：写回内存数据
            2'b10:   wb_data = wb_pc_plus4_i;    // JAL / JALR：写回 PC+4（返回地址）
            default: wb_data = wb_alu_result_i;
        endcase
    end

    assign reg_rd_addr_o  = wb_rd_i;
    assign reg_rd_wen_o   = wb_rd_valid_i;
    assign reg_rd_wdata_o = wb_data;
    
    // WB 阶段是否为 NOP：如果不需要写回寄存器则为 NOP
    assign wb_is_nop_o = !wb_rd_valid_i;

endmodule
