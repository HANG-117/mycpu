import cpu_pkg::*; // 导入全局结构体包

module wbu (
    // =====================================================================
    // 1. 【打包的控制流与元数据】
    // =====================================================================
    input  ctrl_t      wb_ctrl_i,

    // =====================================================================
    // 2. 【未打包的独立数据流】
    // =====================================================================
    input  wire [31:0] wb_alu_result_i,  // ALU 计算结果
    input  wire [31:0] wb_mem_result_i,  // Load 数据
    input  wire [31:0] wb_pc_plus4_i,    // PC+4（JAL/JALR 返回地址）

    // =====================================================================
    // 3. 【输出到寄存器堆】
    // =====================================================================
    output wire [4:0]  reg_rd_addr_o,    // 目的寄存器地址
    output wire        reg_rd_wen_o,     // 寄存器写使能
    output wire [31:0] reg_rd_wdata_o,   // 写回数据
    
    output logic       wb_is_nop_o       // WB阶段是否为空操作
);

    // 写回数据多路选择
    reg [31:0] wb_data;
    always_comb begin
        case (wb_ctrl_i.wb_sel)          // 直接从包裹里拆出写回选择信号
            2'b00:   wb_data = wb_alu_result_i;  // R/I/S/U 型：写回 ALU 结果
            2'b01:   wb_data = wb_mem_result_i;  // Load 指令：写回内存数据
            2'b10:   wb_data = wb_pc_plus4_i;    // JAL / JALR：写回 PC+4
            default: wb_data = wb_alu_result_i;
        endcase
    end

    // 直接从结构体提取 rd 和 写使能
    assign reg_rd_addr_o  = wb_ctrl_i.rd;
    assign reg_rd_wen_o   = wb_ctrl_i.rd_valid;
    assign reg_rd_wdata_o = wb_data;
    
    // 【修正Bug】：只有当执行、访存、分支、跳转等动作都不存在时，才是真正的 NOP
    assign wb_is_nop_o = !(wb_ctrl_i.exec  || wb_ctrl_i.load || wb_ctrl_i.store || 
                           wb_ctrl_i.branch|| wb_ctrl_i.jump);

endmodule