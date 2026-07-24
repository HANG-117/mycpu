`include "core_defs.sv"

module bitmanip(
    input  logic        clk,
    input  logic        rst,
    input  logic        cancel_i,

    input  logic        valid_i,
    input  logic        ready_i,
    input  logic [2:0]  op_i,
    input  logic [31:0] rs1_val_i,
    input  logic [31:0] rs2_val_i,

    output logic        valid_o,
    output logic        ready_o,
    output logic        busy_o,
    output logic [31:0] result_o
);

    localparam logic [1:0] S_IDLE  = 2'd0;
    localparam logic [1:0] S_CALC  = 2'd1;
    localparam logic [1:0] S_CLMUL = 2'd2;
    localparam logic [1:0] S_OUT   = 2'd3;

    logic [1:0]  state;
    logic [2:0]  op_q;
    logic [31:0] a_q;
    logic [31:0] b_q;
    logic [31:0] result_q;
    logic [31:0] clmul_a_q;
    logic [31:0] clmul_b_q;
    logic [31:0] clmul_acc_q;
    logic [5:0]  clmul_cnt_q;

    assign ready_o  = (state == S_IDLE);
    assign valid_o  = (state == S_OUT);
    assign busy_o   = (state != S_IDLE);
    assign result_o = result_q;

    function automatic logic [31:0] count_leading_zero(input logic [31:0] value);
        logic seen_one;
        begin
            count_leading_zero = 32'd0;
            seen_one = 1'b0;
            for (int i = 31; i >= 0; i--) begin
                if (!seen_one && value[i]) begin
                    seen_one = 1'b1;
                end else if (!seen_one) begin
                    count_leading_zero = count_leading_zero + 32'd1;
                end
            end
        end
    endfunction

    function automatic logic [31:0] count_trailing_zero(input logic [31:0] value);
        logic seen_one;
        begin
            count_trailing_zero = 32'd0;
            seen_one = 1'b0;
            for (int i = 0; i < 32; i++) begin
                if (!seen_one && value[i]) begin
                    seen_one = 1'b1;
                end else if (!seen_one) begin
                    count_trailing_zero = count_trailing_zero + 32'd1;
                end
            end
        end
    endfunction

    function automatic logic [31:0] population_count(input logic [31:0] value);
        logic [5:0] count;
        begin
            count = 6'd0;
            for (int i = 0; i < 32; i++) begin
                count = count + {5'd0, value[i]};
            end
            population_count = {26'd0, count};
        end
    endfunction

    function automatic logic [31:0] or_combine_byte(input logic [31:0] value);
        begin
            or_combine_byte = {
                (|value[31:24]) ? 8'hff : 8'h00,
                (|value[23:16]) ? 8'hff : 8'h00,
                (|value[15:8])  ? 8'hff : 8'h00,
                (|value[7:0])   ? 8'hff : 8'h00
            };
        end
    endfunction

    function automatic logic [31:0] xperm4(input logic [31:0] rs1, input logic [31:0] rs2);
        logic [3:0] idx;
        begin
            xperm4 = 32'd0;
            for (int i = 0; i < 8; i++) begin
                idx = rs2[(i * 4) +: 4];
                xperm4[(i * 4) +: 4] = idx[3] ? 4'd0 : rs1[(idx * 4) +: 4];
            end
        end
    endfunction

    always_ff @(posedge clk) begin
        if (rst || cancel_i) begin
            state       <= S_IDLE;
            op_q        <= `BM_CLZ;
            a_q         <= 32'd0;
            b_q         <= 32'd0;
            result_q    <= 32'd0;
            clmul_a_q   <= 32'd0;
            clmul_b_q   <= 32'd0;
            clmul_acc_q <= 32'd0;
            clmul_cnt_q <= 6'd0;
        end else begin
            unique case (state)
                S_IDLE: begin
                    if (valid_i) begin
                        op_q <= op_i;
                        a_q  <= rs1_val_i;
                        b_q  <= rs2_val_i;
                        if (op_i == `BM_CLMUL) begin
                            clmul_a_q   <= rs1_val_i;
                            clmul_b_q   <= rs2_val_i;
                            clmul_acc_q <= 32'd0;
                            clmul_cnt_q <= 6'd0;
                            state       <= S_CLMUL;
                        end else begin
                            state <= S_CALC;
                        end
                    end
                end

                S_CALC: begin
                    unique case (op_q)
                        `BM_CLZ:    result_q <= count_leading_zero(a_q);
                        `BM_CTZ:    result_q <= count_trailing_zero(a_q);
                        `BM_CPOP:   result_q <= population_count(a_q);
                        `BM_ORC_B:  result_q <= or_combine_byte(a_q);
                        `BM_ROR:    result_q <= (a_q >> b_q[4:0]) |
                                               (a_q << ((5'd0 - b_q[4:0]) & 5'h1f));
                        `BM_ZEXT_H: result_q <= {16'd0, a_q[15:0]};
                        `BM_XPERM4: result_q <= xperm4(a_q, b_q);
                        default:    result_q <= 32'd0;
                    endcase
                    state <= S_OUT;
                end

                S_CLMUL: begin
                    if (clmul_b_q[0]) begin
                        clmul_acc_q <= clmul_acc_q ^ clmul_a_q;
                    end
                    clmul_a_q <= {clmul_a_q[30:0], 1'b0};
                    clmul_b_q <= {1'b0, clmul_b_q[31:1]};
                    if (clmul_cnt_q == 6'd31) begin
                        result_q <= clmul_b_q[0] ? (clmul_acc_q ^ clmul_a_q)
                                                 : clmul_acc_q;
                        state <= S_OUT;
                    end else begin
                        clmul_cnt_q <= clmul_cnt_q + 6'd1;
                    end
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
