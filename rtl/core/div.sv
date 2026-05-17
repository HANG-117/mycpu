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
    // 2. 长除法状态机 (3 状态精简版)
    // ==========================================
    typedef enum logic [1:0] {
        IDLE = 2'b00,
        CALC = 2'b01,
        DONE = 2'b10
    } div_state_t;
    
    div_state_t state;
    logic [4:0]  iter_cnt;          // 5位计数器 (0~31) 足够了
    logic [63:0] acc;               // 累加器 (商在低32位，余数在高32位)
    logic [31:0] divisor_r;         
    logic        is_rem_r;          
    logic        result_neg_r;      
    
    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            iter_cnt <= 5'h0;
            acc <= 64'h0;
            divisor_r <= 32'h0;
            is_rem_r <= 1'b0;
            result_neg_r <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    // 只有当有效且下游不在阻塞时，才接收新任务
                    if (valid_i) begin
                        state <= CALC;
                        iter_cnt <= 5'h0;
                        acc <= {32'h0, dividend_abs};
                        divisor_r <= divisor_abs;
                        is_rem_r <= is_rem_i;
                        result_neg_r <= result_neg;
                    end
                end
                
                CALC: begin
                    // 先在组合逻辑里移位，再比较！
                    if ({acc[62:0], 1'b0}[63:32] >= divisor_r) begin
                        // 够减：减去除数，最低位补 1
                        acc <= { {acc[62:0], 1'b0}[63:32] - divisor_r, acc[30:0], 1'b1 };
                    end else begin
                        // 不够减：只移位，最低位补 0
                        acc <= {acc[62:0], 1'b0};
                    end

                    // 判断是否算完
                    if (iter_cnt == 5'd31) begin
                        state <= DONE;
                    end else begin
                        iter_cnt <= iter_cnt + 5'd1;
                    end
                end
                
                DONE: begin
                    // 等待下游流水线(ready_i)接收结果，接收完就回到 IDLE
                    if (ready_i) begin
                        state <= IDLE;
                    end
                end
            endcase
        end
    end
    
    // ==========================================
    // 3. 握手与输出 (🔥 已注入 RISC-V 终极除零补丁)
    // ==========================================
    assign ready_o = (state == IDLE);
    assign valid_o = (state == DONE);

    logic [31:0] raw_result;
    assign raw_result = is_rem_r ? acc[63:32] : acc[31:0];
    
    logic [31:0] signed_result;
    assign signed_result = result_neg_r ? (-raw_result) : raw_result;

    // 🌟 RISC-V 终极除零补丁：
    // 如果是除法(!is_rem_r) 且 除数为0(divisor_r == 0)，强制输出 0xFFFFFFFF
    assign result_o = (!is_rem_r && divisor_r == 32'h0) ? 32'hFFFFFFFF : signed_result;

endmodule