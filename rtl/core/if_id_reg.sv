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
    output logic        fetch_ready_o,
    output logic        if_id_valid_o,
    output if_id_data_t if_id_data_o,
    output logic        if_pred_taken_o
);

    if_id_data_t main_data_q;
    if_id_data_t main_data_d;
    if_id_data_t skid_data_q;
    if_id_data_t skid_data_d;
    logic        main_pred_q;
    logic        main_pred_d;
    logic        skid_pred_q;
    logic        skid_pred_d;
    logic        main_valid_q;
    logic        main_valid_d;
    logic        skid_valid_q;
    logic        skid_valid_d;
    logic        fetch_accept;

    assign fetch_ready_o   = !skid_valid_q;
    assign fetch_accept    = !stall_i && !flush_i && !front_flush_i;
    assign if_id_valid_o   = main_valid_q;
    assign if_id_data_o    = main_data_q;
    assign if_pred_taken_o = main_pred_q;

    always_comb begin
        main_data_d  = main_data_q;
        skid_data_d  = skid_data_q;
        main_pred_d  = main_pred_q;
        skid_pred_d  = skid_pred_q;
        main_valid_d = main_valid_q;
        skid_valid_d = skid_valid_q;

        if (pred_override_i && main_valid_q) begin
            main_data_d.pred_target      = pred_override_target_i;
            main_data_d.local_pht_state  = pred_override_local_state_i;
            main_data_d.global_pht_state = pred_override_global_state_i;
            main_data_d.chooser_state    = pred_override_chooser_state_i;
            main_data_d.local_pht_idx    = pred_override_local_idx_i;
            main_data_d.global_pht_idx   = pred_override_global_idx_i;
            main_data_d.chooser_idx      = pred_override_chooser_idx_i;
            main_pred_d                  = pred_override_taken_i;
        end

        if (flush_i) begin
            main_valid_d = 1'b0;
            skid_valid_d = 1'b0;
        end else if (front_flush_i) begin
            skid_valid_d = 1'b0;
            if (consume_i) begin
                main_valid_d = 1'b0;
            end
        end else begin
            if (consume_i && main_valid_q) begin
                if (skid_valid_q) begin
                    main_data_d  = skid_data_q;
                    main_pred_d  = skid_pred_q;
                    main_valid_d = 1'b1;
                    skid_valid_d = 1'b0;
                end else begin
                    main_valid_d = 1'b0;
                end
            end

            if (fetch_accept) begin
                if (consume_i && main_valid_q) begin
                    if (skid_valid_q) begin
                        skid_data_d  = if_data_i;
                        skid_pred_d  = if_pred_taken_i;
                        skid_valid_d = 1'b1;
                    end else begin
                        main_data_d  = if_data_i;
                        main_pred_d  = if_pred_taken_i;
                        main_valid_d = 1'b1;
                    end
                end else if (!main_valid_q) begin
                    main_data_d  = if_data_i;
                    main_pred_d  = if_pred_taken_i;
                    main_valid_d = 1'b1;
                end else if (!skid_valid_q) begin
                    skid_data_d  = if_data_i;
                    skid_pred_d  = if_pred_taken_i;
                    skid_valid_d = 1'b1;
                end
            end
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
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
            main_pred_q  <= 1'b0;
            skid_pred_q  <= 1'b0;
            main_valid_q <= 1'b0;
            skid_valid_q <= 1'b0;
        end else begin
            main_data_q  <= main_data_d;
            skid_data_q  <= skid_data_d;
            main_pred_q  <= main_pred_d;
            skid_pred_q  <= skid_pred_d;
            main_valid_q <= main_valid_d;
            skid_valid_q <= skid_valid_d;
        end
    end

endmodule
