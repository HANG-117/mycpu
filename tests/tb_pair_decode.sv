`timescale 1ns/1ps

module tb_pair_decode;
    import cpu_if_pkg::*;
    import cpu_id_pkg::*;

    logic          lane0_valid;
    id_ex_data_t   lane0_data;
    id_ex_ctrl_t   lane0_ctrl;
    logic          lane1_valid;
    if_id_data_t   lane1_data;
    id_pair_meta_t lane1_meta;
    logic          pair_valid;
    logic          pair_raw;
    logic          pair_waw;
    logic          pair_control;
    logic          pair_serialized;
    logic          pair_dual_candidate;

    cpu_pair_decode u_pair_decode (
        .lane0_valid_i(lane0_valid),
        .lane0_data_i(lane0_data),
        .lane0_ctrl_i(lane0_ctrl),
        .lane1_valid_i(lane1_valid),
        .lane1_data_i(lane1_data),
        .lane1_meta_o(lane1_meta),
        .pair_valid_o(pair_valid),
        .pair_raw_o(pair_raw),
        .pair_waw_o(pair_waw),
        .pair_control_o(pair_control),
        .pair_serialized_o(pair_serialized),
        .pair_dual_candidate_o(pair_dual_candidate)
    );

    function automatic logic [31:0] encode_addi(
        input logic [4:0] rd,
        input logic [4:0] rs1,
        input logic [11:0] imm
    );
        encode_addi = {imm, rs1, 3'b000, rd, 7'b0010011};
    endfunction

    function automatic logic [31:0] encode_add(
        input logic [4:0] rd,
        input logic [4:0] rs1,
        input logic [4:0] rs2
    );
        encode_add = {7'b0000000, rs2, rs1, 3'b000, rd, 7'b0110011};
    endfunction

    function automatic logic [31:0] encode_lw(
        input logic [4:0] rd,
        input logic [4:0] rs1,
        input logic [11:0] imm
    );
        encode_lw = {imm, rs1, 3'b010, rd, 7'b0000011};
    endfunction

    task automatic check_condition(input logic condition, input string message);
        if (!condition)
            $fatal(1, "pair-decode test failed: %s", message);
    endtask

    task automatic set_lane0_simple(input logic [4:0] rd);
        begin
            lane0_data = '0;
            lane0_ctrl = '0;
            lane0_data.pc = 32'h8000_0000;
            lane0_data.instr = encode_addi(rd, 5'd0, 12'd1);
            lane0_data.rd = rd;
            lane0_ctrl.exec = 1'b1;
            lane0_ctrl.rd_valid = 1'b1;
        end
    endtask

    task automatic set_lane1(input logic [31:0] instr);
        begin
            lane1_data = '{default: '0};
            lane1_data.pc = 32'h8000_0004;
            lane1_data.instr = instr;
        end
    endtask

    initial begin
        lane0_valid = 1'b1;
        lane1_valid = 1'b1;

        // Two independent integer ALU instructions are the first supported
        // candidate class for the future dual-dispatch step.
        set_lane0_simple(5'd5);
        set_lane1(encode_addi(5'd6, 5'd0, 12'd2));
        #1;
        check_condition(pair_valid, "valid pair not recognized");
        check_condition(lane1_meta.valid && lane1_meta.simple_alu,
                        "lane1 ADDI was not decoded as simple ALU");
        check_condition(!pair_raw && !pair_waw && !pair_control &&
                        !pair_serialized && pair_dual_candidate,
                        "independent ALU pair was rejected");

        // lane1 reads lane0's destination: true same-packet RAW.
        set_lane1(encode_add(5'd6, 5'd5, 5'd0));
        #1;
        check_condition(pair_raw && !pair_dual_candidate,
                        "same-packet RAW was not blocked");
        check_condition(lane1_meta.uses_rs1 && lane1_meta.uses_rs2,
                        "lane1 register source metadata is incomplete");

        // Both instructions write the same architectural destination.
        set_lane1(encode_addi(5'd5, 5'd0, 12'd3));
        #1;
        check_condition(pair_waw && !pair_dual_candidate,
                        "same-packet WAW was not blocked");

        // A control instruction in lane0 forms an age barrier for lane1.
        set_lane0_simple(5'd0);
        lane0_ctrl.exec = 1'b0;
        lane0_ctrl.rd_valid = 1'b0;
        lane0_ctrl.branch = 1'b1;
        set_lane1(encode_addi(5'd6, 5'd0, 12'd2));
        #1;
        check_condition(pair_control && !pair_dual_candidate,
                        "lane0 control barrier was not recognized");

        // Memory/CSR/system/long-latency operations are deliberately outside
        // the first dual-ALU candidate class.
        set_lane0_simple(5'd5);
        set_lane1(encode_lw(5'd6, 5'd1, 12'd0));
        #1;
        check_condition(lane1_meta.load && pair_serialized &&
                        !pair_dual_candidate,
                        "lane1 load was not serialized");

        set_lane1({12'h340, 5'd1, 3'b001, 5'd6, 7'b1110011});
        #1;
        check_condition(lane1_meta.csr && pair_serialized &&
                        !pair_dual_candidate,
                        "lane1 CSR was not serialized");

        // A missing second slot must never generate a pair event.
        lane1_valid = 1'b0;
        set_lane1(encode_addi(5'd6, 5'd0, 12'd2));
        #1;
        check_condition(!pair_valid && !pair_raw && !pair_waw &&
                        !pair_control && !pair_serialized &&
                        !pair_dual_candidate,
                        "invalid lane1 leaked a pair classification");

        $display("[PAIR-DECODE-TEST] PASS");
        $finish;
    end
endmodule
