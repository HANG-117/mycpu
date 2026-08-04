module cpu_issue_queue #(
    parameter int DEPTH = 4
) (
    input  logic                         clk_i,
    input  logic                         rst_i,
    input  logic                         flush_i,

    input  logic                         enqueue_valid_i,
    output logic                         enqueue_ready_o,
    input  cpu_id_pkg::id_ex_data_t      enqueue_data_i,
    input  cpu_id_pkg::id_ex_ctrl_t      enqueue_ctrl_i,

    // Execution and MEM broadcasts wake operands early; the ROB-accepted
    // writeback remains the authoritative fallback and PRF update event.
    input  logic                         fast_wb_valid_i,
    input  cpu_rob_pkg::phy_reg_t        fast_wb_phy_i,
    input  logic [31:0]                  fast_wb_value_i,
    input  logic                         mem_wb_valid_i,
    input  cpu_rob_pkg::phy_reg_t        mem_wb_phy_i,
    input  logic [31:0]                  mem_wb_value_i,
    input  logic                         wb_valid_i,
    input  cpu_rob_pkg::phy_reg_t        wb_phy_i,
    input  logic [31:0]                  wb_value_i,

    output logic                         issue_valid_o,
    input  logic                         issue_ready_i,
    output cpu_id_pkg::id_ex_data_t      issue_data_o,
    output cpu_id_pkg::id_ex_ctrl_t      issue_ctrl_o,

    output logic [$clog2(DEPTH+1)-1:0]   count_o,
    output logic [$clog2((DEPTH > 1) ? DEPTH : 2)-1:0] selected_index_o,
    output logic                         issue_from_enqueue_o
);

    import cpu_id_pkg::*;
    import cpu_rob_pkg::*;

    localparam int COUNT_WIDTH = $clog2(DEPTH + 1);
    localparam int INDEX_WIDTH = $clog2((DEPTH > 1) ? DEPTH : 2);

    id_ex_data_t data_q [0:DEPTH-1];
    id_ex_data_t data_d [0:DEPTH-1];
    id_ex_data_t data_wakeup [0:DEPTH-1];
    id_ex_data_t enqueue_data_wakeup;
    id_ex_ctrl_t ctrl_q [0:DEPTH-1];
    id_ex_ctrl_t ctrl_d [0:DEPTH-1];
    logic [COUNT_WIDTH-1:0] count_q;
    logic [COUNT_WIDTH-1:0] count_d;
    logic [INDEX_WIDTH-1:0] selected_index;
    logic                   selected_valid;
    logic                   issue_fire;
    logic                   enqueue_fire;
    logic                   incoming_issue_candidate;
    logic                   incoming_issue_fire;
    logic                   reset_seen_q;

    function automatic logic entry_ready(
        input id_ex_data_t data,
        input id_ex_ctrl_t ctrl
    );
        entry_ready = (!ctrl.uses_rs1 || data.rs1_ready) &&
                      (!ctrl.uses_rs2 || data.rs2_ready);
    endfunction

    // Before an LSQ and ordered execution classes exist, only a side-effect-
    // free integer token may bypass an older blocked queue entry.  The queue
    // head itself may issue any class once ready.
    function automatic logic younger_bypass_safe(input id_ex_ctrl_t ctrl);
        younger_bypass_safe = ctrl.exec &&
            !ctrl.load && !ctrl.store && !ctrl.branch && !ctrl.jump &&
            !ctrl.mul && !ctrl.div && !ctrl.csr &&
            !ctrl.sys_ecall && !ctrl.sys_ebreak && !ctrl.sys_mret &&
            !ctrl.sys_wfi && !ctrl.exc_valid;
    endfunction

    function automatic id_ex_data_t apply_wakeup(
        input id_ex_data_t data,
        input id_ex_ctrl_t ctrl,
        input logic wake_valid,
        input phy_reg_t wake_phy,
        input logic [31:0] wake_value
    );
        id_ex_data_t updated;
        begin
            updated = data;
            if (wake_valid && (wake_phy != '0)) begin
                if (ctrl.uses_rs1 && !updated.rs1_ready &&
                    (updated.rs1_phy == wake_phy)) begin
                    updated.rs1_val = wake_value;
                    updated.rs1_ready = 1'b1;
                end
                if (ctrl.uses_rs2 && !updated.rs2_ready &&
                    (updated.rs2_phy == wake_phy)) begin
                    updated.rs2_val = wake_value;
                    updated.rs2_ready = 1'b1;
                end
            end
            apply_wakeup = updated;
        end
    endfunction

    always_comb begin
        enqueue_data_wakeup = apply_wakeup(
            enqueue_data_i, enqueue_ctrl_i,
            fast_wb_valid_i, fast_wb_phy_i, fast_wb_value_i);
        enqueue_data_wakeup = apply_wakeup(
            enqueue_data_wakeup, enqueue_ctrl_i,
            mem_wb_valid_i, mem_wb_phy_i, mem_wb_value_i);
        enqueue_data_wakeup = apply_wakeup(
            enqueue_data_wakeup, enqueue_ctrl_i,
            wb_valid_i, wb_phy_i, wb_value_i);

        for (int entry = 0; entry < DEPTH; entry = entry + 1) begin
            data_wakeup[entry] = apply_wakeup(
                data_q[entry], ctrl_q[entry],
                fast_wb_valid_i, fast_wb_phy_i, fast_wb_value_i);
            data_wakeup[entry] = apply_wakeup(
                data_wakeup[entry], ctrl_q[entry],
                mem_wb_valid_i, mem_wb_phy_i, mem_wb_value_i);
            data_wakeup[entry] = apply_wakeup(
                data_wakeup[entry], ctrl_q[entry],
                wb_valid_i, wb_phy_i, wb_value_i);
        end
    end

    always_comb begin
        selected_valid = 1'b0;
        selected_index = '0;
        for (int entry = 0; entry < DEPTH; entry = entry + 1) begin
            if (!selected_valid && (entry < count_q) &&
                entry_ready(data_wakeup[entry], ctrl_q[entry]) &&
                ((entry == 0) || younger_bypass_safe(ctrl_q[entry]))) begin
                selected_valid = 1'b1;
                selected_index = INDEX_WIDTH'(entry);
            end
        end

        // A direct-path token is eligible only while the queue has storage for
        // it. A full blocked queue must not execute an unaccepted input.
        incoming_issue_candidate = enqueue_valid_i && !selected_valid &&
            (count_q < COUNT_WIDTH'(DEPTH)) &&
            entry_ready(enqueue_data_wakeup, enqueue_ctrl_i) &&
            ((count_q == '0) || younger_bypass_safe(enqueue_ctrl_i));
        issue_from_enqueue_o = incoming_issue_candidate && !flush_i;
        issue_valid_o = (selected_valid || incoming_issue_candidate) && !flush_i;
        issue_data_o = selected_valid ? data_wakeup[selected_index] :
                       (incoming_issue_candidate ? enqueue_data_wakeup : '0);
        issue_ctrl_o = selected_valid ? ctrl_q[selected_index] :
                       (incoming_issue_candidate ? enqueue_ctrl_i : '0);
        selected_index_o = selected_index;
    end

    // Keep output valid/data independent of downstream ready. Apart from being
    // standard ready/valid protocol, this prevents the EX1 operand-resolution
    // path from returning through the scheduler selection cone.
    assign issue_fire = issue_valid_o && issue_ready_i;
    assign incoming_issue_fire = issue_from_enqueue_o && issue_ready_i;
    assign enqueue_ready_o = !flush_i &&
        ((count_q < COUNT_WIDTH'(DEPTH)) ||
         (selected_valid && issue_fire));
    assign enqueue_fire = enqueue_valid_i && enqueue_ready_o;

    always_comb begin
        count_d = count_q;
        for (int entry = 0; entry < DEPTH; entry = entry + 1) begin
            data_d[entry] = data_wakeup[entry];
            ctrl_d[entry] = ctrl_q[entry];
        end

        if (issue_fire && selected_valid) begin
            for (int entry = 0; entry < DEPTH-1; entry = entry + 1) begin
                if ((entry >= selected_index) &&
                    (entry < (int'(count_q) - 1))) begin
                    data_d[entry] = data_wakeup[entry+1];
                    ctrl_d[entry] = ctrl_q[entry+1];
                end
            end
            data_d[INDEX_WIDTH'(count_q-COUNT_WIDTH'(1))] = '0;
            ctrl_d[INDEX_WIDTH'(count_q-COUNT_WIDTH'(1))] = '0;
            count_d = count_q - COUNT_WIDTH'(1);
        end

        if (enqueue_fire && !incoming_issue_fire) begin
            data_d[INDEX_WIDTH'(count_d)] = enqueue_data_wakeup;
            ctrl_d[INDEX_WIDTH'(count_d)] = enqueue_ctrl_i;
            count_d = count_d + COUNT_WIDTH'(1);
        end
    end

    assign count_o = count_q;

    always_ff @(posedge clk_i) begin
        if (rst_i)
            reset_seen_q <= 1'b1;
        if (rst_i || flush_i) begin
            count_q <= '0;
            for (int entry = 0; entry < DEPTH; entry = entry + 1) begin
                data_q[entry] <= '0;
                ctrl_q[entry] <= '0;
            end
        end else begin
            count_q <= count_d;
            for (int entry = 0; entry < DEPTH; entry = entry + 1) begin
                data_q[entry] <= data_d[entry];
                ctrl_q[entry] <= ctrl_d[entry];
            end
        end
    end

`ifdef VERILATOR
    always_ff @(posedge clk_i) begin
        if (!rst_i && reset_seen_q) begin
            assert (count_q <= COUNT_WIDTH'(DEPTH))
                else $fatal(1, "issue queue occupancy exceeded depth");
            if (issue_fire) begin
                assert ((selected_valid &&
                         entry_ready(data_wakeup[selected_index],
                                     ctrl_q[selected_index])) ||
                        (incoming_issue_fire &&
                         entry_ready(enqueue_data_wakeup, enqueue_ctrl_i)))
                    else $fatal(1, "issue queue selected a non-ready entry");
                if (selected_valid && (selected_index != '0))
                    assert (younger_bypass_safe(ctrl_q[selected_index]))
                        else $fatal(1, "unsafe younger token bypassed queue head");
                if (incoming_issue_fire && (count_q != '0))
                    assert (younger_bypass_safe(enqueue_ctrl_i))
                        else $fatal(1, "unsafe incoming token bypassed queue entries");
            end
            if (enqueue_fire)
                assert (count_d <= COUNT_WIDTH'(DEPTH))
                    else $fatal(1, "issue queue accepted enqueue while full");
            if (fast_wb_valid_i)
                assert (fast_wb_phy_i != '0)
                    else $fatal(1, "EX2 wakeup targeted physical zero");
            if (mem_wb_valid_i)
                assert (mem_wb_phy_i != '0)
                    else $fatal(1, "MEM wakeup targeted physical zero");
        end
    end
`endif

endmodule
