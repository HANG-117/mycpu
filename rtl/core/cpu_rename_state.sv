module cpu_rename_state #(
    parameter int PHY_REG_NUM = cpu_rob_pkg::PHY_REG_NUM
) (
    input  logic                              clk_i,
    input  logic                              rst_i,

    input  logic [4:0]                        src1_arch_i,
    input  logic [4:0]                        src2_arch_i,
    input  logic [4:0]                        dst_arch_i,
    output logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] src1_phy_o,
    output logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] src2_phy_o,
    output logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] old_dst_phy_o,

    input  logic                              rename_valid_i,
    input  logic                              rename_rd_wen_i,
    output logic                              rename_ready_o,
    output logic                              rename_fire_o,
    output logic                              alloc_valid_o,
    output logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] new_dst_phy_o,

    // Retirement updates only committed state and releases the stale
    // destination saved in the ROB. A younger speculative mapping of the same
    // architectural register remains in RAT.
    input  logic                              commit0_valid_i,
    input  logic                              commit0_rd_wen_i,
    input  logic [4:0]                        commit0_arch_i,
    input  logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] commit0_new_phy_i,
    input  logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] commit0_old_phy_i,
    input  logic                              commit1_valid_i,
    input  logic                              commit1_rd_wen_i,
    input  logic [4:0]                        commit1_arch_i,
    input  logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] commit1_new_phy_i,
    input  logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] commit1_old_phy_i,

    // A branch recovery keeps the resolving entry and every older ROB entry.
    // The ROB scans that surviving window in age order and returns both the
    // youngest mapping per architectural register and every still-live
    // physical destination.  This preserves intermediate physical values that
    // older surviving consumers may still reference.
    input  logic                              recover_valid_i,
    input  logic [31:0]                       recover_map_valid_i,
    input  logic [32*cpu_rob_pkg::PHY_REG_WIDTH-1:0] recover_map_phy_i,
    input  logic [PHY_REG_NUM-1:0]            recover_live_phy_i,

    // Full recovery to committed state. Branch-selective recovery will later
    // use a ROB walk; this input deliberately does not claim that capability.
    input  logic                              flush_to_commit_i,

    input  logic [4:0]                        debug_arch_i,
    output logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] debug_rat_phy_o,
    output logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] debug_rrat_phy_o,
    output logic [PHY_REG_NUM-1:0]            free_bitmap_o,
    output logic [$clog2(PHY_REG_NUM+1)-1:0]  free_count_o
);

    import cpu_rob_pkg::*;

    typedef logic [PHY_REG_WIDTH-1:0] phy_reg_t;
    localparam phy_reg_t PHY_REG_LIMIT = phy_reg_t'(PHY_REG_NUM);

    phy_reg_t rat_q  [0:31];
    phy_reg_t rat_d  [0:31];
    phy_reg_t rrat_q [0:31];
    phy_reg_t rrat_d [0:31];
    logic [PHY_REG_NUM-1:0] free_q;
    logic [PHY_REG_NUM-1:0] free_d;

    logic [PHY_REG_NUM-1:0] alloc_candidates;
    logic                   rename_needs_alloc;
    logic                   selected_valid;
    logic                   commit0_update_valid;
    logic                   commit0_release_valid;
    logic                   commit1_update_valid;
    logic                   commit1_release_valid;
    phy_reg_t               selected_phy;
    logic [$clog2(PHY_REG_NUM+1)-1:0] free_count_comb;
    logic                   reset_seen_q;

    always_comb begin
        src1_phy_o = (src1_arch_i == 5'd0) ? '0 : rat_q[src1_arch_i];
        src2_phy_o = (src2_arch_i == 5'd0) ? '0 : rat_q[src2_arch_i];
        old_dst_phy_o = (dst_arch_i == 5'd0) ? '0 : rat_q[dst_arch_i];
        debug_rat_phy_o = (debug_arch_i == 5'd0) ? '0 : rat_q[debug_arch_i];
        debug_rrat_phy_o = (debug_arch_i == 5'd0) ? '0 : rrat_q[debug_arch_i];

        commit0_update_valid = commit0_valid_i && commit0_rd_wen_i &&
            (commit0_arch_i != 5'd0) && (commit0_new_phy_i != '0) &&
            (commit0_new_phy_i < PHY_REG_LIMIT);
        commit0_release_valid = commit0_update_valid &&
            (commit0_old_phy_i != '0) &&
            (commit0_old_phy_i < PHY_REG_LIMIT) &&
            (commit0_old_phy_i != commit0_new_phy_i);
        commit1_update_valid = commit1_valid_i && commit1_rd_wen_i &&
            (commit1_arch_i != 5'd0) && (commit1_new_phy_i != '0) &&
            (commit1_new_phy_i < PHY_REG_LIMIT);
        commit1_release_valid = commit1_update_valid &&
            (commit1_old_phy_i != '0) &&
            (commit1_old_phy_i < PHY_REG_LIMIT) &&
            (commit1_old_phy_i != commit1_new_phy_i);

        // Allocation observes only registered free-list state. A physical
        // register released by retirement becomes reusable after this edge.
        // Keeping retirement out of rename_ready_o breaks the combinational
        // issue/retire/dispatch return path.
        alloc_candidates = free_q;
        selected_valid = 1'b0;
        selected_phy = '0;
        for (int idx = 1; idx < PHY_REG_NUM; idx = idx + 1) begin
            if (!selected_valid && alloc_candidates[idx]) begin
                selected_valid = 1'b1;
                selected_phy = phy_reg_t'(idx);
            end
        end

        rename_needs_alloc = rename_rd_wen_i && (dst_arch_i != 5'd0);
        rename_ready_o = !rename_needs_alloc || selected_valid;
        // Recovery is a state-update priority, not part of the combinational
        // resource-ready cone. The caller must suppress rename_valid_i while
        // redirecting or flushing.
        rename_fire_o = rename_valid_i && rename_ready_o;
        alloc_valid_o = rename_fire_o && rename_needs_alloc;
        // The candidate tag is a pure function of registered rename state.
        // alloc_valid_o remains the only state-changing handshake. This keeps
        // queue ready from feeding back through the dispatched data packet.
        new_dst_phy_o = (rename_needs_alloc && selected_valid)
                      ? selected_phy : '0;

        free_bitmap_o = free_q;
        free_count_comb = '0;
        for (int idx = 0; idx < PHY_REG_NUM; idx = idx + 1) begin
            if (free_q[idx])
                free_count_comb = free_count_comb + 1'b1;
        end
        free_count_o = free_count_comb;
    end

    always_comb begin
        for (int arch = 0; arch < 32; arch = arch + 1) begin
            rat_d[arch] = rat_q[arch];
            rrat_d[arch] = rrat_q[arch];
        end
        free_d = free_q;

        if (commit0_update_valid) begin
            rrat_d[commit0_arch_i] = commit0_new_phy_i;
            if (commit0_release_valid)
                free_d[commit0_old_phy_i] = 1'b1;
        end
        // lane1 is younger and therefore wins a same-architectural-register
        // dual retirement after lane0 has released its stale mapping.
        if (commit1_update_valid) begin
            rrat_d[commit1_arch_i] = commit1_new_phy_i;
            if (commit1_release_valid)
                free_d[commit1_old_phy_i] = 1'b1;
        end

        if (alloc_valid_o) begin
            rat_d[dst_arch_i] = selected_phy;
            free_d[selected_phy] = 1'b0;
        end

        if (recover_valid_i) begin
            free_d = '1;
            for (int arch = 0; arch < 32; arch = arch + 1) begin
                rat_d[arch] = rrat_d[arch];
                free_d[rrat_d[arch]] = 1'b0;
                if (recover_map_valid_i[arch])
                    rat_d[arch] = recover_map_phy_i[
                        arch*PHY_REG_WIDTH +: PHY_REG_WIDTH
                    ];
            end
            for (int phy = 0; phy < PHY_REG_NUM; phy = phy + 1) begin
                if (recover_live_phy_i[phy])
                    free_d[phy] = 1'b0;
            end
        end

        if (flush_to_commit_i) begin
            free_d = '1;
            for (int arch = 0; arch < 32; arch = arch + 1) begin
                rat_d[arch] = rrat_d[arch];
                free_d[rrat_d[arch]] = 1'b0;
            end
        end

        rat_d[0] = '0;
        rrat_d[0] = '0;
        free_d[0] = 1'b0;
    end

    always_ff @(posedge clk_i) begin
        if (rst_i)
            reset_seen_q <= 1'b1;
        if (rst_i) begin
            for (int arch = 0; arch < 32; arch = arch + 1) begin
                rat_q[arch] <= phy_reg_t'(arch);
                rrat_q[arch] <= phy_reg_t'(arch);
            end
            for (int phy = 0; phy < PHY_REG_NUM; phy = phy + 1)
                free_q[phy] <= (phy >= 32);
        end else begin
            for (int arch = 0; arch < 32; arch = arch + 1) begin
                rat_q[arch] <= rat_d[arch];
                rrat_q[arch] <= rrat_d[arch];
            end
            free_q <= free_d;
        end
    end

`ifdef VERILATOR
    always_ff @(posedge clk_i) begin
        if (!rst_i && reset_seen_q) begin
            assert (rat_q[0] == '0 && rrat_q[0] == '0)
                else $fatal(1, "rename x0 mapping changed");
            assert (!free_q[0])
                else $fatal(1, "physical zero entered free list");
            assert (!((flush_to_commit_i || recover_valid_i) && rename_valid_i))
                else $fatal(1, "rename valid was asserted during recovery");

            if (commit0_valid_i && commit0_rd_wen_i &&
                (commit0_arch_i != 5'd0)) begin
                assert ((commit0_new_phy_i != '0) &&
                        (commit0_new_phy_i < PHY_REG_LIMIT))
                    else $fatal(1, "retirement lane0 supplied invalid new physical destination");
                assert (commit0_old_phy_i < PHY_REG_LIMIT)
                    else $fatal(1, "retirement lane0 supplied invalid stale physical destination");
            end
            if (commit1_valid_i && commit1_rd_wen_i &&
                (commit1_arch_i != 5'd0)) begin
                assert ((commit1_new_phy_i != '0) &&
                        (commit1_new_phy_i < PHY_REG_LIMIT))
                    else $fatal(1, "retirement lane1 supplied invalid new physical destination");
                assert (commit1_old_phy_i < PHY_REG_LIMIT)
                    else $fatal(1, "retirement lane1 supplied invalid stale physical destination");
            end

            if (recover_valid_i) begin
                assert (!recover_map_valid_i[0])
                    else $fatal(1, "recovery supplied an x0 speculative mapping");
                assert (!recover_live_phy_i[0])
                    else $fatal(1, "recovery marked physical zero speculative-live");
                for (int arch = 1; arch < 32; arch = arch + 1) begin
                    if (recover_map_valid_i[arch]) begin
                        assert ((recover_map_phy_i[
                                    arch*PHY_REG_WIDTH +: PHY_REG_WIDTH
                                ] != '0) &&
                                (recover_map_phy_i[
                                    arch*PHY_REG_WIDTH +: PHY_REG_WIDTH
                                ] < PHY_REG_LIMIT))
                            else $fatal(1, "recovery supplied an invalid speculative mapping");
                        assert (recover_live_phy_i[
                                    recover_map_phy_i[
                                        arch*PHY_REG_WIDTH +: PHY_REG_WIDTH
                                    ]
                                ])
                            else $fatal(1, "recovery mapping was absent from the live physical set");
                    end
                end
            end

            if (alloc_valid_o) begin
                assert ((new_dst_phy_o != '0) &&
                        (new_dst_phy_o < PHY_REG_LIMIT))
                    else $fatal(1, "rename allocated invalid physical destination");
                assert (alloc_candidates[new_dst_phy_o])
                    else $fatal(1, "rename allocated a non-free physical destination");
            end

            for (int arch = 0; arch < 32; arch = arch + 1) begin
                assert ((rat_q[arch] < PHY_REG_LIMIT) &&
                        (rrat_q[arch] < PHY_REG_LIMIT))
                    else $fatal(1, "rename map contains out-of-range physical register");
                assert (!free_q[rat_q[arch]])
                    else $fatal(1, "active RAT mapping appears in free list");
                assert (!free_q[rrat_q[arch]])
                    else $fatal(1, "committed RAT mapping appears in free list");
                for (int other = arch + 1; other < 32; other = other + 1) begin
                    assert (rat_q[arch] != rat_q[other])
                        else $fatal(1, "two architectural registers share a RAT mapping");
                    assert (rrat_q[arch] != rrat_q[other])
                        else $fatal(1, "two architectural registers share an RRAT mapping");
                end
            end
        end
    end
`endif

endmodule
