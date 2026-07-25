module branch_predictor #(
    parameter int BTB_AW   = 6,
    parameter int PHT_AW   = 8,
    parameter int TAG_BITS = 10,
    parameter int GHR_BITS = 12
)(
    input  logic        clk,
    input  logic        rst,

    // ================= IF stage light prediction path =================
    input  logic [31:0] if_pc_i,
    output logic        pred_taken_o,
    output logic [31:0] pred_target_o,

    output logic [1:0]  if_local_pht_state_o,
    output logic [1:0]  if_global_pht_state_o,
    output logic [1:0]  if_chooser_state_o,
    output logic [PHT_AW-1:0] if_local_pht_idx_o,
    output logic [PHT_AW-1:0] if_global_pht_idx_o,
    output logic [PHT_AW-1:0] if_chooser_idx_o,

    // ================= MEM stage deep update path =================
    input  logic [31:0] mem_pc_i,
    input  logic        mem_is_branch_i,
    input  logic        mem_is_jump_i,
    input  logic        mem_actual_taken_i,
    input  logic [31:0] mem_actual_target_i,

    input  logic [1:0]  mem_old_local_pht_state_i,
    input  logic [1:0]  mem_old_global_pht_state_i,
    input  logic [PHT_AW-1:0] mem_old_local_pht_idx_i,
    input  logic [PHT_AW-1:0] mem_old_global_pht_idx_i,
    input  logic [PHT_AW-1:0] mem_old_chooser_idx_i
);

    localparam int BTB_DEPTH = 1 << BTB_AW;
    localparam int PHT_DEPTH = 1 << PHT_AW;

    localparam logic [1:0]
        NT_STRONG = 2'b00,
        NT_WEAK   = 2'b01,
        T_WEAK    = 2'b10,
        T_STRONG  = 2'b11;

    (* ram_style = "distributed" *) logic [31:0] btb_target [0:BTB_DEPTH-1];
    (* ram_style = "distributed" *) logic [TAG_BITS-1:0] btb_tag [0:BTB_DEPTH-1];
    logic btb_valid   [0:BTB_DEPTH-1];
    logic btb_is_jump [0:BTB_DEPTH-1];

    (* ram_style = "distributed" *) logic [1:0] global_pht [0:PHT_DEPTH-1];
    logic [GHR_BITS-1:0] global_history;
    (* keep = "true", max_fanout = "8" *) logic [GHR_BITS-1:0] global_history_if_q;
    logic [GHR_BITS-1:0] global_history_next;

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
                default:   sat_update = T_WEAK;
            endcase
        end
    endfunction

    function automatic logic [PHT_AW-1:0] pc_hash(
        input logic [31:0] pc
    );
        begin
            pc_hash = pc[PHT_AW+1:2] ^ pc[(2*PHT_AW)+1:PHT_AW+2];
        end
    endfunction

    function automatic logic [PHT_AW-1:0] fold_history(
        input logic [GHR_BITS-1:0] hist
    );
        logic [PHT_AW-1:0] folded;
        begin
            folded = '0;
            for (int i = 0; i < GHR_BITS; i++) begin
                folded[i % PHT_AW] = folded[i % PHT_AW] ^ hist[i];
            end
            fold_history = folded;
        end
    endfunction

    wire [BTB_AW-1:0] if_btb_idx = if_pc_i[BTB_AW+1:2];
    wire [TAG_BITS-1:0] if_tag =
        if_pc_i[BTB_AW+TAG_BITS+1:BTB_AW+2];

    wire [BTB_AW-1:0] mem_btb_idx = mem_pc_i[BTB_AW+1:2];
    wire [TAG_BITS-1:0] mem_tag =
        mem_pc_i[BTB_AW+TAG_BITS+1:BTB_AW+2];

    wire [PHT_AW-1:0] if_gshare_idx =
        pc_hash(if_pc_i) ^ fold_history(global_history_if_q);
    wire [1:0] if_gshare_state = global_pht[if_gshare_idx];
    wire if_btb_hit = btb_valid[if_btb_idx] &&
                      (btb_tag[if_btb_idx] == if_tag);

    // The IF path is only a direct-mapped BTB lookup plus one direction-table
    // read.  Deep training state travels with the instruction to MEM.
    assign pred_taken_o =
        if_btb_hit && (btb_is_jump[if_btb_idx] || if_gshare_state[1]);

    assign pred_target_o = if_btb_hit ? btb_target[if_btb_idx] : 32'h0000_0000;

    assign if_local_pht_state_o  = if_gshare_state;
    assign if_global_pht_state_o = if_gshare_state;
    assign if_chooser_state_o    = T_WEAK;
    assign if_local_pht_idx_o    = if_gshare_idx;
    assign if_global_pht_idx_o   = if_gshare_idx;
    assign if_chooser_idx_o      = if_gshare_idx;

    wire mem_update_valid = mem_is_branch_i;
    wire mem_update_cond  = mem_update_valid && !mem_is_jump_i;
    assign global_history_next =
        mem_update_cond ? {global_history[GHR_BITS-2:0], mem_actual_taken_i}
                        : global_history;

    initial begin
        for (int i = 0; i < PHT_DEPTH; i++) begin
            global_pht[i] = T_WEAK;
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            global_history      <= '0;
            global_history_if_q <= '0;
            for (int i = 0; i < BTB_DEPTH; i++) begin
                btb_valid[i]   <= 1'b0;
                btb_is_jump[i] <= 1'b0;
            end
        end else begin
            global_history_if_q <= global_history_next;

            if (mem_update_valid) begin
                btb_valid[mem_btb_idx]   <= 1'b1;
                btb_is_jump[mem_btb_idx] <= mem_is_jump_i;

                if (mem_update_cond) begin
                    global_pht[mem_old_global_pht_idx_i] <=
                        sat_update(mem_old_global_pht_state_i,
                                   mem_actual_taken_i);
                    global_history <= global_history_next;
                end
            end
        end
    end

    always_ff @(posedge clk) begin
        if (mem_update_valid) begin
            btb_tag[mem_btb_idx]    <= mem_tag;
            btb_target[mem_btb_idx] <= mem_actual_target_i;
        end
    end

    logic unused_old_predictor_metadata;
    assign unused_old_predictor_metadata =
        ^{mem_old_local_pht_state_i,
          mem_old_local_pht_idx_i,
          mem_old_chooser_idx_i};

endmodule
