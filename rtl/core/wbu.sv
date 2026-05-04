module wbu (
    // 来自 MEM/WB 流水线寄存器
    input  wire [4:0]  wb_rd_i,
    input  wire        wb_rd_valid_i,
    input  wire [31:0] wb_alu_result_i,  // ALU 计算结果
    input  wire [31:0] wb_mem_result_i,  // Load 数据
    input  wire [31:0] wb_pc_plus4_i,    // PC+4（JAL/JALR 返回地址）
    input  wire [1:0]  wb_sel_i,         // 写回选择：2'b00=ALU，2'b01=MEM，2'b10=PC+4
    input  wire        mem_wb_valid_i,    // MEM/WB 级是否有效（用于控制冒险时的写回）
    // 写回寄存器堆
    output wire [4:0]  reg_rd_addr_o,    // 目的寄存器地址
    output wire        reg_rd_wen_o,     // 寄存器写使能
    output wire [31:0] reg_rd_wdata_o
);

    // 写回数据多路选择（使用连续赋值替代 always 块，避免 xsim X 态初始化 FATAL）
    wire [31:0] wb_data = (wb_sel_i == 2'b01) ? wb_mem_result_i :
                          (wb_sel_i == 2'b10) ? wb_pc_plus4_i   :
                                                wb_alu_result_i;

    assign reg_rd_addr_o  = wb_rd_i;
    assign reg_rd_wen_o   = wb_rd_valid_i & mem_wb_valid_i;
    assign reg_rd_wdata_o = wb_data;
    

endmodule
