module if_stage import cpu_if_pkg::*; (
    input  logic [31:0] pc_from_reg_i,
    input  logic [31:0] if_irom_data_i,
    input  logic [31:0] if_pred_target_i, // 来自预测器
    input  logic [1:0]  if_local_pht_state_i,
    input  logic [1:0]  if_global_pht_state_i,
    input  logic [1:0]  if_chooser_state_i,
    input  logic [5:0]  if_local_pht_idx_i,
    input  logic [5:0]  if_global_pht_idx_i,
    input  logic [5:0]  if_chooser_idx_i,
    output if_id_data_t if_data_o        // 打包输出给下一级
);

    // 内部组装箱子
    assign if_data_o.pc          = pc_from_reg_i;
    assign if_data_o.instr       = if_irom_data_i;
    assign if_data_o.pred_target = if_pred_target_i;
    assign if_data_o.local_pht_state  = if_local_pht_state_i;
    assign if_data_o.global_pht_state = if_global_pht_state_i;
    assign if_data_o.chooser_state    = if_chooser_state_i;
    assign if_data_o.local_pht_idx    = if_local_pht_idx_i;
    assign if_data_o.global_pht_idx   = if_global_pht_idx_i;
    assign if_data_o.chooser_idx      = if_chooser_idx_i;

endmodule
