`timescale 1ns/1ps

module mul(
    input         clk,
    input         rst,
    input         valid_i,
    input         ready_i,

    input  [31:0] rs1_val_i,
    input  [31:0] rs2_val_i,

    input         rs1_signed_i,
    input         rs2_signed_i,
    input         sel_high_i,

    output        valid_o,
    output        ready_o,
    output        busy_o,
    output [31:0] result_o
);

    // All four RISC-V multiply instructions share the same unsigned 64-bit
    // product.  Signed high-word operations are corrected with:
    //
    //   high_signed = high_unsigned
    //               - (rs1_negative ? rs2 : 0)
    //               - (rs2_negative ? rs1 : 0)
    //
    // MUL and MULHU can therefore leave directly after S_COMBINE.  MULH and
    // MULHSU use one extra, registered correction stage.  Four independent
    // 16x16 partial products keep the multipliers small enough for DSP48E1s,
    // while the dependent additions remain split for the 250 MHz target.
    localparam [2:0] S_IDLE     = 3'd0;
    localparam [2:0] S_PP       = 3'd1;
    localparam [2:0] S_CROSS12  = 3'd2;
    localparam [2:0] S_COMBINE  = 3'd3;
    localparam [2:0] S_CORRECT  = 3'd4;
    localparam [2:0] S_OUT      = 3'd5;

    reg [2:0] state;

    wire rs1_neg_w = rs1_signed_i && rs1_val_i[31];
    wire rs2_neg_w = rs2_signed_i && rs2_val_i[31];

    reg [31:0] rs1_q;
    reg [31:0] rs2_q;
    reg        rs1_neg_q;
    reg        rs2_neg_q;
    reg        sel_high_q;
    reg        signed_high_q;

    (* use_dsp = "yes" *) reg [31:0] p0_q;
    (* use_dsp = "yes" *) reg [31:0] p1_q;
    (* use_dsp = "yes" *) reg [31:0] p2_q;
    (* use_dsp = "yes" *) reg [31:0] p3_q;

    reg [32:0] cross12_q;
    reg [31:0] high_unsigned_q;
    reg [31:0] correction_q;
    reg [31:0] result_q;

    wire [32:0] cross12_w =
        {1'b0, p1_q} + {1'b0, p2_q};

    wire [33:0] cross_w =
        {1'b0, cross12_q} + {18'd0, p0_q[31:16]};

    wire [31:0] low_unsigned_w =
        {cross_w[15:0], p0_q[15:0]};

    wire [31:0] high_unsigned_w =
        p3_q + {14'd0, cross_w[33:16]};

    wire [31:0] correction_w =
        (rs1_neg_q ? rs2_q : 32'd0) +
        (rs2_neg_q ? rs1_q : 32'd0);

    wire [31:0] corrected_high_w =
        high_unsigned_q - correction_q;

    assign ready_o  = (state == S_IDLE);
    assign valid_o  = (state == S_OUT);
    assign busy_o   = (state != S_IDLE);
    assign result_o = result_q;


    always @(posedge clk) begin
        if (rst) begin
            state           <= S_IDLE;
            rs1_q           <= 32'd0;
            rs2_q           <= 32'd0;
            rs1_neg_q       <= 1'b0;
            rs2_neg_q       <= 1'b0;
            sel_high_q      <= 1'b0;
            signed_high_q   <= 1'b0;
            p0_q            <= 32'd0;
            p1_q            <= 32'd0;
            p2_q            <= 32'd0;
            p3_q            <= 32'd0;
            cross12_q       <= 33'd0;
            high_unsigned_q <= 32'd0;
            correction_q    <= 32'd0;
            result_q        <= 32'd0;
        end else begin
            case (state)
                S_IDLE: begin
                    if (valid_i) begin
                        rs1_q         <= rs1_val_i;
                        rs2_q         <= rs2_val_i;
                        rs1_neg_q     <= rs1_neg_w;
                        rs2_neg_q     <= rs2_neg_w;
                        sel_high_q    <= sel_high_i;
                        signed_high_q <= sel_high_i &&
                                         (rs1_signed_i || rs2_signed_i);
                        state          <= S_PP;
                    end
                end

                S_PP: begin
                    p0_q         <= rs1_q[15:0]  * rs2_q[15:0];
                    p1_q         <= rs1_q[15:0]  * rs2_q[31:16];
                    p2_q         <= rs1_q[31:16] * rs2_q[15:0];
                    p3_q         <= rs1_q[31:16] * rs2_q[31:16];
                    correction_q <= correction_w;
                    state        <= S_CROSS12;
                end

                S_CROSS12: begin
                    cross12_q <= cross12_w;
                    state     <= S_COMBINE;
                end

                S_COMBINE: begin
                    if (!sel_high_q) begin
                        // MUL: signedness does not affect the low 32 bits.
                        result_q <= low_unsigned_w;
                        state    <= S_OUT;
                    end else if (!signed_high_q) begin
                        // MULHU: no signed correction is required.
                        result_q <= high_unsigned_w;
                        state    <= S_OUT;
                    end else begin
                        // MULH/MULHSU: isolate the final subtraction from the
                        // two-adder unsigned high-word construction above.
                        high_unsigned_q <= high_unsigned_w;
                        state           <= S_CORRECT;
                    end
                end

                S_CORRECT: begin
                    result_q <= corrected_high_w;
                    state <= S_OUT;
                end

                S_OUT: begin
                    if (ready_i) begin
                        state <= S_IDLE;
                    end
                end

                default: begin
                    state <= S_IDLE;
                end
            endcase
        end
    end

endmodule
