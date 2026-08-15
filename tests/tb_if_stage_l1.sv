`timescale 1ns/1ps

module tb_if_stage_l1;
    import cpu_if_pkg::*;

    logic clk;
    logic rst;
    logic flush_i;
    logic req_fire_i;
    logic [31:0] req_pc_i;
    logic req_pred_taken_i;
    logic [31:0] req_pred_target_i;
    logic [1:0] req_local_pht_state_i;
    logic [1:0] req_global_pht_state_i;
    logic [1:0] req_chooser_state_i;
    logic [7:0] req_local_pht_idx_i;
    logic [7:0] req_global_pht_idx_i;
    logic [7:0] req_chooser_idx_i;
    logic l1_valid_i;
    logic [31:0] l1_pc_i;
    logic l1_pred_taken_i;
    logic [31:0] l1_pred_target_i;
    logic [1:0] l1_local_pht_state_i;
    logic [1:0] l1_global_pht_state_i;
    logic [1:0] l1_chooser_state_i;
    logic [7:0] l1_local_pht_idx_i;
    logic [7:0] l1_global_pht_idx_i;
    logic [7:0] l1_chooser_idx_i;
    logic [31:0] irom_data_i;
    logic rsp_valid_o;
    logic rsp_pending_o;
    logic rsp_pred_taken_o;
    if_id_data_t rsp_data_o;
    logic l1_correction_valid_o;
    logic [31:0] l1_correction_target_o;

    if_stage dut (.*);

    always #5 clk = ~clk;

    task automatic tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        flush_i = 1'b0;
        req_fire_i = 1'b0;
        req_pc_i = 32'd0;
        req_pred_taken_i = 1'b0;
        req_pred_target_i = 32'd0;
        req_local_pht_state_i = 2'b01;
        req_global_pht_state_i = 2'b01;
        req_chooser_state_i = 2'b10;
        req_local_pht_idx_i = 8'h01;
        req_global_pht_idx_i = 8'h02;
        req_chooser_idx_i = 8'h03;
        l1_valid_i = 1'b0;
        l1_pc_i = 32'd0;
        l1_pred_taken_i = 1'b0;
        l1_pred_target_i = 32'd0;
        l1_local_pht_state_i = 2'b11;
        l1_global_pht_state_i = 2'b10;
        l1_chooser_state_i = 2'b01;
        l1_local_pht_idx_i = 8'h12;
        l1_global_pht_idx_i = 8'h34;
        l1_chooser_idx_i = 8'h56;
        irom_data_i = 32'h0000_0013;

        tick();
        rst = 1'b0;

        // Issue A with an L0 not-taken prediction.
        req_fire_i = 1'b1;
        req_pc_i = 32'h8000_0100;
        req_pred_taken_i = 1'b0;
        req_pred_target_i = 32'h8000_0104;
        tick();
        if (!rsp_pending_o || rsp_valid_o)
            $fatal(1, "request A did not enter the pending stage");

        // L1 corrects A to taken while a younger B request is presented.  A
        // must advance with corrected metadata, while B loses its valid token.
        l1_valid_i = 1'b1;
        l1_pc_i = 32'h8000_0100;
        l1_pred_taken_i = 1'b1;
        l1_pred_target_i = 32'h8000_2000;
        req_pc_i = 32'h8000_0104;
        irom_data_i = 32'h1234_5678;
        #1;
        if (!l1_correction_valid_o ||
            l1_correction_target_o !== 32'h8000_2000)
            $fatal(1, "L1 taken correction was not generated");
        tick();

        if (!rsp_valid_o || rsp_pending_o || !rsp_pred_taken_o ||
            rsp_data_o.pc !== 32'h8000_0100 ||
            rsp_data_o.instr !== 32'h1234_5678 ||
            rsp_data_o.pred_target !== 32'h8000_2000 ||
            rsp_data_o.local_pht_state !== 2'b11 ||
            rsp_data_o.global_pht_state !== 2'b10 ||
            rsp_data_o.chooser_state !== 2'b01 ||
            rsp_data_o.local_pht_idx !== 8'h12 ||
            rsp_data_o.global_pht_idx !== 8'h34 ||
            rsp_data_o.chooser_idx !== 8'h56)
            $fatal(1, "corrected L1 response packet mismatch");

        // A corrected taken request followed by L1 not-taken redirects to the
        // pre-registered fall-through PC without a 32-bit adder in this cone.
        l1_valid_i = 1'b0;
        req_pc_i = 32'h8000_3000;
        req_pred_taken_i = 1'b1;
        req_pred_target_i = 32'h8000_4000;
        tick();
        l1_valid_i = 1'b1;
        l1_pc_i = 32'h8000_3000;
        l1_pred_taken_i = 1'b0;
        #1;
        if (!l1_correction_valid_o ||
            l1_correction_target_o !== 32'h8000_3004)
            $fatal(1, "L1 not-taken fall-through correction mismatch");

        $display("[IF-STAGE-L1-TB] PASS");
        $finish;
    end
endmodule
