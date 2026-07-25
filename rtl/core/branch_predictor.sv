module branch_predictor #(
    parameter int BTB_AW   = 5,
    parameter int PHT_AW   = 8,
    parameter int TAG_BITS = 32 - BTB_AW - 2,
    parameter int RAS_AW   = 3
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

    // ================= MEM stage update path =================
    input  logic [31:0] mem_pc_i,
    input  logic [31:0] mem_instr_i,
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
    localparam int BHT_DEPTH = 1 << PHT_AW;
    localparam int RAS_DEPTH = 1 << RAS_AW;
    localparam logic [RAS_AW:0] RAS_COUNT_MAX = {1'b1, {RAS_AW{1'b0}}};

    localparam logic [1:0]
        NT_STRONG = 2'b00,
        NT_WEAK   = 2'b01,
        T_WEAK    = 2'b10,
        T_STRONG  = 2'b11;

    (* ram_style = "distributed" *) logic [31:0] btb_target [0:BTB_DEPTH-1];
    (* ram_style = "distributed" *) logic [TAG_BITS-1:0] btb_tag [0:BTB_DEPTH-1];
    logic btb_valid     [0:BTB_DEPTH-1];
    logic btb_is_jump   [0:BTB_DEPTH-1];
    logic btb_is_return [0:BTB_DEPTH-1];

    (* ram_style = "distributed" *) logic [1:0] bht [0:BHT_DEPTH-1];

    logic [31:0] ras [0:RAS_DEPTH-1];
    logic [RAS_AW-1:0] ras_sp;
    logic [RAS_AW:0]   ras_count;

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
    wire [PHT_AW-1:0] if_bht_idx = if_pc_i[PHT_AW+1:2];

    wire [BTB_AW-1:0] mem_btb_idx = mem_pc_i[BTB_AW+1:2];
    wire [TAG_BITS-1:0] mem_tag =
        mem_pc_i[BTB_AW+TAG_BITS+1:BTB_AW+2];

    wire if_btb_hit = btb_valid[if_btb_idx] &&
                      (btb_tag[if_btb_idx] == if_tag);
    wire [1:0] if_bht_state = bht[if_bht_idx];
    wire ras_not_empty = (ras_count != '0);
    wire [RAS_AW-1:0] ras_top_idx = ras_sp - {{(RAS_AW-1){1'b0}}, 1'b1};
    wire [31:0] ras_target = ras[ras_top_idx];

    wire if_return_hit = if_btb_hit && btb_is_return[if_btb_idx];
    wire [31:0] if_btb_target =
        (if_return_hit && ras_not_empty) ? ras_target : btb_target[if_btb_idx];

    // BTB and BHT are looked up in parallel from PC.  The BHT only supplies
    // direction; BTB/RAS supply the target.
    assign pred_taken_o =
        if_btb_hit &&
        (btb_is_jump[if_btb_idx] || if_bht_state[1]);
    assign pred_target_o = if_btb_hit ? if_btb_target : 32'h0000_0000;

    assign if_local_pht_state_o  = if_bht_state;
    assign if_global_pht_state_o = if_bht_state;
    assign if_chooser_state_o    = NT_WEAK;
    assign if_local_pht_idx_o    = if_bht_idx;
    assign if_global_pht_idx_o   = if_bht_idx;
    assign if_chooser_idx_o      = if_bht_idx;

    wire mem_update_valid = mem_is_branch_i;
    wire mem_update_cond  = mem_update_valid && !mem_is_jump_i;

    wire [6:0] mem_opcode = mem_instr_i[6:0];
    wire [4:0] mem_rd     = mem_instr_i[11:7];
    wire [4:0] mem_rs1    = mem_instr_i[19:15];
    wire mem_is_jalr      = (mem_opcode == 7'b1100111);
    wire mem_is_return    = mem_is_jalr && (mem_rs1 == 5'd1);
    wire mem_is_call      = mem_is_jump_i && (mem_rd == 5'd1) &&
                            !(mem_is_jalr && (mem_rs1 == 5'd1));

    initial begin
        for (int i = 0; i < BHT_DEPTH; i++) begin
            bht[i] = NT_WEAK;
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            ras_sp    <= '0;
            ras_count <= '0;
            for (int i = 0; i < BTB_DEPTH; i++) begin
                btb_valid[i]     <= 1'b0;
                btb_is_jump[i]   <= 1'b0;
                btb_is_return[i] <= 1'b0;
            end
        end else begin
            if (mem_update_valid) begin
                btb_valid[mem_btb_idx]     <= 1'b1;
                btb_is_jump[mem_btb_idx]   <= mem_is_jump_i;
                btb_is_return[mem_btb_idx] <= mem_is_return;

                if (mem_update_cond) begin
                    bht[mem_old_local_pht_idx_i] <=
                        sat_update(mem_old_local_pht_state_i,
                                   mem_actual_taken_i);
                end

                if (mem_is_call) begin
                    ras[ras_sp] <= mem_pc_i + 32'd4;
                    ras_sp <= ras_sp + {{(RAS_AW-1){1'b0}}, 1'b1};
                    if (ras_count != RAS_COUNT_MAX) begin
                        ras_count <= ras_count + {{RAS_AW{1'b0}}, 1'b1};
                    end
                end else if (mem_is_return && ras_not_empty) begin
                    ras_sp <= ras_top_idx;
                    ras_count <= ras_count - {{RAS_AW{1'b0}}, 1'b1};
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

    logic unused_predictor_metadata;
    assign unused_predictor_metadata =
        ^{mem_old_global_pht_state_i,
          mem_old_global_pht_idx_i,
          mem_old_chooser_idx_i};

endmodule
