module branch_predictor #(
    parameter int BTB_AW   = 6,
    parameter int PHT_AW   = 8,
    parameter int TAG_BITS = 32 - BTB_AW - 2
)(
    input  logic        clk,
    input  logic        rst,

    // IF-stage BP path: 64-entry BTB + tournament direction predictor.
    input  logic [31:0] if_pc_i,
    output logic        pred_taken_o,
    output logic [31:0] pred_target_o,

    output logic [1:0]  if_local_pht_state_o,
    output logic [1:0]  if_global_pht_state_o,
    output logic [1:0]  if_chooser_state_o,
    output logic [PHT_AW-1:0] if_local_pht_idx_o,
    output logic [PHT_AW-1:0] if_global_pht_idx_o,
    output logic [PHT_AW-1:0] if_chooser_idx_o,

    // MEM-stage update path.
    input  logic [31:0] mem_pc_i,
    input  logic [31:0] mem_instr_i,
    input  logic        mem_is_branch_i,
    input  logic        mem_is_jump_i,
    input  logic        mem_actual_taken_i,
    input  logic [31:0] mem_actual_target_i,

    input  logic [1:0]  mem_old_local_pht_state_i,
    input  logic [1:0]  mem_old_global_pht_state_i,
    input  logic [1:0]  mem_old_chooser_state_i,
    input  logic [PHT_AW-1:0] mem_old_local_pht_idx_i,
    input  logic [PHT_AW-1:0] mem_old_global_pht_idx_i,
    input  logic [PHT_AW-1:0] mem_old_chooser_idx_i
);

    localparam int BTB_DEPTH = 1 << BTB_AW;
    localparam int BHT_DEPTH = 1 << PHT_AW;

    localparam logic [1:0]
        NT_STRONG = 2'b00,
        NT_WEAK   = 2'b01,
        T_WEAK    = 2'b10,
        T_STRONG  = 2'b11;

    (* ram_style = "distributed" *) logic [31:0] btb_target [0:BTB_DEPTH-1];
    (* ram_style = "distributed" *) logic [TAG_BITS-1:0] btb_tag [0:BTB_DEPTH-1];
    logic btb_valid   [0:BTB_DEPTH-1];
    logic btb_is_jump [0:BTB_DEPTH-1];

    (* ram_style = "distributed" *) logic [1:0] local_pht  [0:BHT_DEPTH-1];
    (* ram_style = "distributed" *) logic [1:0] global_pht [0:BHT_DEPTH-1];
    (* ram_style = "distributed" *) logic [1:0] chooser    [0:BHT_DEPTH-1];
    logic [PHT_AW-1:0] global_history_q;

    function automatic logic [1:0] sat_update(
        input logic [1:0] state,
        input logic       taken
    );
        begin
            unique case (state)
                NT_STRONG: sat_update = taken ? NT_WEAK  : NT_STRONG;
                NT_WEAK:   sat_update = taken ? T_WEAK   : NT_STRONG;
                T_WEAK:    sat_update = taken ? T_STRONG : NT_WEAK;
                T_STRONG:  sat_update = taken ? T_STRONG : T_WEAK;
                default:   sat_update = NT_WEAK;
            endcase
        end
    endfunction

    wire [BTB_AW-1:0] if_btb_idx = if_pc_i[BTB_AW+1:2];
    wire [TAG_BITS-1:0] if_tag =
        if_pc_i[BTB_AW+TAG_BITS+1:BTB_AW+2];
    wire [PHT_AW-1:0] if_local_idx  = if_pc_i[PHT_AW+1:2];
    wire [PHT_AW-1:0] if_global_idx = if_pc_i[PHT_AW+1:2] ^ global_history_q;
    wire [PHT_AW-1:0] if_chooser_idx = if_pc_i[PHT_AW+1:2];

    wire [BTB_AW-1:0] mem_btb_idx = mem_pc_i[BTB_AW+1:2];
    wire [TAG_BITS-1:0] mem_tag =
        mem_pc_i[BTB_AW+TAG_BITS+1:BTB_AW+2];

    wire if_btb_hit = btb_valid[if_btb_idx] &&
                      (btb_tag[if_btb_idx] == if_tag);
    wire [1:0] if_local_state  = local_pht[if_local_idx];
    wire [1:0] if_global_state = global_pht[if_global_idx];
    wire [1:0] if_chooser_state = chooser[if_chooser_idx];
    wire       if_local_taken  = if_local_state[1];
    wire       if_global_taken = if_global_state[1];
    wire       if_use_global   = if_chooser_state[1];
    // Keep global/chooser state flowing with the instruction for training,
    // but do not put that wider tournament mux on the same-cycle PC path.
    wire       if_cond_taken   = if_local_taken;

    assign pred_taken_o =
        if_btb_hit &&
        (btb_is_jump[if_btb_idx] || if_cond_taken);
    assign pred_target_o = if_btb_hit ? btb_target[if_btb_idx] : 32'h0000_0000;

    assign if_local_pht_state_o  = if_local_state;
    assign if_global_pht_state_o = if_global_state;
    assign if_chooser_state_o    = if_chooser_state;
    assign if_local_pht_idx_o    = if_local_idx;
    assign if_global_pht_idx_o   = if_global_idx;
    assign if_chooser_idx_o      = if_chooser_idx;

    wire mem_update_valid = mem_is_branch_i;
    wire mem_update_cond  = mem_update_valid && !mem_is_jump_i;
    wire mem_local_correct =
        (mem_old_local_pht_state_i[1] == mem_actual_taken_i);
    wire mem_global_correct =
        (mem_old_global_pht_state_i[1] == mem_actual_taken_i);

    initial begin
        for (int i = 0; i < BHT_DEPTH; i++) begin
            local_pht[i]  = NT_WEAK;
            global_pht[i] = NT_WEAK;
            chooser[i]    = NT_WEAK;
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            global_history_q <= '0;
            for (int i = 0; i < BTB_DEPTH; i++) begin
                btb_valid[i]   = 1'b0;
                btb_is_jump[i] = 1'b0;
            end
        end else if (mem_update_valid) begin
            btb_valid[mem_btb_idx]   <= 1'b1;
            btb_is_jump[mem_btb_idx] <= mem_is_jump_i;

            if (mem_update_cond) begin
                local_pht[mem_old_local_pht_idx_i] <=
                    sat_update(mem_old_local_pht_state_i,
                               mem_actual_taken_i);
                global_pht[mem_old_global_pht_idx_i] <=
                    sat_update(mem_old_global_pht_state_i,
                               mem_actual_taken_i);

                if (mem_local_correct != mem_global_correct) begin
                    chooser[mem_old_chooser_idx_i] <=
                        sat_update(mem_old_chooser_state_i,
                                   mem_global_correct);
                end

                global_history_q <= {global_history_q[PHT_AW-2:0],
                                     mem_actual_taken_i};
            end
        end
    end

    always_ff @(posedge clk) begin
        if (mem_update_valid) begin
            btb_tag[mem_btb_idx]    <= mem_tag;
            btb_target[mem_btb_idx] <= mem_actual_target_i;
        end
    end

    logic unused_predictor_metadata;
    assign unused_predictor_metadata = ^{mem_instr_i,
                                         if_global_taken,
                                         if_use_global};

endmodule
