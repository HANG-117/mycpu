module cpu_physical_regfile #(
    parameter int PHY_REG_NUM = cpu_rob_pkg::PHY_REG_NUM
) (
    input  logic                              clk_i,
    input  logic                              rst_i,
    input  logic                              flush_to_commit_i,

    input  logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] read1_phy_i,
    input  logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] read2_phy_i,
    output logic [31:0]                       read1_value_o,
    output logic [31:0]                       read2_value_o,
    output logic                              read1_ready_o,
    output logic                              read2_ready_o,

    input  logic                              alloc_valid_i,
    input  logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] alloc_phy_i,

    input  logic                              wb_valid_i,
    input  logic [cpu_rob_pkg::PHY_REG_WIDTH-1:0] wb_phy_i,
    input  logic [31:0]                       wb_value_i,

    output logic [PHY_REG_NUM-1:0]            ready_bitmap_o
);

    import cpu_rob_pkg::*;

    typedef logic [PHY_REG_WIDTH-1:0] phy_reg_t;
    localparam phy_reg_t PHY_REG_LIMIT = phy_reg_t'(PHY_REG_NUM);

    logic [31:0] values_q [0:PHY_REG_NUM-1];
    logic [PHY_REG_NUM-1:0] ready_q;
    logic wb_valid_range;
    logic alloc_valid_range;
    logic reset_seen_q;

    assign wb_valid_range = wb_valid_i && (wb_phy_i != '0) &&
                            (wb_phy_i < PHY_REG_LIMIT);
    assign alloc_valid_range = alloc_valid_i && (alloc_phy_i != '0) &&
                               (alloc_phy_i < PHY_REG_LIMIT);
    assign ready_bitmap_o = ready_q;

    always_comb begin
        read1_value_o = '0;
        read1_ready_o = 1'b0;
        if (read1_phy_i == '0) begin
            read1_ready_o = 1'b1;
        end else if (read1_phy_i < PHY_REG_LIMIT) begin
            read1_value_o = values_q[read1_phy_i];
            read1_ready_o = ready_q[read1_phy_i];
        end

        read2_value_o = '0;
        read2_ready_o = 1'b0;
        if (read2_phy_i == '0) begin
            read2_ready_o = 1'b1;
        end else if (read2_phy_i < PHY_REG_LIMIT) begin
            read2_value_o = values_q[read2_phy_i];
            read2_ready_o = ready_q[read2_phy_i];
        end

        // Exact physical-tag writeback is visible to source reads entering the
        // IQ. A newly allocated free tag cannot be a current RAT source, while
        // the sequential ready bit still gives allocation priority over a
        // stale same-tag writeback.
        if (wb_valid_range) begin
            if (read1_phy_i == wb_phy_i) begin
                read1_value_o = wb_value_i;
                read1_ready_o = 1'b1;
            end
            if (read2_phy_i == wb_phy_i) begin
                read2_value_o = wb_value_i;
                read2_ready_o = 1'b1;
            end
        end
    end

    always_ff @(posedge clk_i) begin
        if (rst_i)
            reset_seen_q <= 1'b1;
        if (rst_i) begin
            for (int phy = 0; phy < PHY_REG_NUM; phy = phy + 1)
                values_q[phy] <= '0;
            ready_q <= '1;
        end else begin
            if (wb_valid_range) begin
                values_q[wb_phy_i] <= wb_value_i;
                ready_q[wb_phy_i] <= 1'b1;
            end

            // After a full flush only committed mappings remain live; they
            // must already have completed before retirement. Free registers
            // being marked ready is harmless because allocation clears ready.
            if (flush_to_commit_i)
                ready_q <= '1;

            // Allocation has priority over a stale same-tag writeback on the
            // same edge.
            if (alloc_valid_range)
                ready_q[alloc_phy_i] <= 1'b0;

            values_q[0] <= '0;
            ready_q[0] <= 1'b1;
        end
    end

`ifdef VERILATOR
    always_ff @(posedge clk_i) begin
        if (!rst_i && reset_seen_q) begin
            assert (ready_q[0] && (values_q[0] == 32'd0))
                else $fatal(1, "physical register zero changed");
            assert (!(flush_to_commit_i && alloc_valid_i))
                else $fatal(1, "physical destination allocated during recovery");
            if (alloc_valid_i)
                assert (alloc_valid_range)
                    else $fatal(1, "invalid physical register allocation");
            if (wb_valid_i)
                assert (wb_valid_range)
                    else $fatal(1, "invalid physical register writeback");
        end
    end
`endif

endmodule
