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
    // A registered-output IROM has one response in flight.  Reserve a FIFO
    // slot for it before issuing another fetch request.
    input  logic        fetch_pending_i,
    output logic        fetch_ready_o,
    output logic        fetch_request_ready_o,
    output logic        if_id_valid_o,
    output if_id_data_t if_id_data_o,
    output logic        if_pred_taken_o
);

    // A registered-output IROM needs room for a resident instruction, a
    // response arriving this cycle, and one request still in flight.  The
    // fourth slot is deliberate: it removes the former same-cycle
    // consume_i -> fetch-request-ready feedback.  That feedback dragged the
    // selected FIFO head through ID hazard decode and back into PC/IROM
    // enables.  The extra credit retains continuous fetch throughput without
    // making the next fetch depend combinationally on the current decode.
    if_id_data_t slot_data_q [0:3];
    logic        slot_pred_q [0:3];
    logic [1:0]  head_q;
    logic [1:0]  tail_q;
    logic [2:0]  count_q;
    logic        fetch_accept;
    logic        payload_write;
    logic        push;
    logic        pop;
    logic        head_valid;
    logic [2:0]  count_after_enqueue;

    function automatic logic [1:0] next_slot(input logic [1:0] slot);
        next_slot = slot + 2'd1;
    endfunction

    assign head_valid      = (count_q != 3'd0);
    assign fetch_ready_o   = (count_q != 3'd4);
    assign fetch_accept    = fetch_valid_i && !stall_i &&
                             !flush_i && !front_flush_i;
    // A redirect may overwrite an otherwise free physical slot because the
    // queue state is invalidated on the same edge.  Keeping that harmless
    // write enabled prevents late flush/front_flush signals from becoming
    // clock enables on the wide payload banks.
    assign payload_write   = fetch_valid_i && !stall_i && fetch_ready_o;
    assign push            = fetch_accept && fetch_ready_o;
    assign pop             = consume_i && head_valid;

    // Account for a response that can be accepted this cycle, but do not use
    // the current same-cycle dequeue as fetch credit.  This is the timing
    // boundary between the resident instruction's ID/hazard cone and the next
    // IROM request.  Slot 4 supplies the credit that the old bypass borrowed
    // from consume_i.
    always_comb begin
        count_after_enqueue = count_q;
        if (push)
            count_after_enqueue = count_q + 3'd1;
    end
    assign fetch_request_ready_o = ({1'b0, count_after_enqueue} +
                                    {3'b000, fetch_pending_i} < 4'd4);
    assign if_id_valid_o   = head_valid;
    assign if_id_data_o    = slot_data_q[head_q];
    assign if_pred_taken_o = slot_pred_q[head_q];

    // Payload registers intentionally have no reset.  count_q masks them until
    // a real fetch has filled a slot, reducing reset/control-set pressure.  A
    // late redirect only invalidates the queue state below and therefore does
    // not fan out into every payload register.
    always_ff @(posedge clk) begin
        if (payload_write) begin
            slot_data_q[tail_q] <= if_data_i;
            slot_pred_q[tail_q] <= if_pred_taken_i;
        end

        // The L1 predictor may correct the resident head while it is stalled.
        // A simultaneous pop makes this write architecturally unnecessary but
        // harmless; with one resident entry tail_q always names the other slot.
        if (pred_override_i && head_valid) begin
            slot_data_q[head_q].pred_target      <= pred_override_target_i;
            slot_data_q[head_q].local_pht_state  <= pred_override_local_state_i;
            slot_data_q[head_q].global_pht_state <= pred_override_global_state_i;
            slot_data_q[head_q].chooser_state    <= pred_override_chooser_state_i;
            slot_data_q[head_q].local_pht_idx    <= pred_override_local_idx_i;
            slot_data_q[head_q].global_pht_idx   <= pred_override_global_idx_i;
            slot_data_q[head_q].chooser_idx      <= pred_override_chooser_idx_i;
            slot_pred_q[head_q]                  <= pred_override_taken_i;
        end

    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            head_q  <= 2'd0;
            tail_q  <= 2'd0;
            count_q <= 3'd0;
        end else if (flush_i) begin
            // A resolved branch/trap discards both speculative entries.  The
            // payload itself is don't-care while count_q is zero.
            head_q  <= 2'd0;
            tail_q  <= 2'd0;
            count_q <= 3'd0;
        end else if (front_flush_i) begin
            // L1 correction applies to the current head and discards only
            // younger fetches.  If ID consumes the head in this cycle, the
            // whole queue becomes empty.
            if (pop) begin
                head_q  <= next_slot(head_q);
                tail_q  <= next_slot(head_q);
                count_q <= 3'd0;
            end else if (head_valid) begin
                tail_q  <= next_slot(head_q);
                count_q <= 3'd1;
            end else begin
                tail_q  <= head_q;
                count_q <= 3'd0;
            end
        end else begin
            unique case ({push, pop})
                2'b10: begin
                    tail_q  <= next_slot(tail_q);
                    count_q <= count_q + 3'd1;
                end
                2'b01: begin
                    head_q  <= next_slot(head_q);
                    count_q <= count_q - 3'd1;
                end
                2'b11: begin
                    head_q <= next_slot(head_q);
                    tail_q <= next_slot(tail_q);
                end
                default: begin
                end
            endcase
        end
    end

endmodule
