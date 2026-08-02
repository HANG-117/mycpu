module cpu_verification_monitor (
    input logic                           clk_i,
    input logic                           rst_i,
    input cpu_retire_pkg::retire_bundle_t retire_i,

    input logic                           commit_valid_i,
    input logic                           mem_result_fire_i,
    input cpu_ex_pkg::ex_mem_data_t       ex_mem_data_i,
    input cpu_ex_pkg::ex_mem_ctrl_t       ex_mem_ctrl_i,
    input logic                           trap_flush_i,
    input logic                           lsu_stall_i,
    input logic                           mul_stall_i,
    input logic                           div_stall_i,
    input logic                           mem_mispredict_i,
    input logic                           fetch_group_accept_i,
    input logic                           fetch_lane1_accept_i,
    input logic                           fetch_backpressure_i,
    input logic                           fetch_correction_i,
    input logic                           pair_observe_i,
    input logic                           pair_raw_i,
    input logic                           pair_waw_i,
    input logic                           pair_control_i,
    input logic                           pair_serialized_i,
    input logic                           pair_dual_candidate_i,
    input logic                           issue_window_spill_i,
    input logic                           issue_window_bypass_i,
    input logic                           issue_window_blocked_issue_i,
    input logic                           issue_window_wait_i,
    input logic                           if_id_valid_i,
    input logic                           ex1_allowin_i,
    input logic                           raw_stall_id_ex_i,
    input logic                           raw_stall_id_ex_load_i,
    input logic                           raw_stall_id_ex_mul_i,
    input logic                           raw_stall_id_ex_div_i,
    input logic                           raw_stall_id_ex_csr_i,
    input logic                           raw_stall_id_ex_other_i,
    input logic                           raw_stall_ex1_ex2_load_i,

    input logic                           dcache_load_hit_i,
    input logic                           dcache_load_miss_i,
    input logic                           dcache_store_hit_i,
    input logic                           dcache_store_miss_i,
    input logic                           dcache_refill_wait_i,
    input logic                           early_probe_candidate_i,
    input logic                           early_probe_blocked_i,
    input logic                           early_probe_hit_i,

    input logic                           trap_kill_younger_i,
    input logic                           dram_req_valid_i,
    input logic                           dram_req_write_i,
    input logic                           perip_wen_i,
    input logic                           store_commit_valid_i
);

