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

    // Registered L1 prediction for the request currently held in
    // pending_data_q.  Merging it here keeps predictor correction ahead of
    // the IF/ID FIFO and removes the former FIFO-head -> next-fetch feedback.
    input  logic        l1_valid_i,
    input  logic [31:0] l1_pc_i,
    input  logic        l1_pred_taken_i,
    input  logic [31:0] l1_pred_target_i,
    input  logic [1:0]  l1_local_pht_state_i,
    input  logic [1:0]  l1_global_pht_state_i,
    input  logic [1:0]  l1_chooser_state_i,
    input  logic [7:0]  l1_local_pht_idx_i,
    input  logic [7:0]  l1_global_pht_idx_i,
    input  logic [7:0]  l1_chooser_idx_i,

    input  logic [31:0] irom_data_i,
    output logic        rsp_valid_o,
    output logic        rsp_pending_o,
    output logic        rsp_pred_taken_o,
    output if_id_data_t rsp_data_o,

    // L1 can redirect as soon as its registered result matches the pending
    // request.  The pending request itself still advances to rsp_valid_o with
    // corrected metadata; only a younger request issued in this cycle is
    // invalidated.
    output logic        l1_correction_valid_o,
    output logic [31:0] l1_correction_target_o
);

    // Metadata advances in lockstep with the fixed output-register latency
    // of the IROM IP.  Keeping it here makes IF a self-contained request /
    // response stage rather than spreading fetch state across the top level.
    if_id_data_t pending_data_q;
    if_id_data_t rsp_meta_q;
    logic        pending_pred_taken_q;
    logic [31:0] pending_fallthrough_q;
    logic        l1_pending_match;

    // Request and L1 valid tokens are advanced and killed together, so no
    // 32-bit PC equality comparator is needed in the functional timing cone.
    // L0 and L1 also share the same BTB target; only their direction predictors
    // differ.  These two invariants reduce correction detection to one XOR.
    assign l1_pending_match = l1_valid_i && rsp_pending_o;
    assign l1_correction_valid_o = l1_pending_match &&
                                   (l1_pred_taken_i != pending_pred_taken_q);
    assign l1_correction_target_o = l1_pred_taken_i
                                  ? l1_pred_target_i
                                  : pending_fallthrough_q;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            rsp_pending_o <= 1'b0;
            rsp_valid_o   <= 1'b0;
        end else if (flush_i) begin
            rsp_pending_o <= 1'b0;
            rsp_valid_o   <= 1'b0;
        end else begin
            rsp_valid_o   <= rsp_pending_o;
            // A correction belongs to the current pending request.  Preserve
            // that response, but discard the younger request sampled on the
            // old sequential/predicted PC in this same cycle.
            rsp_pending_o <= req_fire_i && !l1_correction_valid_o;
        end
    end

    // Metadata is meaningful only when its valid token advances.  Keeping it
    // in a reset-free bank prevents redirect/reset logic from becoming the
    // asynchronous control input of every prediction bit.
    always_ff @(posedge clk) begin
        if (rsp_pending_o) begin
            // The instruction arrives directly from the registered IROM and
            // is overlaid in rsp_data_o below; do not create an unused pending
            // instruction bank merely to copy the rest of this packet.
            rsp_meta_q.pc               <= pending_data_q.pc;
            rsp_meta_q.pred_target      <= pending_data_q.pred_target;
            rsp_meta_q.local_pht_state  <= pending_data_q.local_pht_state;
            rsp_meta_q.global_pht_state <= pending_data_q.global_pht_state;
            rsp_meta_q.chooser_state    <= pending_data_q.chooser_state;
            rsp_meta_q.local_pht_idx    <= pending_data_q.local_pht_idx;
            rsp_meta_q.global_pht_idx   <= pending_data_q.global_pht_idx;
            rsp_meta_q.chooser_idx      <= pending_data_q.chooser_idx;
            rsp_pred_taken_o <= pending_pred_taken_q;

            if (l1_pending_match) begin
                rsp_meta_q.pred_target      <= l1_pred_target_i;
                rsp_meta_q.local_pht_state  <= l1_local_pht_state_i;
                rsp_meta_q.global_pht_state <= l1_global_pht_state_i;
                rsp_meta_q.chooser_state    <= l1_chooser_state_i;
                rsp_meta_q.local_pht_idx    <= l1_local_pht_idx_i;
                rsp_meta_q.global_pht_idx   <= l1_global_pht_idx_i;
                rsp_meta_q.chooser_idx      <= l1_chooser_idx_i;
                rsp_pred_taken_o            <= l1_pred_taken_i;
            end
        end
        if (req_fire_i) begin
            pending_data_q.pc               <= req_pc_i;
            pending_fallthrough_q            <= req_pc_i + 32'd4;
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

    `ifdef VERILATOR
    always_ff @(posedge clk) begin
        if (!rst && !flush_i && l1_pending_match) begin
            assert (l1_pc_i == pending_data_q.pc)
                else $fatal(1,
                    "IF/L1 token misalignment: pending_pc=%08h l1_pc=%08h",
                    pending_data_q.pc, l1_pc_i);
            if (l1_pred_taken_i && pending_pred_taken_q)
                assert (l1_pred_target_i == pending_data_q.pred_target)
                    else $fatal(1,
                        "IF/L1 BTB target mismatch: l0=%08h l1=%08h",
                        pending_data_q.pred_target, l1_pred_target_i);
        end
    end
    `endif

endmodule
