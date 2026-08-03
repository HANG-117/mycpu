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

    // Only ROB-accepted physical writeback may wake queue operands.
    input  logic                         wb_valid_i,
    input  cpu_rob_pkg::phy_reg_t        wb_phy_i,
    input  logic [31:0]                  wb_value_i,

    output logic                         issue_valid_o,
    input  logic                         issue_ready_i,
    output cpu_id_pkg::id_ex_data_t      issue_data_o,
    output cpu_id_pkg::id_ex_ctrl_t      issue_ctrl_o,

    output logic [$clog2(DEPTH+1)-1:0]   count_o,
    output logic [$clog2((DEPTH > 1) ? DEPTH : 2)-1:0] selected_index_o
);

    import cpu_id_pkg::*;
    import cpu_rob_pkg::*;

    localparam int COUNT_WIDTH = $clog2(DEPTH + 1);
    localparam int INDEX_WIDTH = $clog2((DEPTH > 1) ? DEPTH : 2);

    id_ex_data_t data_q [0:DEPTH-1];
    id_ex_data_t data_d [0:DEPTH-1];
    id_ex_data_t data_wakeup [0:DEPTH-1];
    id_ex_ctrl_t ctrl_q [0:DEPTH-1];
    id_ex_ctrl_t ctrl_d [0:DEPTH-1];
    logic [COUNT_WIDTH-1:0] count_q;
    logic [COUNT_WIDTH-1:0] count_d;
    logic [INDEX_WIDTH-1:0] selected_index;
    logic                   selected_valid;
    logic                   issue_fire;
    logic                   enqueue_fire;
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

    always_comb begin
        for (int entry = 0; entry < DEPTH; entry = entry + 1) begin
            data_wakeup[entry] = data_q[entry];
            if (wb_valid_i && (wb_phy_i != '0)) begin
                if (ctrl_q[entry].uses_rs1 &&
                    !data_q[entry].rs1_ready &&
                    (data_q[entry].rs1_phy == wb_phy_i)) begin
                    data_wakeup[entry].rs1_val = wb_value_i;
                    data_wakeup[entry].rs1_ready = 1'b1;
                end
                if (ctrl_q[entry].uses_rs2 &&
                    !data_q[entry].rs2_ready &&
                    (data_q[entry].rs2_phy == wb_phy_i)) begin
                    data_wakeup[entry].rs2_val = wb_value_i;
                    data_wakeup[entry].rs2_ready = 1'b1;
                end
            end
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

        issue_valid_o = selected_valid && !flush_i;
        issue_data_o = selected_valid ? data_wakeup[selected_index] : '0;
        issue_ctrl_o = selected_valid ? ctrl_q[selected_index] : '0;
        selected_index_o = selected_index;
        issue_fire = issue_valid_o && issue_ready_i;

        enqueue_ready_o = !flush_i &&
                          ((count_q < COUNT_WIDTH'(DEPTH)) || issue_fire);
        enqueue_fire = enqueue_valid_i && enqueue_ready_o;
    end

    always_comb begin
        count_d = count_q;
        for (int entry = 0; entry < DEPTH; entry = entry + 1) begin
            data_d[entry] = data_wakeup[entry];
            ctrl_d[entry] = ctrl_q[entry];
        end

        if (issue_fire) begin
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

        if (enqueue_fire) begin
            data_d[INDEX_WIDTH'(count_d)] = enqueue_data_i;
            ctrl_d[INDEX_WIDTH'(count_d)] = enqueue_ctrl_i;
            if (wb_valid_i && (wb_phy_i != '0)) begin
                if (enqueue_ctrl_i.uses_rs1 &&
                    !enqueue_data_i.rs1_ready &&
                    (enqueue_data_i.rs1_phy == wb_phy_i)) begin
                    data_d[INDEX_WIDTH'(count_d)].rs1_val = wb_value_i;
                    data_d[INDEX_WIDTH'(count_d)].rs1_ready = 1'b1;
                end
                if (enqueue_ctrl_i.uses_rs2 &&
                    !enqueue_data_i.rs2_ready &&
                    (enqueue_data_i.rs2_phy == wb_phy_i)) begin
                    data_d[INDEX_WIDTH'(count_d)].rs2_val = wb_value_i;
                    data_d[INDEX_WIDTH'(count_d)].rs2_ready = 1'b1;
                end
            end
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
                assert (selected_valid &&
                        entry_ready(data_wakeup[selected_index],
                                    ctrl_q[selected_index]))
                    else $fatal(1, "issue queue selected a non-ready entry");
                if (selected_index != '0)
                    assert (younger_bypass_safe(ctrl_q[selected_index]))
                        else $fatal(1, "unsafe younger token bypassed queue head");
            end
            if (enqueue_fire)
                assert (count_d <= COUNT_WIDTH'(DEPTH))
                    else $fatal(1, "issue queue accepted enqueue while full");
        end
    end
`endif

endmodule