`ifdef ENABLE_DIFFTEST
    import "DPI-C" function void difftest_commit_cycle(
        input byte lane0_valid, input int lane0_pc, input int lane0_inst,
        input byte lane0_wen, input byte lane0_waddr, input int lane0_wdata,
        input byte lane0_trap,
        input byte lane1_valid, input int lane1_pc, input int lane1_inst,
        input byte lane1_wen, input byte lane1_waddr, input int lane1_wdata,
        input byte lane1_trap
    );
    import "DPI-C" function void branch_stat_step(
        input int pc, input int inst, input byte is_jump,
        input byte actual_taken, input byte mispredict
    );
    import "DPI-C" function void stall_stat_step(
        input byte raw_stall, input byte load_wait_stall,
        input byte mul_wait_stall, input byte div_wait_stall,
        input byte branch_flush, input byte trap_flush, input byte committed,
        input byte raw_id_ex, input byte raw_id_ex_load,
        input byte raw_id_ex_mul, input byte raw_id_ex_div,
        input byte raw_id_ex_csr, input byte raw_id_ex_forwardable,
        input byte raw_ex1_ex2_load
    );
    import "DPI-C" function void load_potential_stat_step(
        input byte load_event, input byte dram_load, input byte mmio_load,
        input byte consecutive_load, input byte repeat_addr,
        input byte stride4, input byte stride8, input byte stride16,
        input byte same_stride, input byte store_same_prev_load_word
    );
    import "DPI-C" function void dcache_stat_step(
        input byte load_hit, input byte load_miss, input byte store_hit,
        input byte store_miss, input byte refill_wait, input byte mmio_bypass,
        input byte early_candidate, input byte early_blocked,
        input byte early_hit
    );
    import "DPI-C" function void fetch_stat_step(
        input byte group_accept, input byte lane1_accept,
        input byte backpressure, input byte correction
    );
    import "DPI-C" function void pair_decode_stat_step(
        input byte pair_observe, input byte raw, input byte waw,
        input byte control, input byte serialized, input byte dual_candidate
    );
    import "DPI-C" function void issue_window_stat_step(
        input byte spill, input byte bypass_issue,
        input byte blocked_issue, input byte blocked_wait
    );

    wire stat_load_wait_stall = !trap_flush_i && lsu_stall_i;
    wire stat_mul_wait_stall  = !trap_flush_i && !lsu_stall_i && mul_stall_i;
    wire stat_div_wait_stall  = !trap_flush_i && !lsu_stall_i &&
                                !mul_stall_i && div_stall_i;
    wire stat_branch_flush    = !trap_flush_i && !lsu_stall_i &&
                                !mul_stall_i && !div_stall_i &&
                                mem_mispredict_i;
    wire stat_no_global_stall = !trap_flush_i && !lsu_stall_i &&
                                !mul_stall_i && !div_stall_i &&
                                !mem_mispredict_i;
    wire stat_raw_stall       = stat_no_global_stall && if_id_valid_i &&
                                ex1_allowin_i && raw_stall_id_ex_i;

    logic        stat_prev_load_valid;
    logic [31:0] stat_prev_load_addr;
    logic        stat_prev_stride_valid;
    logic [31:0] stat_prev_stride;
    logic        stat_prev_mem_was_load;

    wire stat_mem_event = mem_result_fire_i &&
                          (ex_mem_ctrl_i.load || ex_mem_ctrl_i.store) &&
                          !ex_mem_ctrl_i.exc_valid && !trap_flush_i;
    wire stat_load_event  = stat_mem_event && ex_mem_ctrl_i.load;
    wire stat_store_event = stat_mem_event && ex_mem_ctrl_i.store;
    wire [31:0] stat_mem_addr = ex_mem_data_i.lsu_addr & 32'hffff_fffc;
    wire [31:0] stat_load_stride = stat_mem_addr - stat_prev_load_addr;
    wire stat_load_dram = (stat_mem_addr >= 32'h8010_0000) &&
                          (stat_mem_addr <  32'h8014_0000);
    wire stat_load_mmio = (stat_mem_addr[31:12] == 20'h80200);
    wire stat_repeat_addr = stat_prev_load_valid &&
                            (stat_mem_addr == stat_prev_load_addr);
    wire stat_stride4  = stat_prev_load_valid && (stat_load_stride == 32'd4);
    wire stat_stride8  = stat_prev_load_valid && (stat_load_stride == 32'd8);
    wire stat_stride16 = stat_prev_load_valid && (stat_load_stride == 32'd16);
    wire stat_same_stride = stat_prev_load_valid &&
                            stat_prev_stride_valid &&
                            (stat_load_stride == stat_prev_stride);
    wire stat_store_same_prev_load_word =
        stat_store_event && stat_prev_load_valid &&
        (stat_mem_addr == stat_prev_load_addr);

    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            stat_prev_load_valid   <= 1'b0;
            stat_prev_load_addr    <= 32'd0;
            stat_prev_stride_valid <= 1'b0;
            stat_prev_stride       <= 32'd0;
            stat_prev_mem_was_load <= 1'b0;
        end else begin
            if (stat_load_event) begin
                load_potential_stat_step(
                    8'd1, {7'b0, stat_load_dram}, {7'b0, stat_load_mmio},
                    {7'b0, stat_prev_mem_was_load}, {7'b0, stat_repeat_addr},
                    {7'b0, stat_stride4}, {7'b0, stat_stride8},
                    {7'b0, stat_stride16}, {7'b0, stat_same_stride}, 8'd0
                );
                stat_prev_stride_valid <= stat_prev_load_valid;
                stat_prev_stride       <= stat_load_stride;
                stat_prev_load_valid   <= 1'b1;
                stat_prev_load_addr    <= stat_mem_addr;
            end
            if (stat_store_same_prev_load_word)
                load_potential_stat_step(
                    8'd0, 8'd0, 8'd0, 8'd0, 8'd0,
                    8'd0, 8'd0, 8'd0, 8'd0, 8'd1
                );
            if (stat_mem_event)
                stat_prev_mem_was_load <= stat_load_event;
        end
    end

    always_ff @(posedge clk_i) begin
        if (!rst_i) begin
            assert (!(trap_kill_younger_i &&
                      ((dram_req_valid_i && dram_req_write_i) || perip_wen_i) &&
                      !store_commit_valid_i))
                else $fatal(1, "Younger memory side effect escaped WB trap kill");
            assert (!(((dram_req_valid_i && dram_req_write_i) || perip_wen_i) &&
                      !store_commit_valid_i))
                else $fatal(1, "Store side effect escaped accepted ROB-head commit");

            stall_stat_step(
                {7'b0, stat_raw_stall}, {7'b0, stat_load_wait_stall},
                {7'b0, stat_mul_wait_stall}, {7'b0, stat_div_wait_stall},
                {7'b0, stat_branch_flush}, {7'b0, trap_flush_i},
                {7'b0, commit_valid_i},
                {7'b0, stat_raw_stall && raw_stall_id_ex_i},
                {7'b0, stat_raw_stall && raw_stall_id_ex_load_i},
                {7'b0, stat_raw_stall && raw_stall_id_ex_mul_i},
                {7'b0, stat_raw_stall && raw_stall_id_ex_div_i},
                {7'b0, stat_raw_stall && raw_stall_id_ex_csr_i},
                {7'b0, stat_no_global_stall && raw_stall_id_ex_other_i},
                {7'b0, stat_raw_stall && raw_stall_ex1_ex2_load_i}
            );
            dcache_stat_step(
                {7'b0, dcache_load_hit_i}, {7'b0, dcache_load_miss_i},
                {7'b0, dcache_store_hit_i}, {7'b0, dcache_store_miss_i},
                {7'b0, dcache_refill_wait_i},
                {7'b0, stat_mem_event && stat_load_mmio},
                {7'b0, early_probe_candidate_i && ex1_allowin_i},
                {7'b0, early_probe_blocked_i && ex1_allowin_i},
                {7'b0, early_probe_candidate_i && ex1_allowin_i &&
                        early_probe_hit_i}
            );
            fetch_stat_step(
                {7'b0, fetch_group_accept_i},
                {7'b0, fetch_lane1_accept_i},
                {7'b0, fetch_backpressure_i},
                {7'b0, fetch_correction_i}
            );
            pair_decode_stat_step(
                {7'b0, pair_observe_i},
                {7'b0, pair_observe_i && pair_raw_i},
                {7'b0, pair_observe_i && pair_waw_i},
                {7'b0, pair_observe_i && pair_control_i},
                {7'b0, pair_observe_i && pair_serialized_i},
                {7'b0, pair_observe_i && pair_dual_candidate_i}
            );
            issue_window_stat_step(
                {7'b0, issue_window_spill_i},
                {7'b0, issue_window_bypass_i},
                {7'b0, issue_window_blocked_issue_i},
                {7'b0, issue_window_wait_i}
            );
        end
    end

    always_ff @(posedge clk_i) begin
        if (mem_result_fire_i &&
            (ex_mem_ctrl_i.branch || ex_mem_ctrl_i.jump) && !trap_flush_i)
            branch_stat_step(
                ex_mem_data_i.pc, ex_mem_data_i.instr,
                {7'b0, ex_mem_ctrl_i.jump},
                {7'b0, ex_mem_data_i.actual_taken},
                {7'b0, ex_mem_data_i.mispredict}
            );
    end

    always_ff @(posedge clk_i) begin
        if (!rst_i)
            difftest_commit_cycle(
                {7'b0, retire_i.lane0.valid}, retire_i.lane0.pc,
                retire_i.lane0.instr, {7'b0, retire_i.lane0.rd_wen},
                {3'b0, retire_i.lane0.rd}, retire_i.lane0.rd_wdata,
                {7'b0, retire_i.lane0.trap},
                {7'b0, retire_i.lane1.valid}, retire_i.lane1.pc,
                retire_i.lane1.instr, {7'b0, retire_i.lane1.rd_wen},
                {3'b0, retire_i.lane1.rd}, retire_i.lane1.rd_wdata,
                {7'b0, retire_i.lane1.trap}
            );
    end
`endif

endmodule
