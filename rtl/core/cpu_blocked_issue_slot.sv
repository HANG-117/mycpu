module cpu_blocked_issue_slot (
    input  logic                         clk_i,
    input  logic                         rst_i,
    input  logic                         flush_i,

    input  logic                         spill_i,
    input  cpu_id_pkg::id_ex_data_t      spill_data_i,
    input  cpu_id_pkg::id_ex_ctrl_t      spill_ctrl_i,
    input  logic                         consume_i,

    // The existing single MEM/WB completion is the wakeup broadcast.  Its
    // ROB generation tag, rather than architectural rd alone, prevents a
    // reused ROB slot or younger WAW writer from waking the wrong operand.
    input  logic                         wb_valid_i,
    input  cpu_rob_pkg::rob_tag_t        wb_tag_i,
    input  logic [31:0]                  wb_value_i,
    input  logic                         spill_rs1_tag_ready_i,
    input  logic [31:0]                  spill_rs1_tag_value_i,
    input  logic                         spill_rs2_tag_ready_i,
    input  logic [31:0]                  spill_rs2_tag_value_i,

    output logic                         valid_o,
    output logic                         ready_o,
    output cpu_id_pkg::id_ex_data_t      data_o,
    output cpu_id_pkg::id_ex_ctrl_t      ctrl_o
);

    logic rs1_wakeup;
    logic rs2_wakeup;

    assign rs1_wakeup = valid_o && wb_valid_i &&
        data_o.rs1_producer_valid && !data_o.rs1_ready &&
        (data_o.rs1_producer_tag == wb_tag_i);
    assign rs2_wakeup = valid_o && wb_valid_i &&
        data_o.rs2_producer_valid && !data_o.rs2_ready &&
        (data_o.rs2_producer_tag == wb_tag_i);

    assign ready_o = valid_o &&
        (!ctrl_o.uses_rs1 || !data_o.rs1_producer_valid ||
         data_o.rs1_ready || rs1_wakeup) &&
        (!ctrl_o.uses_rs2 || !data_o.rs2_producer_valid ||
         data_o.rs2_ready || rs2_wakeup);

    always_ff @(posedge clk_i) begin
        if (rst_i || flush_i) begin
            valid_o <= 1'b0;
            data_o  <= '0;
            ctrl_o  <= '0;
        end else begin
            if (spill_i) begin
                valid_o <= 1'b1;
                data_o  <= spill_data_i;
                ctrl_o  <= spill_ctrl_i;

                // A producer can complete on the same edge that its blocked
                // consumer moves out of ID/EX.  Fold that broadcast into the
                // captured token so the wakeup cannot be lost.
                if (spill_rs1_tag_ready_i &&
                    spill_data_i.rs1_producer_valid &&
                    !spill_data_i.rs1_ready) begin
                    data_o.rs1_val   <= spill_rs1_tag_value_i;
                    data_o.rs1_ready <= 1'b1;
                end else if (wb_valid_i &&
                    spill_data_i.rs1_producer_valid &&
                    !spill_data_i.rs1_ready &&
                    (spill_data_i.rs1_producer_tag == wb_tag_i)) begin
                    data_o.rs1_val   <= wb_value_i;
                    data_o.rs1_ready <= 1'b1;
                end
                if (spill_rs2_tag_ready_i &&
                    spill_data_i.rs2_producer_valid &&
                    !spill_data_i.rs2_ready) begin
                    data_o.rs2_val   <= spill_rs2_tag_value_i;
                    data_o.rs2_ready <= 1'b1;
                end else if (wb_valid_i &&
                    spill_data_i.rs2_producer_valid &&
                    !spill_data_i.rs2_ready &&
                    (spill_data_i.rs2_producer_tag == wb_tag_i)) begin
                    data_o.rs2_val   <= wb_value_i;
                    data_o.rs2_ready <= 1'b1;
                end
            end else begin
                if (consume_i)
                    valid_o <= 1'b0;

                if (rs1_wakeup) begin
                    data_o.rs1_val   <= wb_value_i;
                    data_o.rs1_ready <= 1'b1;
                end
                if (rs2_wakeup) begin
                    data_o.rs2_val   <= wb_value_i;
                    data_o.rs2_ready <= 1'b1;
                end
            end
        end
    end

`ifdef VERILATOR
    always_ff @(posedge clk_i) begin
        if (!rst_i) begin
            assert (!(spill_i && valid_o))
                else $fatal(1, "blocked issue slot overwritten while full");
            assert (!(consume_i && !valid_o))
                else $fatal(1, "blocked issue slot consumed while empty");
            if (consume_i)
                assert (ready_o)
                    else $fatal(1, "blocked issue slot consumed before ready");
        end
    end
`endif

endmodule
