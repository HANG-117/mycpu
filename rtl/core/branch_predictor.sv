module branch_predictor #(
    parameter BTB_AW = 6
)(
    input  logic        clk,
    input  logic        rst,

    // ================= IF stage prediction path =================
    input  logic [31:0] if_pc_i,
    output logic        pred_taken_o,
    output logic [31:0] pred_target_o,

    // Keep the old-state payload interface stable for the existing pipeline.
    // Fast-BTB mode does not use local/global/chooser state on the IF path.
    output logic [1:0]  if_local_pht_state_o,
    output logic [1:0]  if_global_pht_state_o,
    output logic [1:0]  if_chooser_state_o,
    output logic [BTB_AW-1:0] if_local_pht_idx_o,
    output logic [BTB_AW-1:0] if_global_pht_idx_o,
    output logic [BTB_AW-1:0] if_chooser_idx_o,

    // ================= MEM stage update path =================
    input  logic [31:0] mem_pc_i,
    input  logic        mem_is_branch_i,
    input  logic        mem_is_jump_i,
    input  logic        mem_actual_taken_i,
    input  logic [31:0] mem_actual_target_i,

    // Kept for port compatibility; unused in fast-BTB mode.
    input  logic [1:0]  mem_old_local_pht_state_i,
    input  logic [1:0]  mem_old_global_pht_state_i,
    input  logic [BTB_AW-1:0] mem_old_local_pht_idx_i,
    input  logic [BTB_AW-1:0] mem_old_global_pht_idx_i,
    input  logic [BTB_AW-1:0] mem_old_chooser_idx_i
);

    localparam int BTB_DEPTH = 1 << BTB_AW;

    (* ram_style = "distributed" *) logic [31:0] btb_target [0:BTB_DEPTH-1];
    (* ram_style = "distributed" *) logic [7:0]  btb_tag    [0:BTB_DEPTH-1];
    logic                                btb_valid  [0:BTB_DEPTH-1];

    localparam logic [17:0] IROM_PC_TAG = 18'h20000;

    logic if_pc_in_irom;
    logic mem_pc_in_irom;

    always_comb begin
        unique case (if_pc_i[31:14])
            IROM_PC_TAG: if_pc_in_irom = 1'b1;
            default:     if_pc_in_irom = 1'b0;
        endcase

        unique case (mem_pc_i[31:14])
            IROM_PC_TAG: mem_pc_in_irom = 1'b1;
            default:     mem_pc_in_irom = 1'b0;
        endcase
    end

    wire [BTB_AW-1:0] if_idx  = if_pc_in_irom ? if_pc_i[BTB_AW+1:2] : '0;
    wire [7:0]        if_tag  = if_pc_in_irom ? if_pc_i[BTB_AW+9:BTB_AW+2] : 8'd0;
    wire [BTB_AW-1:0] mem_idx = mem_pc_in_irom ? mem_pc_i[BTB_AW+1:2] : '0;
    wire [7:0]        mem_tag = mem_pc_in_irom ? mem_pc_i[BTB_AW+9:BTB_AW+2] : 8'd0;

    wire if_btb_hit = if_pc_in_irom && btb_valid[if_idx] && (btb_tag[if_idx] == if_tag);

    // Fast prediction boundary:
    //   PC/IF sees only BTB valid/tag/target.  The previous local/global/
    //   chooser predictor was accurate, but its async read and chooser logic
    //   sat in the 250MHz IF critical path.  A BTB hit predicts taken; a miss
    //   falls through.  Not-taken loop exits recover through the existing
    //   branch mispredict path.
    assign pred_taken_o = if_btb_hit;
    assign pred_target_o = if_btb_hit ? btb_target[if_idx] : 32'h0000_0000;

    // These fields are no longer needed for correctness.  Tie them off so the
    // IF/ID payload cannot pull local/global/chooser tables back into timing.
    assign if_local_pht_state_o  = 2'b00;
    assign if_global_pht_state_o = 2'b00;
    assign if_chooser_state_o    = 2'b00;
    assign if_local_pht_idx_o    = '0;
    assign if_global_pht_idx_o   = '0;
    assign if_chooser_idx_o      = '0;

    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 0; i < BTB_DEPTH; i++) begin
                btb_valid[i]   <= 1'b0;
            end
        end else if (mem_is_branch_i && mem_pc_in_irom) begin
            btb_valid[mem_idx]   <= 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (mem_is_branch_i && mem_pc_in_irom) begin
            btb_tag[mem_idx]    <= mem_tag;
            btb_target[mem_idx] <= mem_actual_target_i;
        end
    end

    // Silence unused-port lint without creating logic.
    logic _unused_fast_btb_inputs;
    assign _unused_fast_btb_inputs =
        mem_is_jump_i ^
        mem_actual_taken_i ^
        mem_old_local_pht_state_i[0] ^
        mem_old_global_pht_state_i[0] ^
        mem_old_local_pht_idx_i[0] ^
        mem_old_global_pht_idx_i[0] ^
        mem_old_chooser_idx_i[0];

endmodule
