module if_id_reg import cpu_if_pkg::*;(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,
    input  logic        consume_i,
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
    input  logic        fetch_valid_i,
    output logic        fetch_ready_o,
    output logic        fetch_request_ready_o,
    output logic        if_id_valid_o,
    output if_id_data_t if_id_data_o,
    output logic        if_pred_taken_o
);

    // Two physical payload slots with logical read/write pointers.  Consuming
    // an entry only moves head_q; it never copies the wide skid payload into a
    // main register bank.  This keeps downstream ready/flush signals away from
    // the payload clock enables.
    if_id_data_t slot0_data_q;
    if_id_data_t slot1_data_q;
    logic        slot0_pred_q;
    logic        slot1_pred_q;
    logic        head_q;
    logic        tail_q;
    logic [1:0]  count_q;
    logic        fetch_accept;
    logic        payload_write;
    logic        push;
    logic        pop;
    logic        head_valid;
    logic [1:0]  count_after_transfer;

    assign head_valid      = (count_q != 2'd0);
    assign fetch_ready_o   = (count_q != 2'd2);
    assign fetch_accept    = fetch_valid_i && !stall_i &&
                             !flush_i && !front_flush_i;
    // A redirect may overwrite an otherwise free physical slot because the
    // queue state is invalidated on the same edge.  Keeping that harmless
    // write enabled prevents late flush/front_flush signals from becoming
    // clock enables on the wide payload banks.
    assign payload_write   = fetch_valid_i && !stall_i && fetch_ready_o;
    assign push            = fetch_accept && fetch_ready_o;
    assign pop             = consume_i && head_valid;

    // Reserve a FIFO slot for the response of a synchronous IROM request.
    // A request issued now returns after the edge, so the post-transfer FIFO
    // occupancy must leave one free entry for that response.
    always_comb begin
        count_after_transfer = count_q;
        unique case ({push, pop})
            2'b10: count_after_transfer = count_q + 2'd1;
            2'b01: count_after_transfer = count_q - 2'd1;
            default: begin
            end
        endcase
    end
    assign fetch_request_ready_o = (count_after_transfer != 2'd2);
    assign if_id_valid_o   = head_valid;
    assign if_id_data_o    = head_q ? slot1_data_q : slot0_data_q;
    assign if_pred_taken_o = head_q ? slot1_pred_q : slot0_pred_q;

    // Payload registers intentionally have no reset.  count_q masks them until
    // a real fetch has filled a slot, reducing reset/control-set pressure.  A
    // late redirect only invalidates the queue state below and therefore does
    // not fan out into every payload register.
    always_ff @(posedge clk) begin
        if (payload_write) begin
            if (tail_q) begin
                slot1_data_q <= if_data_i;
                slot1_pred_q <= if_pred_taken_i;
            end else begin
                slot0_data_q <= if_data_i;
                slot0_pred_q <= if_pred_taken_i;
            end
        end

        // The L1 predictor may correct the resident head while it is stalled.
        // A simultaneous pop makes this write architecturally unnecessary but
        // harmless; with one resident entry tail_q always names the other slot.
        if (pred_override_i && head_valid) begin
            if (head_q) begin
                slot1_data_q.pred_target      <= pred_override_target_i;
                slot1_data_q.local_pht_state  <= pred_override_local_state_i;
                slot1_data_q.global_pht_state <= pred_override_global_state_i;
                slot1_data_q.chooser_state    <= pred_override_chooser_state_i;
                slot1_data_q.local_pht_idx    <= pred_override_local_idx_i;
                slot1_data_q.global_pht_idx   <= pred_override_global_idx_i;
                slot1_data_q.chooser_idx      <= pred_override_chooser_idx_i;
                slot1_pred_q                  <= pred_override_taken_i;
            end else begin
                slot0_data_q.pred_target      <= pred_override_target_i;
                slot0_data_q.local_pht_state  <= pred_override_local_state_i;
                slot0_data_q.global_pht_state <= pred_override_global_state_i;
                slot0_data_q.chooser_state    <= pred_override_chooser_state_i;
                slot0_data_q.local_pht_idx    <= pred_override_local_idx_i;
                slot0_data_q.global_pht_idx   <= pred_override_global_idx_i;
                slot0_data_q.chooser_idx      <= pred_override_chooser_idx_i;
                slot0_pred_q                  <= pred_override_taken_i;
            end
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            head_q  <= 1'b0;
            tail_q  <= 1'b0;
            count_q <= 2'd0;
        end else if (flush_i) begin
            // A resolved branch/trap discards both speculative entries.  The
            // payload itself is don't-care while count_q is zero.
            head_q  <= 1'b0;
            tail_q  <= 1'b0;
            count_q <= 2'd0;
        end else if (front_flush_i) begin
            // L1 correction applies to the current head and discards only
            // younger fetches.  If ID consumes the head in this cycle, the
            // whole queue becomes empty.
            if (pop) begin
                head_q  <= ~head_q;
                tail_q  <= ~head_q;
                count_q <= 2'd0;
            end else if (head_valid) begin
                tail_q  <= ~head_q;
                count_q <= 2'd1;
            end else begin
                tail_q  <= head_q;
                count_q <= 2'd0;
            end
        end else begin
            unique case ({push, pop})
                2'b10: begin
                    tail_q  <= ~tail_q;
                    count_q <= count_q + 2'd1;
                end
                2'b01: begin
                    head_q  <= ~head_q;
                    count_q <= count_q - 2'd1;
                end
                2'b11: begin
                    head_q <= ~head_q;
                    tail_q <= ~tail_q;
                end
                default: begin
                end
            endcase
        end
    end

endmodule
