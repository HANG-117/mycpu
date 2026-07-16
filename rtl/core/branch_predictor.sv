module branch_predictor #(
    parameter BTB_AW = 5
)(
    input  logic        clk,
    input  logic        rst,

    // ================= IF stage prediction path =================
    input  logic [31:0] if_pc_i,
    output logic        pred_taken_o,
    output logic [31:0] pred_target_o,

    // 【新增】输出 IF 阶段查到的三张表旧状态给流水线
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

    // 【新增】接收从 MEM 阶段流水线传回的三张表旧状态
    input  logic [1:0]  mem_old_local_pht_state_i,
    input  logic [1:0]  mem_old_global_pht_state_i,
    input  logic [BTB_AW-1:0] mem_old_local_pht_idx_i,
    input  logic [BTB_AW-1:0] mem_old_global_pht_idx_i,
    input  logic [BTB_AW-1:0] mem_old_chooser_idx_i
);

    localparam int BTB_DEPTH       = 1 << BTB_AW;
    localparam int LOCAL_HIST_BITS = 4;

    localparam logic [1:0]
        NT_STRONG = 2'b00,
        NT_WEAK   = 2'b01,
        T_WEAK    = 2'b10,
        T_STRONG  = 2'b11;

    (* ram_style = "distributed" *) logic [31:0] btb_target [0:BTB_DEPTH-1];
    (* ram_style = "distributed" *) logic [7:0]  btb_tag    [0:BTB_DEPTH-1];
    logic                                btb_valid  [0:BTB_DEPTH-1];
    logic                                btb_is_jump[0:BTB_DEPTH-1];

    logic [LOCAL_HIST_BITS-1:0] local_hist [0:BTB_DEPTH-1];
    (* ram_style = "distributed" *) logic [1:0] local_pht [0:BTB_DEPTH-1];
    (* ram_style = "distributed" *) logic [1:0] global_pht[0:BTB_DEPTH-1];
    (* ram_style = "distributed" *) logic [1:0] chooser   [0:BTB_DEPTH-1];

    logic [BTB_AW-1:0] global_history;
    (* keep = "true", max_fanout = "4" *) logic [BTB_AW-1:0] global_history_if_q;
    logic [BTB_AW-1:0] global_history_next;

    wire [BTB_AW-1:0] if_idx = if_pc_i[BTB_AW+1:2];
    wire [7:0]        if_tag = if_pc_i[BTB_AW+9:BTB_AW+2];

    wire [BTB_AW-1:0] mem_idx = mem_pc_i[BTB_AW+1:2];
    wire [7:0]        mem_tag = mem_pc_i[BTB_AW+9:BTB_AW+2];

    wire [LOCAL_HIST_BITS-1:0] if_local_hist  = local_hist[if_idx];
    wire [LOCAL_HIST_BITS-1:0] mem_local_hist = local_hist[mem_idx];

    wire [BTB_AW-1:0] if_local_hist_ext =
        {{(BTB_AW-LOCAL_HIST_BITS){1'b0}}, if_local_hist};

    wire [BTB_AW-1:0] if_local_pht_idx  = if_idx  ^ if_local_hist_ext;

    wire [BTB_AW-1:0] if_global_pht_idx  = if_idx  ^ global_history_if_q;

    wire [BTB_AW-1:0] if_chooser_idx  = if_idx  ^ if_local_hist_ext  ^ global_history_if_q;

    // 【核心剥离点 1】：在 IF 阶段输出查到的状态
    assign if_local_pht_state_o  = local_pht[if_local_pht_idx];
    assign if_global_pht_state_o = global_pht[if_global_pht_idx];
    assign if_chooser_state_o    = chooser[if_chooser_idx];
    assign if_local_pht_idx_o    = if_local_pht_idx;
    assign if_global_pht_idx_o   = if_global_pht_idx;
    assign if_chooser_idx_o      = if_chooser_idx;

    wire if_btb_hit      = btb_valid[if_idx] && (btb_tag[if_idx] == if_tag);
    wire if_local_taken  = if_local_pht_state_o[1];
    wire if_global_taken = if_global_pht_state_o[1];
    wire if_use_global   = if_chooser_state_o[1];

    wire if_direction_taken =
        (if_local_taken == if_global_taken) ? if_local_taken :
        (if_use_global ? if_global_taken : if_local_taken);

    assign pred_taken_o =
        if_btb_hit &&
        (btb_is_jump[if_idx] || if_direction_taken);

    // A target is meaningful whenever the BTB matches.  Do not gate this
    // 32-bit path with pred_taken_o: pred_taken_o depends on the PHT/chooser
    // chain and otherwise fans out to every target mux bit.  Correctness is
    // unchanged: a predicted-taken branch always has if_btb_hit asserted;
    // a not-taken prediction is already detected by the direction mismatch.
    assign pred_target_o = if_btb_hit ? btb_target[if_idx] : 32'h0000_0000;

    wire mem_update_valid = mem_is_branch_i;
    wire mem_update_cond  = mem_update_valid && !mem_is_jump_i;
    assign global_history_next = mem_update_cond
                               ? {global_history[BTB_AW-2:0], mem_actual_taken_i}
                               : global_history;

    // 【核心剥离点 2】：验证正确性时，不从 PHT 异步读取，使用流水线旧状态
    wire mem_local_was_right  = (mem_old_local_pht_state_i[1]  == mem_actual_taken_i);
    wire mem_global_was_right = (mem_old_global_pht_state_i[1] == mem_actual_taken_i);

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

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            global_history <= '0;
            global_history_if_q <= '0;
            for (int i = 0; i < BTB_DEPTH; i++) begin
                btb_valid[i]   <= 1'b0;
                btb_is_jump[i] <= 1'b0;
                local_hist[i]  <= '0;
                local_pht[i]   <= NT_WEAK;
                global_pht[i]  <= NT_WEAK;
                chooser[i]     <= NT_WEAK;
            end
        end else begin
            global_history_if_q <= global_history_next;

            if (mem_update_valid) begin
                btb_valid[mem_idx]   <= 1'b1;
                btb_is_jump[mem_idx] <= mem_is_jump_i;

                if (mem_update_cond) begin
                    // 【核心剥离点 3】：状态机计算不再依赖异步读取
                    local_pht[mem_old_local_pht_idx_i]   <= sat_update(local_pht[mem_old_local_pht_idx_i], mem_actual_taken_i);
                    global_pht[mem_old_global_pht_idx_i] <= sat_update(global_pht[mem_old_global_pht_idx_i], mem_actual_taken_i);

                    if (mem_local_was_right != mem_global_was_right) begin
                        chooser[mem_old_chooser_idx_i] <= sat_update(chooser[mem_old_chooser_idx_i], mem_global_was_right);
                    end

                    local_hist[mem_idx] <= {mem_local_hist[LOCAL_HIST_BITS-2:0], mem_actual_taken_i};
                    global_history      <= global_history_next;
                end
            end
        end
    end

    always_ff @(posedge clk) begin
        if (mem_update_valid) begin
            btb_tag[mem_idx]    <= mem_tag;
            btb_target[mem_idx] <= mem_actual_target_i;
        end
    end

endmodule
