module mul(
    input        clk,
    input        rst,
    input        valid_i,
    input        ready_i,
    input [31:0] rs1_val_i,
    input [31:0] rs2_val_i,
    input        rs1_signed_i,
    input        rs2_signed_i,
    input        sel_high_i,
    output       valid_o,
    output       ready_o,
    output [31:0] result_o
);
    //操作数符号扩展
    wire [32:0] ext_rs1 = rs1_signed_i ? {{rs1_val_i[31]}, rs1_val_i} : {1'b0, rs1_val_i};
    wire [32:0] ext_rs2 = rs2_signed_i ? {{rs2_val_i[31]}, rs2_val_i} : {1'b0, rs2_val_i};

    // ==========================================
    // E1 阶段：输入暂存
    // ==========================================
    logic [32:0] rs1_reg_e1, rs2_reg_e1;
    logic        sel_high_e1;
    logic        valid_e1;

    always_ff @(posedge clk) begin
        if(rst) begin
            rs1_reg_e1 <= 33'sd0;
            rs2_reg_e1 <= 33'sd0;
            sel_high_e1 <= 1'b0;
            valid_e1 <= 1'b0;
        end else if(ready_i) begin
            if(valid_i) begin
                rs1_reg_e1 <= ext_rs1;
                rs2_reg_e1 <= ext_rs2;
                sel_high_e1 <= sel_high_i;
                valid_e1 <= 1'b1;
            end else begin 
                valid_e1 <= 1'b0;
            end
        end
    end

    // ==========================================
    // E2 阶段：乘法计算和结果选择
    // ==========================================
    wire signed[65:0] mul_result = rs1_reg_e1 * rs2_reg_e1;
    wire [31:0] stage1_res = sel_high_e1 ? mul_result[63:32] : mul_result[31:0];
    logic [31:0] stage2_res;
    logic        valid_e2;

    always_ff @(posedge clk) begin
        if(rst) begin
            stage2_res <= 32'sd0;
            valid_e2 <= 1'b0;
        end else if(ready_i) begin
            stage2_res <= stage1_res;
            valid_e2 <= valid_e1;
        end
    end

    // ==========================================
    // E3 阶段：输出缓存
    // ==========================================
    logic [31:0] stage3_res;
    logic        valid_e3;

    always_ff @(posedge clk) begin
        if(rst) begin
            stage3_res <= 32'sd0;
            valid_e3 <= 1'b0;
        end else if(ready_i) begin
            stage3_res <= stage2_res;
            valid_e3 <= valid_e2;
        end
    end

    // ==========================================
    // 握手信号
    // ==========================================
    assign valid_o = valid_e2;
    assign ready_o = 1'b1;  // 乘法单元总是准备好接收数据
    assign result_o = stage2_res;
endmodule