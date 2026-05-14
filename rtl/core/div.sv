`include "core_defs.sv"

module div(
    input        clk,
    input        rst,
    input        valid_i,
    input        ready_i,
    input [31:0] dividend_i,   // 被除数 (rs1)
    input [31:0] divisor_i,    // 除数 (rs2)
    input        is_signed_i,  // 是否有符号除法
    input        is_rem_i,     // 1 = 取余, 0 = 除法
    output       valid_o,
    output       ready_o,
    output [31:0] result_o
);

    // ==========================================
    // 输入阶段：取符号并转换为无符号
    // ==========================================
    logic [31:0] dividend_abs, divisor_abs;
    logic dividend_neg, divisor_neg, result_neg;
    
    wire signed [31:0] dividend_signed = $signed(dividend_i);
    wire signed [31:0] divisor_signed = $signed(divisor_i);
    
    // 处理符号
    assign dividend_abs = (is_signed_i && dividend_signed[31]) ? (-dividend_signed) : dividend_i;
    assign divisor_abs  = (is_signed_i && divisor_signed[31]) ? (-divisor_signed) : divisor_i;
    assign dividend_neg = is_signed_i && dividend_signed[31];
    assign divisor_neg  = is_signed_i && divisor_signed[31];
    
    // 除法结果符号：除法时根据两数异号；取余时根据被除数符号
    assign result_neg = is_rem_i ? dividend_neg : (dividend_neg ^ divisor_neg);

    // ==========================================
    // 长除法状态机 (32 周期迭代)
    // ==========================================
    typedef enum logic [5:0] {
        IDLE = 6'h00,
        DIVIDE_START = 6'h01,
        DIVIDE_ITER = 6'h02,
        DIVIDE_END = 6'h03,
        OUTPUT = 6'h04
    } div_state_t;
    
    div_state_t state, next_state;
    logic [5:0] iter_cnt;           // 迭代计数器
    logic [63:0] acc;               // 累加器 (商在低32位，余数在高32位)
    logic [31:0] divisor_r;         // 除数寄存器
    logic is_rem_r;                 // 取余标志
    logic is_signed_r;              // 有符号标志
    logic result_neg_r;             // 结果符号
    
    logic [31:0] div_result;
    
    // 状态机
    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            iter_cnt <= 6'h0;
            acc <= 64'h0;
            divisor_r <= 32'h0;
            is_rem_r <= 1'b0;
            is_signed_r <= 1'b0;
            result_neg_r <= 1'b0;
        end else if (ready_i) begin
            state <= next_state;
            
            if (state == IDLE && valid_i) begin
                // 初始化长除法
                iter_cnt <= 6'h0;
                acc <= {32'h0, dividend_abs};
                divisor_r <= divisor_abs;
                is_rem_r <= is_rem_i;
                is_signed_r <= is_signed_i;
                result_neg_r <= result_neg;
            end else if (state == DIVIDE_ITER) begin
                // 长除法迭代
                iter_cnt <= iter_cnt + 6'h1;
                // 左移 acc
                acc <= {acc[62:0], 1'b0};
                // 检查是否可以减
                if (acc[63:32] >= divisor_r) begin
                    acc[63:32] <= acc[63:32] - divisor_r;
                    acc[0] <= 1'b1;
                end
            end
        end
    end
    
    // 下一状态逻辑
    always_comb begin
        next_state = state;
        case (state)
            IDLE: begin
                if (valid_i && ready_i)
                    next_state = DIVIDE_START;
            end
            DIVIDE_START: begin
                next_state = DIVIDE_ITER;
            end
            DIVIDE_ITER: begin
                if (iter_cnt == 6'h1f)  // 32-1 次迭代完成
                    next_state = DIVIDE_END;
            end
            DIVIDE_END: begin
                next_state = OUTPUT;
            end
            OUTPUT: begin
                next_state = IDLE;
            end
        endcase
    end
    
    // ==========================================
    // 输出处理：处理符号并应用到余数或商
    // ==========================================
    always_comb begin
        if (is_rem_r) begin
            // 取余：结果为 acc 的高 32 位（余数）
            div_result = result_neg_r ? (-$signed(acc[63:32])) : acc[63:32];
        end else begin
            // 除法：结果为 acc 的低 32 位（商）
            div_result = result_neg_r ? (-$signed(acc[31:0])) : acc[31:0];
        end
    end
    
    // ==========================================
    // 握手信号
    // ==========================================
    logic valid_r;
    
    always_ff @(posedge clk) begin
        if (rst) begin
            valid_r <= 1'b0;
        end else if (ready_i) begin
            valid_r <= (state == OUTPUT);
        end
    end
    
    assign valid_o = valid_r;
    assign ready_o = (state == IDLE);  // 只有在空闲时才能接收新请求
    assign result_o = div_result;

endmodule
