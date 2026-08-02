module if_id_reg import cpu_if_pkg::*; (
    input  logic        clk,
    input  logic        rst,
    input  logic        consume_i,
    input  logic        flush_i,

    input  if_id_data_t if_data_i,
    input  logic        if_pred_taken_i,
    input  logic        if_lane1_valid_i,
    input  if_id_data_t if_data_lane1_i,
    input  logic        if_lane1_pred_taken_i,

    input  logic        l1_lane0_valid_i,
    input  logic [31:0] l1_lane0_pc_i,
    input  logic        l1_lane0_pred_taken_i,
    input  logic [31:0] l1_lane0_pred_target_i,
    input  logic [1:0]  l1_lane0_local_state_i,
    input  logic [1:0]  l1_lane0_global_state_i,
    input  logic [1:0]  l1_lane0_chooser_state_i,
    input  logic [7:0]  l1_lane0_local_idx_i,
    input  logic [7:0]  l1_lane0_global_idx_i,
    input  logic [7:0]  l1_lane0_chooser_idx_i,

    input  logic        l1_lane1_valid_i,
    input  logic [31:0] l1_lane1_pc_i,
    input  logic        l1_lane1_pred_taken_i,
    input  logic [31:0] l1_lane1_pred_target_i,
    input  logic [1:0]  l1_lane1_local_state_i,
    input  logic [1:0]  l1_lane1_global_state_i,
    input  logic [1:0]  l1_lane1_chooser_state_i,
    input  logic [7:0]  l1_lane1_local_idx_i,
    input  logic [7:0]  l1_lane1_global_idx_i,
    input  logic [7:0]  l1_lane1_chooser_idx_i,

    output logic        fetch_ready_o,
    output logic        if_id_valid_o,
    output if_id_data_t if_id_data_o,
    output logic        if_pred_taken_o,
    output logic        if_id_lane1_valid_o,
    output if_id_data_t if_id_lane1_data_o,
    output logic        if_id_lane1_pred_taken_o,
    output logic        front_redirect_valid_o,
    output logic [31:0] front_redirect_target_o,
    output logic        fetch_group_accept_o,
    output logic        fetch_lane1_accept_o,
    output logic        fetch_backpressure_o
);

    if_id_data_t main_data_q;
    if_id_data_t main_data_d;
    if_id_data_t skid_data_q;
    if_id_data_t skid_data_d;
    if_id_data_t main_corrected;
    if_id_data_t skid_corrected;
    logic main_pred_q;
    logic main_pred_d;
    logic skid_pred_q;
    logic skid_pred_d;
    logic main_pred_corrected;
    logic skid_pred_corrected;
    logic [1:0] count_q;
    logic [1:0] count_d;
    logic [1:0] count_after_consume;
    logic [1:0] offer_count;
    logic [2:0] count_with_offer;

    logic main_l1_lane0_match;
    logic main_l1_lane1_match;
    logic skid_l1_lane0_match;
    logic skid_l1_lane1_match;
    logic main_prediction_changed;
    logic skid_prediction_changed;
    logic correction_found;
    logic correction_on_main;

    // L1 can return for either member of the fetch group while that member is
    // main or skid.  Correct both entries in place, and use the oldest changed
    // prediction as the sole redirect source for this cycle.
    always_comb begin
        main_data_d = main_data_q;
        skid_data_d = skid_data_q;
        main_pred_d = main_pred_q;
        skid_pred_d = skid_pred_q;

        main_corrected = main_data_q;
        skid_corrected = skid_data_q;
        main_pred_corrected = main_pred_q;
        skid_pred_corrected = skid_pred_q;

        main_l1_lane0_match = (count_q != 0) && l1_lane0_valid_i &&
                              (main_data_q.pc == l1_lane0_pc_i);
        main_l1_lane1_match = (count_q != 0) && l1_lane1_valid_i &&
                              (main_data_q.pc == l1_lane1_pc_i);
        skid_l1_lane0_match = (count_q == 2) && l1_lane0_valid_i &&
                              (skid_data_q.pc == l1_lane0_pc_i);
        skid_l1_lane1_match = (count_q == 2) && l1_lane1_valid_i &&
                              (skid_data_q.pc == l1_lane1_pc_i);

        if (main_l1_lane0_match) begin
            main_corrected.pred_target      = l1_lane0_pred_target_i;
            main_corrected.local_pht_state  = l1_lane0_local_state_i;
            main_corrected.global_pht_state = l1_lane0_global_state_i;
            main_corrected.chooser_state    = l1_lane0_chooser_state_i;
            main_corrected.local_pht_idx    = l1_lane0_local_idx_i;
            main_corrected.global_pht_idx   = l1_lane0_global_idx_i;
            main_corrected.chooser_idx      = l1_lane0_chooser_idx_i;
            main_pred_corrected = l1_lane0_pred_taken_i;
        end else if (main_l1_lane1_match) begin
            main_corrected.pred_target      = l1_lane1_pred_target_i;
            main_corrected.local_pht_state  = l1_lane1_local_state_i;
            main_corrected.global_pht_state = l1_lane1_global_state_i;
            main_corrected.chooser_state    = l1_lane1_chooser_state_i;
            main_corrected.local_pht_idx    = l1_lane1_local_idx_i;
            main_corrected.global_pht_idx   = l1_lane1_global_idx_i;
            main_corrected.chooser_idx      = l1_lane1_chooser_idx_i;
            main_pred_corrected = l1_lane1_pred_taken_i;
        end

        if (skid_l1_lane0_match) begin
            skid_corrected.pred_target      = l1_lane0_pred_target_i;
            skid_corrected.local_pht_state  = l1_lane0_local_state_i;
            skid_corrected.global_pht_state = l1_lane0_global_state_i;
            skid_corrected.chooser_state    = l1_lane0_chooser_state_i;
            skid_corrected.local_pht_idx    = l1_lane0_local_idx_i;
            skid_corrected.global_pht_idx   = l1_lane0_global_idx_i;
            skid_corrected.chooser_idx      = l1_lane0_chooser_idx_i;
            skid_pred_corrected = l1_lane0_pred_taken_i;
        end else if (skid_l1_lane1_match) begin
            skid_corrected.pred_target      = l1_lane1_pred_target_i;
            skid_corrected.local_pht_state  = l1_lane1_local_state_i;
            skid_corrected.global_pht_state = l1_lane1_global_state_i;
            skid_corrected.chooser_state    = l1_lane1_chooser_state_i;
            skid_corrected.local_pht_idx    = l1_lane1_local_idx_i;
            skid_corrected.global_pht_idx   = l1_lane1_global_idx_i;
            skid_corrected.chooser_idx      = l1_lane1_chooser_idx_i;
            skid_pred_corrected = l1_lane1_pred_taken_i;
        end

        main_prediction_changed =
            (main_l1_lane0_match || main_l1_lane1_match) &&
            ((main_pred_corrected != main_pred_q) ||
             (main_pred_corrected &&
              (main_corrected.pred_target != main_data_q.pred_target)));
        skid_prediction_changed =
            (skid_l1_lane0_match || skid_l1_lane1_match) &&
            ((skid_pred_corrected != skid_pred_q) ||
             (skid_pred_corrected &&
              (skid_corrected.pred_target != skid_data_q.pred_target)));

        correction_found = main_prediction_changed || skid_prediction_changed;
        correction_on_main = main_prediction_changed;
        front_redirect_valid_o = correction_found && !flush_i;
        if (correction_on_main) begin
            front_redirect_target_o = main_pred_corrected
                                    ? main_corrected.pred_target
                                    : (main_data_q.pc + 32'd4);
        end else begin
            front_redirect_target_o = skid_pred_corrected
                                    ? skid_corrected.pred_target
                                    : (skid_data_q.pc + 32'd4);
        end

        count_after_consume = count_q -
                              ((consume_i && (count_q != 0)) ? 2'd1 : 2'd0);
        offer_count = if_lane1_valid_i ? 2'd2 : 2'd1;
        count_with_offer = {1'b0, count_after_consume} +
                           {1'b0, offer_count};
        fetch_ready_o = !flush_i && !correction_found &&
                        (count_with_offer <= 3'd2);
        fetch_group_accept_o = fetch_ready_o;
        fetch_lane1_accept_o = fetch_ready_o && if_lane1_valid_i;
        fetch_backpressure_o = !flush_i && !correction_found &&
                               !fetch_ready_o;

        if_id_valid_o   = (count_q != 0);
        if_id_data_o    = main_corrected;
        if_pred_taken_o = main_pred_corrected;
        if_id_lane1_valid_o = (count_q == 2);
        if_id_lane1_data_o = skid_corrected;
        if_id_lane1_pred_taken_o = skid_pred_corrected;

        main_data_d = main_corrected;
        skid_data_d = skid_corrected;
        main_pred_d = main_pred_corrected;
        skid_pred_d = skid_pred_corrected;
        count_d = correction_found ? (correction_on_main ? 2'd1 : 2'd2)
                                   : count_q;

        if (flush_i) begin
            count_d = 2'd0;
        end else begin
            if (consume_i && (count_d != 0)) begin
                if (count_d == 2) begin
                    main_data_d = skid_data_d;
                    main_pred_d = skid_pred_d;
                end
                count_d = count_d - 2'd1;
            end

            // Never accept the old-path group in the same cycle as an L1
            // correction.  Otherwise append lane0 and optional lane1 in age
            // order after the possible dequeue above.
            if (fetch_ready_o) begin
                if (count_d == 0) begin
                    main_data_d = if_data_i;
                    main_pred_d = if_pred_taken_i;
                end else begin
                    skid_data_d = if_data_i;
                    skid_pred_d = if_pred_taken_i;
                end
                count_d = count_d + 2'd1;

                if (if_lane1_valid_i) begin
                    skid_data_d = if_data_lane1_i;
                    skid_pred_d = if_lane1_pred_taken_i;
                    count_d = count_d + 2'd1;
                end
            end
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            count_q <= 2'd0;
            main_data_q <= '{pc: 32'h0000_0000,
                             instr: 32'h0000_0013,
                             pred_target: 32'b0,
                             local_pht_state: 2'b0,
                             global_pht_state: 2'b0,
                             chooser_state: 2'b0,
                             local_pht_idx: 8'b0,
                             global_pht_idx: 8'b0,
                             chooser_idx: 8'b0};
            skid_data_q <= '{pc: 32'h0000_0000,
                             instr: 32'h0000_0013,
                             pred_target: 32'b0,
                             local_pht_state: 2'b0,
                             global_pht_state: 2'b0,
                             chooser_state: 2'b0,
                             local_pht_idx: 8'b0,
                             global_pht_idx: 8'b0,
                             chooser_idx: 8'b0};
            main_pred_q <= 1'b0;
            skid_pred_q <= 1'b0;
        end else begin
            count_q <= count_d;
            main_data_q <= main_data_d;
            skid_data_q <= skid_data_d;
            main_pred_q <= main_pred_d;
            skid_pred_q <= skid_pred_d;
        end
    end

`ifdef ENABLE_DIFFTEST
    always_ff @(posedge clk) begin
        if (!rst) begin
            assert (count_q <= 2)
                else $fatal(1, "IF queue count exceeded depth");
            assert (!(front_redirect_valid_o && fetch_ready_o))
                else $fatal(1, "IF queue accepted stale fetch during correction");
        end
    end
`endif

endmodule
