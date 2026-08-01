module cpu_redirect_ctrl (
    input  logic                      trap_redirect_valid_i,
    input  logic [31:0]               trap_redirect_pc_i,
    input  logic                      trap_flush_i,
    input  logic                      mem_mispredict_i,
    input  logic [31:0]               mem_recovery_pc_i,

    input  logic                      bp_l1_valid_i,
    input  logic [31:0]               bp_l1_pc_i,
    input  logic                      bp_l1_pred_taken_i,
    input  logic [31:0]               bp_l1_pred_target_i,
    input  logic [1:0]                bp_l1_local_pht_state_i,
    input  logic [1:0]                bp_l1_global_pht_state_i,
    input  logic [1:0]                bp_l1_chooser_state_i,
    input  logic [7:0]                bp_l1_local_pht_idx_i,
    input  logic [7:0]                bp_l1_global_pht_idx_i,
    input  logic [7:0]                bp_l1_chooser_idx_i,

    input  logic                      if_id_valid_i,
    input  cpu_if_pkg::if_id_data_t   if_id_data_i,
    input  logic                      if_id_pred_taken_i,

    output logic                      redirect_valid_o,
    output logic [31:0]               redirect_target_o,
    output logic                      pc_redirect_valid_o,
    output logic [31:0]               pc_redirect_target_o,
    output logic                      bp_l1_if_id_match_o,
    output logic                      bp_l1_redirect_valid_o,
    output cpu_if_pkg::if_id_data_t   if_id_data_o,
    output logic                      if_id_pred_taken_o
);

    logic bp_l1_if_id_match;
    logic bp_l1_redirect_valid;
    logic [31:0] bp_l1_redirect_target;

    // Architectural redirects are ordered by severity/age: trap or MRET,
    // then a resolved backend branch.  The L1 predictor correction is only a
    // frontend repair and therefore has the lowest priority.
    always_comb begin
        redirect_valid_o  = 1'b0;
        redirect_target_o = 32'b0;
        if (trap_redirect_valid_i) begin
            redirect_valid_o  = 1'b1;
            redirect_target_o = trap_redirect_pc_i;
        end else if (mem_mispredict_i) begin
            redirect_valid_o  = 1'b1;
            redirect_target_o = mem_recovery_pc_i;
        end
    end

    assign bp_l1_if_id_match =
        bp_l1_valid_i && if_id_valid_i && (if_id_data_i.pc == bp_l1_pc_i);
    assign bp_l1_if_id_match_o = bp_l1_if_id_match;
    assign bp_l1_redirect_valid =
        bp_l1_if_id_match &&
        ((bp_l1_pred_taken_i != if_id_pred_taken_i) ||
         (bp_l1_pred_taken_i &&
          (bp_l1_pred_target_i != if_id_data_i.pred_target)));
    assign bp_l1_redirect_valid_o = bp_l1_redirect_valid;
    assign bp_l1_redirect_target =
        bp_l1_pred_taken_i ? bp_l1_pred_target_i : (bp_l1_pc_i + 32'd4);

    assign pc_redirect_valid_o =
        redirect_valid_o ||
        (!trap_flush_i && !mem_mispredict_i && bp_l1_redirect_valid);
    assign pc_redirect_target_o =
        redirect_valid_o ? redirect_target_o : bp_l1_redirect_target;

    always_comb begin
        if_id_data_o       = if_id_data_i;
        if_id_pred_taken_o = if_id_pred_taken_i;

        if (bp_l1_if_id_match) begin
            if_id_data_o.pred_target      = bp_l1_pred_target_i;
            if_id_data_o.local_pht_state  = bp_l1_local_pht_state_i;
            if_id_data_o.global_pht_state = bp_l1_global_pht_state_i;
            if_id_data_o.chooser_state    = bp_l1_chooser_state_i;
            if_id_data_o.local_pht_idx    = bp_l1_local_pht_idx_i;
            if_id_data_o.global_pht_idx   = bp_l1_global_pht_idx_i;
            if_id_data_o.chooser_idx      = bp_l1_chooser_idx_i;
            if_id_pred_taken_o            = bp_l1_pred_taken_i;
        end
    end

endmodule
