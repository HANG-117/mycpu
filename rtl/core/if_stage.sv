module if_stage import cpu_if_pkg::*; (
    input  logic [31:0] pc_from_reg_i,
    input  logic [31:0] if_irom_data_i,
    input  logic [31:0] if_pred_target_i, // 来自预测器

    output logic [31:0] if_irom_addr_o,  // 给 IROM 的地址
    output if_id_data_t if_data_o        // 打包输出给下一级
);
    // 给 IROM 的地址依然保持独立，方便直接接 IP 核
    assign if_irom_addr_o = pc_from_reg_i;

    // 内部组装箱子
    assign if_data_o.pc          = pc_from_reg_i;
    assign if_data_o.instr       = if_irom_data_i;
    assign if_data_o.pred_target = if_pred_target_i;

endmodule