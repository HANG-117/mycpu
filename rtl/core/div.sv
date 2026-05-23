`include "core_defs.sv"

module div(
    input        clk,
    input        rst,
    input        valid_i,
    input        ready_i,
    input [31:0] dividend_i,   // 被除数 rs1
    input [31:0] divisor_i,    // 除数 rs2
    input        is_signed_i,  // 是否有符号除法
    input        is_rem_i,     // 1 = 取余, 0 = 除法
    output       valid_o,
    output       ready_o,
    output [31:0] result_o
);

    // ==========================================
    // 1. 输入阶段：取符号并转换为无符号
    // ==========================================
    wire signed [31:0] dividend_signed = $signed(dividend_i);
    wire signed [31:0] divisor_signed  = $signed(divisor_i);

    wire dividend_neg = is_signed_i && dividend_signed[31];
    wire divisor_neg  = is_signed_i && divisor_signed[31];

    wire [31:0] dividend_abs = dividend_neg ? (-dividend_signed) : dividend_i;
    wire [31:0] divisor_abs  = divisor_neg  ? (-divisor_signed)  : divisor_i;

    // 除法结果符号：除法时根据两数异号；取余时根据被除数符号
    wire result_neg = is_rem_i ? dividend_neg : (dividend_neg ^ divisor_neg);

    // ==========================================
    // 2. 长除法状态机
    // ==========================================
    typedef enum logic [1:0] {
        IDLE = 2'b00,
        CALC = 2'b01,
        DONE = 2'b10
    } div_state_t;

    div_state_t state;

    logic [4:0]  iter_cnt;
    logic [63:0] acc;
    logic [31:0] divisor_r;
    logic        is_rem_r;
    logic        result_neg_r;

    // ==========================================
    // 关键修改：
    // XSIM 不支持 {acc[62:0], 1'b0}[63:32] 这种临时表达式切片。
    // 所以先把移位结果放进 acc_shift，再对 acc_shift 切片。
    // ==========================================
    logic [63:0] acc_shift;
    logic [31:0] trial_rem;

    assign acc_shift = {acc[62:0], 1'b0};
    assign trial_rem = acc_shift[63:32];

    always_ff @(posedge clk) begin
        if (rst) begin
            state        <= IDLE;
            iter_cnt     <= 5'h0;
            acc          <= 64'h0;
            divisor_r    <= 32'h0;
            is_rem_r     <= 1'b0;
            result_neg_r <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    if (valid_i) begin
                        state        <= CALC;
                        iter_cnt     <= 5'h0;
                        acc          <= {32'h0, dividend_abs};
                        divisor_r    <= divisor_abs;
                        is_rem_r     <= is_rem_i;
                        result_neg_r <= result_neg;
                    end
                end

                CALC: begin
                    // 先移位，再比较
                    if (trial_rem >= divisor_r) begin
                        // 够减：减去除数，最低位补 1
                        acc <= {
                            trial_rem - divisor_r,
                            acc_shift[31:1],
                            1'b1
                        };
                    end else begin
                        // 不够减：只移位，最低位补 0
                        acc <= acc_shift;
                    end

                    if (iter_cnt == 5'd31) begin
                        state <= DONE;
                    end else begin
                        iter_cnt <= iter_cnt + 5'd1;
                    end
                end

                DONE: begin
                    if (ready_i) begin
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

    // ==========================================
    // 3. 握手与输出
    // ==========================================
    assign ready_o = (state == IDLE);
    assign valid_o = (state == DONE);

    logic [31:0] raw_result;
    logic [31:0] signed_result;

    assign raw_result    = is_rem_r ? acc[63:32] : acc[31:0];
    assign signed_result = result_neg_r ? (-raw_result) : raw_result;

    // RISC-V 除零规则：
    // DIV/DIVU 除零：商 = 0xFFFF_FFFF
    // REM/REMU 除零：余数 = 被除数
    //
    // 你原来的写法对 DIV 除零做了补丁；
    // REM 除零在当前算法下一般也会得到 dividend，
    // 这里保持最小改动。
    assign result_o = (!is_rem_r && divisor_r == 32'h0) ? 32'hFFFF_FFFF : signed_result;

endmodule