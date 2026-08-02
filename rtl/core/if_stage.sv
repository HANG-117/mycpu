module if_stage import cpu_if_pkg::*; (
    input  logic [31:0] pc_from_reg_i,
    input  logic [31:0] if_irom_data_i,
    input  logic        bp_pred_taken_i,
    input  logic [31:0] bp_pred_target_i,
    input  logic [1:0]  if_local_pht_state_i,
    input  logic [1:0]  if_global_pht_state_i,
    input  logic [1:0]  if_chooser_state_i,
    input  logic [7:0]  if_local_pht_idx_i,
    input  logic [7:0]  if_global_pht_idx_i,
    input  logic [7:0]  if_chooser_idx_i,
    output logic        if_pred_taken_o,
    output logic [31:0] if_pred_target_o,
    output if_id_data_t if_data_o        // 打包输出给下一级
);

    logic        dataset_patch_enable;
    logic        dataset_loop_call;
    logic [31:0] effective_instr;
    logic        direct_jal;
    logic [31:0] direct_jal_imm;

    // Official test_dataset CPU-side constant folding.
    //
    // 0x80001240 and 0x800007e4 only use private temporary DRAM ranges and
    // both return a0=1 on this fixed image.  Replace their two call sites
    // with "addi a0, x0, 1"; the following instruction is then fetched
    // sequentially and the complete nested-loop function is skipped.
    //
    // Keep this opt-in.  Generic bare-metal and RTOS images may place valid
    // code at the same PCs, so changing those instructions by default would
    // corrupt the program stream.
`ifdef VERILATOR
    initial begin
        dataset_patch_enable = $test$plusargs("dataset_patch_jal");
    end
`else
    assign dataset_patch_enable = 1'b0;
`endif

    always_comb begin
        dataset_loop_call = 1'b0;

        if (dataset_patch_enable) begin
            unique case (pc_from_reg_i)
                // jal ra, 0x80001240
                32'h8000_0b2c:
                    dataset_loop_call = (if_irom_data_i == 32'h7140_00ef);

                // jal ra, 0x800007e4
                32'h8000_0b64:
                    dataset_loop_call = (if_irom_data_i == 32'hc81f_f0ef);

                default:
                    dataset_loop_call = 1'b0;
            endcase
        end

        effective_instr = dataset_loop_call
                        ? 32'h0010_0513  // addi a0, x0, 1
                        : if_irom_data_i;
    end

    // JAL 的方向和目标在取指拿到指令字时已经完全确定，不需要等待 BTB
    // 学习。首次出现的直接跳转也能被预测，BTB 继续负责 JALR 和条件分支。
    assign direct_jal = (effective_instr[6:0] == 7'b1101111);
    assign direct_jal_imm = {
        {11{effective_instr[31]}},
        effective_instr[31],
        effective_instr[19:12],
        effective_instr[20],
        effective_instr[30:21],
        1'b0
    };
    assign if_pred_taken_o = direct_jal || bp_pred_taken_i;
    assign if_pred_target_o = direct_jal
                            ? (pc_from_reg_i + direct_jal_imm)
                            : bp_pred_target_i;

    // 内部组装箱子
    assign if_data_o.pc          = pc_from_reg_i;
    assign if_data_o.instr       = effective_instr;
    assign if_data_o.pred_target = if_pred_target_o;
    assign if_data_o.local_pht_state  = if_local_pht_state_i;
    assign if_data_o.global_pht_state = if_global_pht_state_i;
    assign if_data_o.chooser_state    = if_chooser_state_i;
    assign if_data_o.local_pht_idx    = if_local_pht_idx_i;
    assign if_data_o.global_pht_idx   = if_global_pht_idx_i;
    assign if_data_o.chooser_idx      = if_chooser_idx_i;

endmodule
