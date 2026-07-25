module pc_reg #(
    parameter int PC_BTB_AW   = 5,
    parameter int PC_TAG_BITS = 32 - PC_BTB_AW - 2,
    parameter int RAS_AW      = 3
)(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,

    // Unified redirect path for trap/mret/branch recovery.
    input  logic        redirect_valid_i,
    input  logic [31:0] redirect_target_i,

    // BP side prediction: 64-entry BP BTB + 256-entry BHT.
    input  logic        bp_pred_taken_i,
    input  logic [31:0] bp_pred_target_i,

    // MEM side update for the PC-local 32-entry BTB + 8-entry RAS.
    input  logic        update_valid_i,
    input  logic [31:0] update_pc_i,
    input  logic [31:0] update_instr_i,
    input  logic        update_is_jump_i,
    input  logic [31:0] update_target_i,

    output logic        if_pred_taken_o,
    output logic [31:0] if_pred_target_o,

    output logic [31:0] pc_curr_o
);

    localparam int PC_BTB_DEPTH = 1 << PC_BTB_AW;
    localparam int RAS_DEPTH    = 1 << RAS_AW;
    localparam logic [RAS_AW:0] RAS_COUNT_MAX = {1'b1, {RAS_AW{1'b0}}};

    (* ram_style = "distributed" *) logic [31:0] pc_btb_target [0:PC_BTB_DEPTH-1];
    (* ram_style = "distributed" *) logic [PC_TAG_BITS-1:0] pc_btb_tag [0:PC_BTB_DEPTH-1];
    logic pc_btb_valid     [0:PC_BTB_DEPTH-1];
    logic pc_btb_is_jump   [0:PC_BTB_DEPTH-1];
    logic pc_btb_is_return [0:PC_BTB_DEPTH-1];

    logic [31:0] ras [0:RAS_DEPTH-1];
    logic [RAS_AW-1:0] ras_sp;
    logic [RAS_AW:0]   ras_count;

    wire [PC_BTB_AW-1:0] pc_btb_idx = pc_curr_o[PC_BTB_AW+1:2];
    wire [PC_TAG_BITS-1:0] pc_tag =
        pc_curr_o[PC_BTB_AW+PC_TAG_BITS+1:PC_BTB_AW+2];

    wire [PC_BTB_AW-1:0] update_btb_idx = update_pc_i[PC_BTB_AW+1:2];
    wire [PC_TAG_BITS-1:0] update_tag =
        update_pc_i[PC_BTB_AW+PC_TAG_BITS+1:PC_BTB_AW+2];

    wire pc_btb_hit = pc_btb_valid[pc_btb_idx] &&
                      (pc_btb_tag[pc_btb_idx] == pc_tag);

    wire ras_not_empty = (ras_count != '0);
    wire [RAS_AW-1:0] ras_top_idx = ras_sp - {{(RAS_AW-1){1'b0}}, 1'b1};
    wire [31:0] ras_target = ras[ras_top_idx];

    wire pc_return_hit = pc_btb_hit && pc_btb_is_return[pc_btb_idx];
    wire pc_jump_hit   = pc_btb_hit && pc_btb_is_jump[pc_btb_idx];

    // BP decides conditional direction.  The PC-local BTB covers
    // unconditional jumps on BP misses, and RAS overrides return targets.
    assign if_pred_taken_o = bp_pred_taken_i || pc_jump_hit ||
                             (pc_return_hit && ras_not_empty);
    assign if_pred_target_o =
        (pc_return_hit && ras_not_empty) ? ras_target :
        bp_pred_taken_i                  ? bp_pred_target_i :
        pc_jump_hit                      ? pc_btb_target[pc_btb_idx] :
                                           32'h0000_0000;

    wire [6:0] update_opcode = update_instr_i[6:0];
    wire [4:0] update_rd     = update_instr_i[11:7];
    wire [4:0] update_rs1    = update_instr_i[19:15];
    wire update_is_jalr      = (update_opcode == 7'b1100111);
    wire update_is_return    = update_is_jalr && (update_rs1 == 5'd1);
    wire update_is_call      = update_is_jump_i && (update_rd == 5'd1) &&
                               !(update_is_jalr && (update_rs1 == 5'd1));

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_curr_o <= 32'h8000_0000;
        end else if (redirect_valid_i) begin
            pc_curr_o <= redirect_target_i;
        end else if (!stall_i) begin
            if (if_pred_taken_o) begin
                pc_curr_o <= if_pred_target_o;
            end else begin
                pc_curr_o <= pc_curr_o + 32'd4;
            end
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            ras_sp    <= '0;
            ras_count <= '0;
            for (int i = 0; i < PC_BTB_DEPTH; i++) begin
                pc_btb_valid[i]     <= 1'b0;
                pc_btb_is_jump[i]   <= 1'b0;
                pc_btb_is_return[i] <= 1'b0;
            end
        end else if (update_valid_i) begin
            pc_btb_valid[update_btb_idx]     <= 1'b1;
            pc_btb_is_jump[update_btb_idx]   <= update_is_jump_i;
            pc_btb_is_return[update_btb_idx] <= update_is_return;

            if (update_is_call) begin
                ras[ras_sp] <= update_pc_i + 32'd4;
                ras_sp <= ras_sp + {{(RAS_AW-1){1'b0}}, 1'b1};
                if (ras_count != RAS_COUNT_MAX) begin
                    ras_count <= ras_count + {{RAS_AW{1'b0}}, 1'b1};
                end
            end else if (update_is_return && ras_not_empty) begin
                ras_sp <= ras_top_idx;
                ras_count <= ras_count - {{RAS_AW{1'b0}}, 1'b1};
            end
        end
    end

    always_ff @(posedge clk) begin
        if (update_valid_i) begin
            pc_btb_tag[update_btb_idx]    <= update_tag;
            pc_btb_target[update_btb_idx] <= update_target_i;
        end
    end

endmodule
