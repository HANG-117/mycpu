import cpu_pkg::*; // 必须导入全局结构体包

module id_ex_reg(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,
    input  logic        flush_i,
    input  logic        valid_i,

    // 【包裹传递】
    input  ctrl_t       ctrl_i,
    output ctrl_t       ctrl_o,

    // 【独立操作数传递】
    input  logic [4:0]  id_rs1_i,
    input  logic [4:0]  id_rs2_i,
    input  logic [31:0] id_imm_i,
    input  logic [31:0] id_rs1_val_i,
    input  logic [31:0] id_rs2_val_i,

    output logic [4:0]  ex_rs1_o,
    output logic [4:0]  ex_rs2_o,
    output logic [31:0] ex_imm_o,
    output logic [31:0] ex_rs1_val_o,
    output logic [31:0] ex_rs2_val_o,

    // 【预测信号传递】
    input  logic        id_pred_taken_i,
    input  logic [31:0] id_pred_target_i,
    output logic        ex_pred_taken_o,
    output logic [31:0] ex_pred_target_o,

    // 【有效信号】
    output logic        ex_valid_o
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 复位清零
            ctrl_o           <= '0; 
            ctrl_o.instr     <= 32'h0000_0013; // 保留 NOP 机器码
            
            ex_rs1_o         <= 5'b0;
            ex_rs2_o         <= 5'b0;
            ex_imm_o         <= 32'b0;
            ex_rs1_val_o     <= 32'b0;
            ex_rs2_val_o     <= 32'b0;
            
            ex_pred_taken_o  <= 1'b0;
            ex_pred_target_o <= 32'b0;
            
            ex_valid_o       <= 1'b0;
            
        end else if (flush_i) begin
            // 冲刷清零 (插入气泡)
            ctrl_o           <= '0; 
            ctrl_o.instr     <= 32'h0000_0013; 
            
            ex_rs1_o         <= 5'b0;
            ex_rs2_o         <= 5'b0;
            ex_imm_o         <= 32'b0;
            ex_rs1_val_o     <= 32'b0;
            ex_rs2_val_o     <= 32'b0;
            
            ex_pred_taken_o  <= 1'b0;
            ex_pred_target_o <= 32'b0;
            
            ex_valid_o       <= 1'b0;
            
        end else if (!stall_i) begin
            // 正常流水线步进，透传所有数据
            ctrl_o           <= ctrl_i; 
            
            ex_rs1_o         <= id_rs1_i;
            ex_rs2_o         <= id_rs2_i;
            ex_imm_o         <= id_imm_i;
            ex_rs1_val_o     <= id_rs1_val_i;
            ex_rs2_val_o     <= id_rs2_val_i;
            
            ex_pred_taken_o  <= id_pred_taken_i;
            ex_pred_target_o <= id_pred_target_i;
            
            ex_valid_o       <= valid_i;
        end
    end

endmodule
