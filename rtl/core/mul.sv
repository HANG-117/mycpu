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
    output [31:0] result_o
);

    localparam logic [1:0] S_IDLE = 2'd0;
    localparam logic [1:0] S_MUL  = 2'd1;
    localparam logic [1:0] S_OUT  = 2'd2;

    logic [1:0] state_q;

    logic signed [32:0] op_a_q;
    logic signed [32:0] op_b_q;
    logic               sel_high_q;

    (* use_dsp = "yes" *) logic signed [65:0] product_q;

    wire signed [32:0] op_a_w =
        rs1_signed_i ? {rs1_val_i[31], rs1_val_i} : {1'b0, rs1_val_i};
    wire signed [32:0] op_b_w =
        rs2_signed_i ? {rs2_val_i[31], rs2_val_i} : {1'b0, rs2_val_i};

    assign ready_o  = (state_q == S_IDLE);
    assign valid_o  = (state_q == S_OUT);
    assign result_o = sel_high_q ? product_q[63:32] : product_q[31:0];

    always_ff @(posedge clk) begin
        if (rst) begin
            state_q    <= S_IDLE;
            op_a_q     <= '0;
            op_b_q     <= '0;
            sel_high_q <= 1'b0;
            product_q  <= '0;
        end else begin
            unique case (state_q)
                S_IDLE: begin
                    if (valid_i) begin
                        op_a_q     <= op_a_w;
                        op_b_q     <= op_b_w;
                        sel_high_q <= sel_high_i;
                        state_q    <= S_MUL;
                    end
                end

                S_MUL: begin
                    product_q <= op_a_q * op_b_q;
                    state_q   <= S_OUT;
                end

                S_OUT: begin
                    if (ready_i) begin
                        state_q <= S_IDLE;
                    end
                end

                default: begin
                    state_q <= S_IDLE;
                end
            endcase
        end
    end

endmodule
