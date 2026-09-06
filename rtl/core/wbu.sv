module wbu (
    // 来自 MEM/WB 流水线寄存器
    input  wire [4:0]  wb_rd_i,
    input  wire        wb_rd_valid_i,
    input  wire [31:0] wb_alu_result_i,  // ALU 计算结果
    input  wire [31:0] wb_mem_result_i,  // Load 数据
    input  wire [31:0] wb_mul_result_i,  // 乘法结果
    input  wire [31:0] wb_div_result_i,  // 除法结果
    input  wire [31:0] wb_pc_plus4_i,    // PC+4（JAL/JALR 返回地址）
    input  wire [2:0]  wb_sel_i,         // 写回选择：3'b000=ALU，3'b001=MEM，3'b010=PC+4，3'b011=MUL，3'b100=DIV
    input  wire        mem_wb_valid_i,    // MEM/WB 级是否有效（用于控制冒险时的写回）
    // 写回寄存器堆
    output wire [4:0]  reg_rd_addr_o,    // 目的寄存器地址
    output wire        reg_rd_wen_o,     // 寄存器写使能
    output wire [31:0] reg_rd_wdata_o
);

    // 写回数据多路选择
    reg [31:0] wb_data;
    always @(*) begin
        case (wb_sel_i)
            3'b000:  wb_data = wb_alu_result_i;  // R/I/S/U 型指令：写回 ALU 结果
            3'b001:  wb_data = wb_mem_result_i;  // Load 指令：写回内存数据
            3'b010:  wb_data = wb_pc_plus4_i;    // JAL / JALR：写回 PC+4（返回地址）
            3'b011:  wb_data = wb_mul_result_i;  // MUL*：写回乘法结果
            3'b101:  wb_data = 32'b0;
            3'b100:  wb_data = wb_div_result_i;  // DIV*/REM*：写回除法/取余结果
            default: wb_data = wb_alu_result_i;
        endcase
    end

    assign reg_rd_addr_o  = wb_rd_i;
    assign reg_rd_wen_o   = wb_rd_valid_i & mem_wb_valid_i;
    assign reg_rd_wdata_o = wb_data;
    

endmodule
