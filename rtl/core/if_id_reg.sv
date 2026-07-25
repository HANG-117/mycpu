module if_id_reg import cpu_if_pkg::*;(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,
    input  logic        flush_i,
    input  logic        front_flush_i,

    input  logic        pred_override_i,
    input  logic        pred_override_taken_i,
    input  logic [31:0] pred_override_target_i,
    input  logic [1:0]  pred_override_local_state_i,
    input  logic [1:0]  pred_override_global_state_i,
    input  logic [1:0]  pred_override_chooser_state_i,
    input  logic [7:0]  pred_override_local_idx_i,
    input  logic [7:0]  pred_override_global_idx_i,
    input  logic [7:0]  pred_override_chooser_idx_i,

    input  if_id_data_t if_data_i,
    input  logic        if_pred_taken_i,
    output logic        if_id_valid_o,
    output if_id_data_t if_id_data_o,
    output logic        if_pred_taken_o
);

    (* keep = "true", max_fanout = "32" *) logic fetch_payload_update_en;
    (* keep = "true", max_fanout = "32" *) logic predictor_update_en;
    (* keep = "true", max_fanout = "16" *) logic prediction_update_en;

    assign fetch_payload_update_en = !stall_i;
    assign predictor_update_en     = !stall_i;
    assign prediction_update_en    = !stall_i;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            if_id_data_o <= '{pc: 32'h0000_0000,
                              instr: 32'h0000_0013,
                              pred_target: 32'b0,
                              local_pht_state: 2'b0,
                              global_pht_state: 2'b0,
                              chooser_state: 2'b0,
                              local_pht_idx: 8'b0,
                              global_pht_idx: 8'b0,
                              chooser_idx: 8'b0};
            if_pred_taken_o <= 1'b0;
            if_id_valid_o   <= 1'b0;
        end else begin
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

            if (stall_i && pred_override_i) begin
                if_id_data_o.pred_target      <= pred_override_target_i;
                if_id_data_o.local_pht_state  <= pred_override_local_state_i;
                if_id_data_o.global_pht_state <= pred_override_global_state_i;
                if_id_data_o.chooser_state    <= pred_override_chooser_state_i;
                if_id_data_o.local_pht_idx    <= pred_override_local_idx_i;
                if_id_data_o.global_pht_idx   <= pred_override_global_idx_i;
                if_id_data_o.chooser_idx      <= pred_override_chooser_idx_i;
                if_pred_taken_o               <= pred_override_taken_i;
            end

            if (flush_i) begin
                if_id_valid_o <= 1'b0;
            end else if (front_flush_i && !stall_i) begin
                if_id_valid_o <= 1'b0;
            end else if (!stall_i) begin
                if_id_valid_o <= 1'b1;
            end
        end
    end

endmodule
