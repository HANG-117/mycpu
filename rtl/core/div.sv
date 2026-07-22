`include "core_defs.sv"

module div(
    input         clk,
    input         rst,
    input         cancel_i,
    input         valid_i,
    input         ready_i,
    input  [31:0] dividend_i,   // 被除数 rs1
    input  [31:0] divisor_i,    // 除数 rs2
    input         is_signed_i,  // 是否有符号除法
    input         is_rem_i,     // 1 = 取余, 0 = 除法
    output        valid_o,
    output        ready_o,
    output        busy_o,
    output [31:0] result_o
);

    // ==========================================
    // 1. 输入阶段：取符号并转换为无符号 (纯组合逻辑)
    // ==========================================
    wire signed [31:0] dividend_signed = $signed(dividend_i);
    wire signed [31:0] divisor_signed  = $signed(divisor_i);

    wire dividend_neg = is_signed_i && dividend_signed[31];
    wire divisor_neg  = is_signed_i && divisor_signed[31];

    wire [31:0] dividend_abs = dividend_neg ? (-dividend_signed) : dividend_i;
    wire [31:0] divisor_abs  = divisor_neg  ? (-divisor_signed)  : divisor_i;

    wire result_neg = is_rem_i ? dividend_neg : (dividend_neg ^ divisor_neg);

    // ==========================================
    // 2. 前导零计算函数 (用于跳过无效迭代)
    // ==========================================
    function automatic logic [5:0] get_lzc(logic [31:0] val);
        logic [5:0] lzc = 6'd32;
        for (int i = 0; i < 32; i++) begin
            if (val[i]) lzc = 6'(31 - i);
        end
        return lzc;
    endfunction

    // ==========================================
    // 3. 长除法状态机 (带 PREP 准备状态和 Fast-Path)
    // ==========================================
    typedef enum logic [1:0] {
        IDLE = 2'b00,
        PREP = 2'b01,   // 新增：准备阶段，用于打断时序并判断快速通道
        CALC = 2'b10,
        DONE = 2'b11
    } div_state_t;

    div_state_t state;

    logic [4:0]  iter_cnt;
    logic [63:0] acc;
    logic [31:0] dividend_abs_r;
    logic [31:0] divisor_r;
    logic        is_rem_r;
    logic        result_neg_r;

    logic [63:0] acc_shift;
    logic [31:0] trial_rem;

    assign acc_shift = {acc[62:0], 1'b0};
    assign trial_rem = acc_shift[63:32];

    always_ff @(posedge clk) begin
        if (rst || cancel_i) begin
            state          <= IDLE;
            iter_cnt       <= 5'h0;
            acc            <= 64'h0;
            dividend_abs_r <= 32'h0;
            divisor_r      <= 32'h0;
            is_rem_r       <= 1'b0;
            result_neg_r   <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    if (valid_i) begin
                        // 寄存绝对值，打断求补码到移位的超长关键路径
                        dividend_abs_r <= dividend_abs;
                        divisor_r      <= divisor_abs;
                        is_rem_r       <= is_rem_i;
                        result_neg_r   <= result_neg;
                        state          <= PREP;
                    end
                end

                PREP: begin
                    // 快速通道 (Fast-Path)：提前结束
                    if (divisor_r == 32'h0) begin
                        // 除零特例：商全1，余数为被除数 (符号位在最后处理)
                        acc   <= {dividend_abs_r, 32'hFFFF_FFFF};
                        state <= DONE;
                    end else if (dividend_abs_r < divisor_r) begin
                        // 够除特例：商0，余数为被除数
                        acc   <= {dividend_abs_r, 32'h0};
                        state <= DONE;
                    end else if (dividend_abs_r == divisor_r) begin
                        // 相等特例：商1，余数0
                        acc   <= {32'h0, 32'h1};
                        state <= DONE;
                    end else begin
                        // 常规计算：计算前导零，将有效位对齐，跳过高位全是 0 的无效迭代
                        automatic logic [5:0] lzc = get_lzc(dividend_abs_r);
                        acc      <= {32'h0, dividend_abs_r} << lzc;
                        iter_cnt <= lzc[4:0]; // 从 lzc 开始计数，减少剩余循环次数
                        state    <= CALC;
                    end
                end

                CALC: begin
                    // 先移位，再比较
                    if (trial_rem >= divisor_r) begin
                        acc <= {
                            trial_rem - divisor_r,
                            acc_shift[31:1],
                            1'b1
                        };
                    end else begin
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
    // 4. 握手与输出
    // ==========================================
    assign ready_o = (state == IDLE);
    assign valid_o = (state == DONE);
    assign busy_o  = (state != IDLE);

    logic [31:0] raw_result;
    logic [31:0] signed_result;

    assign raw_result    = is_rem_r ? acc[63:32] : acc[31:0];
    assign signed_result = result_neg_r ? (-raw_result) : raw_result;

    // RISC-V 除零特殊处理覆写
    assign result_o = (!is_rem_r && divisor_r == 32'h0) ? 32'hFFFF_FFFF : signed_result;

endmodule
