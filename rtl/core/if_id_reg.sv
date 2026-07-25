// ============================================================
// 模块名称：if_id_reg
// 编码格式：UTF-8 (无乱码净化版)
// 功能描述：IF 阶段到 ID 阶段的流水线寄存器
// ============================================================

module if_id_reg import cpu_if_pkg::*;(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,            // 停顿信号：1 = 保持当前值
    input  logic        flush_i,            // 冲刷信号：1 = 清空为 NOP
    input  if_id_data_t if_data_i,
    input  logic        if_pred_taken_i,
    output logic        if_id_valid_o,      // 传给 ID 阶段的有效位
    output if_id_data_t if_id_data_o,
    output logic        if_pred_taken_o
);

    // These aliases intentionally remain separate.  The fetch bank is wider
    // than a single convenient CE region on FPGA; local copies let placement
    // keep the PC/instruction and predictor metadata near their consumers.
    (* keep = "true", max_fanout = "32" *) logic fetch_payload_update_en;
    (* keep = "true", max_fanout = "32" *) logic predictor_update_en;
    (* keep = "true", max_fanout = "16" *) logic prediction_update_en;

    assign fetch_payload_update_en = !stall_i;
    assign predictor_update_en     = !stall_i;
    assign prediction_update_en    = !stall_i;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 物理复位，全部初始化
            if_id_data_o <= '{pc: 32'h0000_0000, instr: 32'h0000_0013, pred_target: 32'b0,
                              local_pht_state: 2'b0, global_pht_state: 2'b0, chooser_state: 2'b0,
                              local_pht_idx: 8'b0, global_pht_idx: 8'b0, chooser_idx: 8'b0};
            if_pred_taken_o <= 1'b0;
            if_id_valid_o <= 1'b0;
        end else begin
            // ------------------------------------------------
            // 路径 A：数据流，仅受 stall 门控，彻底摆脱 flush
            // ------------------------------------------------
            if (fetch_payload_update_en) begin
                if_id_data_o.pc          <= if_data_i.pc;
                if_id_data_o.instr       <= if_data_i.instr;
                if_id_data_o.pred_target <= if_data_i.pred_target;
            end

            if (predictor_update_en) begin
                if_id_data_o.local_pht_state  <= if_data_i.local_pht_state;
                if_id_data_o.global_pht_state <= if_data_i.global_pht_state;
                if_id_data_o.chooser_state    <= if_data_i.chooser_state;
                if_id_data_o.local_pht_idx    <= if_data_i.local_pht_idx;
                if_id_data_o.global_pht_idx   <= if_data_i.global_pht_idx;
                if_id_data_o.chooser_idx      <= if_data_i.chooser_idx;
            end

            if (prediction_update_en) begin
                if_pred_taken_o <= if_pred_taken_i;
            end

            // ------------------------------------------------
            // 路径 B：控制流，flush 拥有一票否决权
            // ------------------------------------------------
            if (flush_i) begin
                if_id_valid_o <= 1'b0; // 最高优先级：发现冲刷，立刻变废气泡
            end else if (!stall_i) begin
                if_id_valid_o <= 1'b1; // 正常流通
            end
        end
    end

endmodule
