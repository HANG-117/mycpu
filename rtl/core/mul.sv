module (
    input        clk,
    input        rst,
    input        stall_i.
    input [31:0] rs1_val_i,
    input [31:0] rs2_val_i,
    input        mul_valid_i,      
    input        rs1_signed_i,
    input        rs2_signed_i,
    input        sel_high_i,
    output [31:0]mul_o
);
    //操作数符号扩展
    wire [32:0] ext_rs1 = rs1_signed_i ? {{rs1_val_i[31]}, rs1_val_i} : {1'b0, rs1_val_i};
    wire [32:0] ext_rs2 = rs2_signed_i ? {{rs2_val_i[31]}, rs2_val_i} : {1'b0, rs2_val_i};

    logic signed[32:0] rs1_reg_e1;
    logic signed[32:0] rs1_reg_e1;
    logic              sel_high_e1;

    always_ff @(posedge clk) begin
        if(rst) begin
            rs1_reg_e1 <= 33'sd0;
            rs2_reg_e1 <= 33'sd0;
            sel_high_e1 <= 1'b0;
        end else if(!stall_i) begin
            if(mul_valid_i) begin
                rs1_reg_e1 <= ext_rs1;
                rs2_reg_e1 <= ext_rs2;
                sel_high_e1 <= sel_high_i;
            end else begin 
                rs1_reg_e1 <= 33'sd0;
                rs2_reg_e1 <= 33'sd0;
                sel_high_e1 <= 1'b0;
            end
        end
    end

    wire signed[65:0] mul_result = rs1_reg_e1 * rs2_reg_e1;
    wire [31:0] stage1_res = sel_high_e1 ? mul_result[63:32] : mul_result[31:0];
    logic [31:0] stage2_res;

    always_ff @(posedge clk) begin
        if(rst) begin
            stage2_res <= 32'sd0;
        end else if(!stall_i) begin
            stage2_res <= stage1_res;
        end
    end

    logic stage3_res;
    always_ff @(posedge clk) begin
        if(rst) begin
            stage3_res <= 1'b0;
        end else if(!stall_i) begin
            stage3_res <= stage2_res;
        end
    end

    assign mul_o = stage3_res;
endmodule