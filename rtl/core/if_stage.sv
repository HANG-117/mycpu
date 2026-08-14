module if_stage import cpu_if_pkg::*; (
    input  logic        clk,
    input  logic        rst,
    input  logic        flush_i,
    input  logic        req_fire_i,
    input  logic [31:0] req_pc_i,
    input  logic        req_pred_taken_i,
    input  logic [31:0] req_pred_target_i,
    input  logic [1:0]  req_local_pht_state_i,
    input  logic [1:0]  req_global_pht_state_i,
    input  logic [1:0]  req_chooser_state_i,
    input  logic [7:0]  req_local_pht_idx_i,
    input  logic [7:0]  req_global_pht_idx_i,
    input  logic [7:0]  req_chooser_idx_i,
    input  logic [31:0] irom_data_i,
    output logic        rsp_valid_o,
    output logic        rsp_pending_o,
    output logic        rsp_pred_taken_o,
    output if_id_data_t rsp_data_o
);

    // Metadata advances in lockstep with the fixed output-register latency
    // of the IROM IP.  Keeping it here makes IF a self-contained request /
    // response stage rather than spreading fetch state across the top level.
    if_id_data_t pending_data_q;
    if_id_data_t rsp_meta_q;
    logic        pending_pred_taken_q;

    always_ff @(posedge clk or posedge rst) begin
        if (rst || flush_i) begin
            rsp_pending_o <= 1'b0;
            rsp_valid_o   <= 1'b0;
        end else begin
            rsp_valid_o   <= rsp_pending_o;
            rsp_pending_o <= req_fire_i;
        end
    end

    // Metadata is meaningful only when its valid token advances.  Keeping it
    // in a reset-free bank prevents redirect/reset logic from becoming the
    // asynchronous control input of every prediction bit.
    always_ff @(posedge clk) begin
        if (rsp_pending_o) begin
            rsp_meta_q       <= pending_data_q;
            rsp_pred_taken_o <= pending_pred_taken_q;
        end
        if (req_fire_i) begin
            pending_data_q.pc               <= req_pc_i;
            pending_data_q.pred_target      <= req_pred_target_i;
            pending_data_q.local_pht_state  <= req_local_pht_state_i;
            pending_data_q.global_pht_state <= req_global_pht_state_i;
            pending_data_q.chooser_state    <= req_chooser_state_i;
            pending_data_q.local_pht_idx    <= req_local_pht_idx_i;
            pending_data_q.global_pht_idx   <= req_global_pht_idx_i;
            pending_data_q.chooser_idx      <= req_chooser_idx_i;
            pending_pred_taken_q            <= req_pred_taken_i;
        end
    end

    always_comb begin
        rsp_data_o = rsp_meta_q;
        rsp_data_o.instr = irom_data_i;
    end

endmodule
