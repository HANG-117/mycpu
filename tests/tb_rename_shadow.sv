`timescale 1ns/1ps

module tb_rename_shadow;
    import cpu_rob_pkg::*;

    typedef logic [PHY_REG_WIDTH-1:0] phy_reg_t;
    typedef logic [4:0]               arch_reg_t;
    localparam phy_reg_t PHY_REG_LIMIT = phy_reg_t'(PHY_REG_NUM);

    logic clk;
    logic rst;
    logic [4:0] src1_arch;
    logic [4:0] src2_arch;
    logic [4:0] dst_arch;
    phy_reg_t src1_phy;
    phy_reg_t src2_phy;
    phy_reg_t old_dst_phy;
    logic rename_valid;
    logic rename_rd_wen;
    logic rename_ready;
    logic rename_fire;
    logic alloc_valid;
    phy_reg_t new_dst_phy;
    logic commit_valid;
    logic commit_rd_wen;
    logic [4:0] commit_arch;
    phy_reg_t commit_new_phy;
    phy_reg_t commit_old_phy;
    logic flush_to_commit;
    logic [4:0] debug_arch;
    phy_reg_t debug_rat_phy;
    phy_reg_t debug_rrat_phy;
    logic [PHY_REG_NUM-1:0] free_bitmap;
    logic [$clog2(PHY_REG_NUM+1)-1:0] free_count;

    logic [31:0] read1_value;
    logic [31:0] read2_value;
    logic read1_ready;
    logic read2_ready;
    logic wb_valid;
    phy_reg_t wb_phy;
    logic [31:0] wb_value;
    logic [PHY_REG_NUM-1:0] ready_bitmap;

    phy_reg_t first_new;
    phy_reg_t first_old;
    phy_reg_t second_new;
    phy_reg_t second_old;
    integer k;

    cpu_rename_state u_rename (
        .clk_i(clk),
        .rst_i(rst),
        .src1_arch_i(src1_arch),
        .src2_arch_i(src2_arch),
        .dst_arch_i(dst_arch),
        .src1_phy_o(src1_phy),
        .src2_phy_o(src2_phy),
        .old_dst_phy_o(old_dst_phy),
        .rename_valid_i(rename_valid),
        .rename_rd_wen_i(rename_rd_wen),
        .rename_ready_o(rename_ready),
        .rename_fire_o(rename_fire),
        .alloc_valid_o(alloc_valid),
        .new_dst_phy_o(new_dst_phy),
        .commit_valid_i(commit_valid),
        .commit_rd_wen_i(commit_rd_wen),
        .commit_arch_i(commit_arch),
        .commit_new_phy_i(commit_new_phy),
        .commit_old_phy_i(commit_old_phy),
        .flush_to_commit_i(flush_to_commit),
        .debug_arch_i(debug_arch),
        .debug_rat_phy_o(debug_rat_phy),
        .debug_rrat_phy_o(debug_rrat_phy),
        .free_bitmap_o(free_bitmap),
        .free_count_o(free_count)
    );

    cpu_physical_regfile u_prf (
        .clk_i(clk),
        .rst_i(rst),
        .flush_to_commit_i(flush_to_commit),
        .read1_phy_i(src1_phy),
        .read2_phy_i(src2_phy),
        .read1_value_o(read1_value),
        .read2_value_o(read2_value),
        .read1_ready_o(read1_ready),
        .read2_ready_o(read2_ready),
        .alloc_valid_i(alloc_valid),
        .alloc_phy_i(new_dst_phy),
        .wb_valid_i(wb_valid),
        .wb_phy_i(wb_phy),
        .wb_value_i(wb_value),
        .ready_bitmap_o(ready_bitmap)
    );

    always #5 clk = ~clk;

    task automatic tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task automatic check_condition(input logic condition, input string message);
        if (!condition)
            $fatal(1, "rename-shadow test failed: %s", message);
    endtask

    task automatic clear_controls;
        begin
            rename_valid = 1'b0;
            rename_rd_wen = 1'b0;
            commit_valid = 1'b0;
            commit_rd_wen = 1'b0;
            commit_arch = '0;
            commit_new_phy = '0;
            commit_old_phy = '0;
            flush_to_commit = 1'b0;
            wb_valid = 1'b0;
            wb_phy = '0;
            wb_value = '0;
        end
    endtask

    task automatic begin_dest_rename(input logic [4:0] rd);
        begin
            dst_arch = rd;
            rename_rd_wen = 1'b1;
            rename_valid = 1'b1;
            #1;
            check_condition(rename_ready && rename_fire && alloc_valid,
                            "destination rename did not fire");
            check_condition(new_dst_phy != '0 && new_dst_phy < PHY_REG_LIMIT,
                            "destination rename returned invalid physical register");
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        src1_arch = 5'd0;
        src2_arch = 5'd0;
        dst_arch = 5'd0;
        debug_arch = 5'd0;
        clear_controls();

        repeat (2) tick();
        rst = 1'b0;
        tick();

        // Reset maps architectural xN to physical pN and leaves p32-p47 free.
        src1_arch = 5'd5;
        src2_arch = 5'd0;
        dst_arch = 5'd5;
        debug_arch = 5'd5;
        #1;
        check_condition(src1_phy == phy_reg_t'(5) && src2_phy == '0,
                        "reset source mappings are incorrect");
        check_condition(old_dst_phy == phy_reg_t'(5) &&
                        debug_rat_phy == phy_reg_t'(5) &&
                        debug_rrat_phy == phy_reg_t'(5),
                        "reset destination mappings are incorrect");
        check_condition(free_count == 16 && !free_bitmap[0] &&
                        free_bitmap[32] && free_bitmap[47],
                        "reset free-list state is incorrect");
        check_condition(read2_ready && read2_value == 32'd0,
                        "physical zero register is not hard-wired ready/zero");

        // A no-destination uop and a write to x0 never consume a physical reg.
        rename_valid = 1'b1;
        rename_rd_wen = 1'b0;
        #1;
        check_condition(rename_ready && rename_fire && !alloc_valid,
                        "no-destination uop did not pass rename");
        tick();
        rename_valid = 1'b0;
        check_condition(free_count == 16, "no-destination uop consumed free entry");

        dst_arch = 5'd0;
        rename_valid = 1'b1;
        rename_rd_wen = 1'b1;
        #1;
        check_condition(rename_ready && rename_fire && !alloc_valid &&
                        new_dst_phy == '0,
                        "x0 write allocated a physical register");
        tick();
        rename_valid = 1'b0;
        rename_rd_wen = 1'b0;
        check_condition(free_count == 16, "x0 write changed free-list count");

        // First x5 writer allocates p32; PRF marks it not-ready.
        begin_dest_rename(5'd5);
        first_new = new_dst_phy;
        first_old = old_dst_phy;
        check_condition(first_new == phy_reg_t'(32) &&
                        first_old == phy_reg_t'(5),
                        "first allocation did not select p32/p5");
        tick();
        rename_valid = 1'b0;
        rename_rd_wen = 1'b0;
        src1_arch = 5'd5;
        debug_arch = 5'd5;
        #1;
        check_condition(src1_phy == first_new && debug_rat_phy == first_new &&
                        debug_rrat_phy == first_old && free_count == 15,
                        "first speculative mapping was not installed");
        check_condition(!read1_ready && !ready_bitmap[first_new],
                        "new physical destination was not marked busy");

        // Writeback bypass is visible immediately and remains after the edge.
        wb_valid = 1'b1;
        wb_phy = first_new;
        wb_value = 32'h1111_2222;
        #1;
        check_condition(read1_ready && read1_value == 32'h1111_2222,
                        "PRF writeback bypass was not visible");
        tick();
        wb_valid = 1'b0;
        #1;
        check_condition(read1_ready && read1_value == 32'h1111_2222 &&
                        ready_bitmap[first_new],
                        "PRF writeback was not retained");

        // A second x5 writer sees p32 as stale and receives p33. Committing the
        // first writer updates only RRAT; RAT must retain the younger p33.
        begin_dest_rename(5'd5);
        second_new = new_dst_phy;
        second_old = old_dst_phy;
        check_condition(second_new == phy_reg_t'(33) && second_old == first_new,
                        "WAW rename did not preserve the previous mapping");
        tick();
        rename_valid = 1'b0;
        rename_rd_wen = 1'b0;

        commit_valid = 1'b1;
        commit_rd_wen = 1'b1;
        commit_arch = 5'd5;
        commit_new_phy = first_new;
        commit_old_phy = first_old;
        tick();
        commit_valid = 1'b0;
        commit_rd_wen = 1'b0;
        debug_arch = 5'd5;
        #1;
        check_condition(debug_rat_phy == second_new &&
                        debug_rrat_phy == first_new,
                        "commit overwrote a younger speculative mapping");
        check_condition(free_count == 15 && free_bitmap[first_old],
                        "commit did not release the stale physical register");

        wb_valid = 1'b1;
        wb_phy = second_new;
        wb_value = 32'h3333_4444;
        tick();
        wb_valid = 1'b0;

        // Consume every free physical register without committing. A uop that
        // needs a destination must then backpressure, while no-destination
        // traffic still passes.
        for (k = 0; k < 15; k = k + 1) begin
            begin_dest_rename(arch_reg_t'((k % 30) + 1));
            tick();
            rename_valid = 1'b0;
            rename_rd_wen = 1'b0;
        end
        #1;
        check_condition(free_count == 0, "free list did not reach empty state");

        dst_arch = 5'd31;
        rename_valid = 1'b1;
        rename_rd_wen = 1'b1;
        #1;
        check_condition(!rename_ready && !rename_fire && !alloc_valid,
                        "empty free list did not backpressure destination rename");
        rename_rd_wen = 1'b0;
        #1;
        check_condition(rename_ready && rename_fire && !alloc_valid,
                        "empty free list blocked a no-destination uop");
        rename_valid = 1'b0;
        rename_rd_wen = 1'b0;

        // Retirement can release and reallocate a stale physical destination
        // in the same cycle. p32 is the second x5 writer's stale destination.
        commit_valid = 1'b1;
        commit_rd_wen = 1'b1;
        commit_arch = 5'd5;
        commit_new_phy = second_new;
        commit_old_phy = second_old;
        dst_arch = 5'd6;
        rename_valid = 1'b1;
        rename_rd_wen = 1'b1;
        wb_valid = 1'b1;
        wb_phy = second_old;
        wb_value = 32'hdead_beef;
        #1;
        check_condition(rename_ready && alloc_valid &&
                        new_dst_phy == second_old,
                        "same-cycle commit release was not reusable");
        tick();
        commit_valid = 1'b0;
        commit_rd_wen = 1'b0;
        rename_valid = 1'b0;
        rename_rd_wen = 1'b0;
        wb_valid = 1'b0;
        debug_arch = 5'd5;
        src1_arch = 5'd6;
        #1;
        check_condition(debug_rrat_phy == second_new && free_count == 0,
                        "commit/reallocate did not preserve free-list count");
        check_condition(src1_phy == second_old && !read1_ready,
                        "stale same-tag writeback overrode a recycled allocation");

        // Full recovery rebuilds RAT and free-list from the just-updated RRAT.
        flush_to_commit = 1'b1;
        tick();
        flush_to_commit = 1'b0;
        debug_arch = 5'd5;
        src1_arch = 5'd5;
        #1;
        check_condition(debug_rat_phy == second_new &&
                        debug_rrat_phy == second_new && src1_phy == second_new,
                        "recovery did not restore committed x5 mapping");
        check_condition(free_count == 16 && !free_bitmap[second_new],
                        "recovery did not rebuild the committed free list");
        check_condition(read1_ready && read1_value == 32'h3333_4444,
                        "recovery lost the committed PRF value");
        check_condition(ready_bitmap[0], "recovery damaged physical zero");

        $display("[RENAME-SHADOW-TEST] PASS");
        $finish;
    end
endmodule
