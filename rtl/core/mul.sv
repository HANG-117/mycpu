module mul(
    input         clk,
    input         rst,
    input         cancel_i,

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

    // Three-beat MUL:
    //   beat 1: latch operands
    //   beat 2: register full product
    //   beat 3: register selected low/high result, then raise valid_o
    localparam [1:0] S_IDLE  = 2'd0;
    localparam [1:0] S_PIPE1 = 2'd1;
    localparam [1:0] S_PIPE2 = 2'd2;
    localparam [1:0] S_DONE  = 2'd3;

    reg [1:0] state;

    // Sign-extend to 33 bits so MULH/MULHSU/MULHU can share one signed
    // multiplier. For unsigned operands the extra sign bit is 0.
    wire signed [32:0] a_ext = {(rs1_signed_i & rs1_val_i[31]), rs1_val_i};
    wire signed [32:0] b_ext = {(rs2_signed_i & rs2_val_i[31]), rs2_val_i};

    reg signed [32:0] a_reg;
    reg signed [32:0] b_reg;
    reg               sel_high_q;

    (* use_dsp = "yes" *) reg signed [63:0] mult_res_q;
    reg [31:0] result_q;

    assign ready_o  = (state == S_IDLE);
    assign valid_o  = (state == S_DONE);
    assign busy_o   = (state != S_IDLE);
    assign result_o = result_q;

    always @(posedge clk) begin
        if (rst || cancel_i) begin
            state      <= S_IDLE;
            a_reg      <= 33'd0;
            b_reg      <= 33'd0;
            sel_high_q <= 1'b0;
            mult_res_q <= 64'd0;
            result_q   <= 32'd0;
        end else begin
            mult_res_q <= a_reg * b_reg;
            result_q   <= sel_high_q ? mult_res_q[63:32] : mult_res_q[31:0];

            case (state)
                S_IDLE: begin
                    if (valid_i) begin
                        a_reg      <= a_ext;
                        b_reg      <= b_ext;
                        sel_high_q <= sel_high_i;
                        state      <= S_PIPE1;
                    end
                end

                S_PIPE1: begin
                    state <= S_PIPE2;
                end

                S_PIPE2: begin
                    state <= S_DONE;
                end

                S_DONE: begin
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
