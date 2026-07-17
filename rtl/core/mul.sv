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

    localparam [2:0] S_IDLE     = 3'd0;
    localparam [2:0] S_PP01     = 3'd1;
    localparam [2:0] S_PP23     = 3'd2;
    localparam [2:0] S_CROSS12  = 3'd3;
    localparam [2:0] S_CROSSP0  = 3'd4;
    localparam [2:0] S_HIGH     = 3'd5;
    localparam [2:0] S_SIGN     = 3'd6;
    localparam [2:0] S_OUT      = 3'd7;

    reg [2:0] state;

    wire rs1_neg_w = rs1_signed_i && rs1_val_i[31];
    wire rs2_neg_w = rs2_signed_i && rs2_val_i[31];
    wire result_neg_w = rs1_neg_w ^ rs2_neg_w;

    wire [31:0] abs_rs1_w = rs1_neg_w ? (~rs1_val_i + 32'd1) : rs1_val_i;
    wire [31:0] abs_rs2_w = rs2_neg_w ? (~rs2_val_i + 32'd1) : rs2_val_i;

    reg [31:0] rs1_abs_q;
    reg [31:0] rs2_abs_q;
    reg        result_neg_q;
    reg        sel_high_q;

    (* use_dsp = "yes" *) reg [31:0] p0_q;
    (* use_dsp = "yes" *) reg [31:0] p1_q;
    (* use_dsp = "yes" *) reg [31:0] p2_q;
    (* use_dsp = "yes" *) reg [31:0] p3_q;

    reg [32:0] cross12_q;
    reg [33:0] cross_q;
    reg [31:0] low_unsigned_q;
    reg [31:0] high_unsigned_q;
    reg        low_zero_q;
    reg [31:0] result_q;

    wire [32:0] cross12_w =
        {1'b0, p1_q} + {1'b0, p2_q};

    wire [33:0] cross_w =
        {1'b0, cross12_q} + {18'd0, p0_q[31:16]};

    wire [31:0] low_unsigned_w =
        {cross_q[15:0], p0_q[15:0]};

    wire [32:0] high_unsigned_ext_w =
        {1'b0, p3_q} + {15'd0, cross_q[33:16]};

    wire [31:0] high_unsigned_w =
        high_unsigned_ext_w[31:0];

    wire [31:0] neg_low_w =
        ~low_unsigned_q + 32'd1;

    wire [31:0] neg_high_w =
        ~high_unsigned_q + {31'd0, low_zero_q};

    assign ready_o  = (state == S_IDLE);
    assign valid_o  = (state == S_OUT);
    assign busy_o   = (state != S_IDLE);
    assign result_o = result_q;

`ifndef SYNTHESIS
    always @(posedge clk) begin
        if (!rst && !$test$plusargs("quiet_commit")) begin

            if (valid_i) begin
                $display(
                    "[MUL_IN] state=%0d rs1=0x%08h rs2=0x%08h signed1=%b signed2=%b high=%b",
                    state,
                    rs1_val_i,
                    rs2_val_i,
                    rs1_signed_i,
                    rs2_signed_i,
                    sel_high_i
                );
            end

            if (valid_o) begin
                $display(
                    "[MUL_OUT] result=0x%08h state=%0d",
                    result_o,
                    state
                );
            end

        end
    end
`endif

    always @(posedge clk) begin
        if (rst) begin
            state           <= S_IDLE;
            rs1_abs_q       <= 32'd0;
            rs2_abs_q       <= 32'd0;
            result_neg_q    <= 1'b0;
            sel_high_q      <= 1'b0;
            p0_q            <= 32'd0;
            p1_q            <= 32'd0;
            p2_q            <= 32'd0;
            p3_q            <= 32'd0;
            cross12_q       <= 33'd0;
            cross_q         <= 34'd0;
            low_unsigned_q  <= 32'd0;
            high_unsigned_q <= 32'd0;
            low_zero_q      <= 1'b0;
            result_q        <= 32'd0;
        end else begin
            case (state)
                S_IDLE: begin
                    if (valid_i) begin
                        rs1_abs_q    <= abs_rs1_w;
                        rs2_abs_q    <= abs_rs2_w;
                        result_neg_q <= result_neg_w;
                        sel_high_q   <= sel_high_i;
                        state        <= S_PP01;
                    end
                end

                S_PP01: begin
                    p0_q  <= rs1_abs_q[15:0]  * rs2_abs_q[15:0];
                    p1_q  <= rs1_abs_q[15:0]  * rs2_abs_q[31:16];
                    state <= S_PP23;
                end

                S_PP23: begin
                    p2_q  <= rs1_abs_q[31:16] * rs2_abs_q[15:0];
                    p3_q  <= rs1_abs_q[31:16] * rs2_abs_q[31:16];
                    state <= S_CROSS12;
                end

                S_CROSS12: begin
                    cross12_q <= cross12_w;
                    state     <= S_CROSSP0;
                end

                S_CROSSP0: begin
                    cross_q <= cross_w;
                    state   <= S_HIGH;
                end

                S_HIGH: begin
                    low_unsigned_q  <= low_unsigned_w;
                    high_unsigned_q <= high_unsigned_w;
                    low_zero_q      <= (low_unsigned_w == 32'd0);
                    state           <= S_SIGN;
                end

                S_SIGN: begin
                    if (result_neg_q) begin
                        result_q <= sel_high_q ? neg_high_w : neg_low_w;
                    end else begin
                        result_q <= sel_high_q ? high_unsigned_q : low_unsigned_q;
                    end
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
