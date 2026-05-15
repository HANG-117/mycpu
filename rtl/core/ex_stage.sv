import cpu_id_pkg::*; // 假设你的 id_ex_data_t 和 id_ex_ctrl_t 在这里定义
import cpu_ex_pkg::*;

module ex_stage(
    // ==========================================
    // 系统信号
    // ==========================================
    input clk,
    input rst,

    // ==========================================
    // 输入：来自 ID/EX 寄存器的数据和控制包
    // ==========================================
    input id_ex_data_t data_i,
    input id_ex_ctrl_t ctrl_i,
    input valid_i,

    // ==========================================
    // 输入：经过前递(Forwarding) MUX 后的真实操作数
    // (必须保持独立，因为它们是动态选择的结果)
    // ==========================================
    input logic [31:0] ex_rs1_val_i,
    input logic [31:0] ex_rs2_val_i,

    // ==========================================
    // 输出：发往 EX/MEM 寄存器的数据和控制包
    // ==========================================
    output ex_mem_data_t data_o,
    output ex_mem_ctrl_t ctrl_o,

    // ==========================================
    // 握手信号
    // ==========================================
    input  logic ready_i,       // 下游是否准备好
    output logic mul_stall_o,   // 乘法单元是否停滞
    output logic div_stall_o,   // 除法单元是否停滞

    // ==========================================
    // 输出：分支判定与目标地址 (供顶层纠错逻辑使用)
    // ==========================================
    output ex_mispredict_o, // 这个信号可以直接由 ex_actual_taken_o 和 ID 阶段的预测结果 XOR 得到
    output logic [31:0] ex_recovery_pc_o // 直接透传 ID 阶段的预测目标
);
    logic [31:0] ex_alu_rs1_o, ex_alu_rs2_o;
    
    // ==========================================
    // 1. ALU 操作数选择
    // ==========================================
    always_comb begin 
        case(ctrl_i.alu_rs1_sel)
            1'b0: ex_alu_rs1_o = ex_rs1_val_i; // 选择前递后的 rs1 值
            1'b1: ex_alu_rs1_o = data_i.pc;    // 选择 PC（AUIPC/JAL 使用）
            default: ex_alu_rs1_o = 32'b0;
        endcase
        case(ctrl_i.alu_rs2_sel)
            1'b0: ex_alu_rs2_o = ex_rs2_val_i; // 选择前递后的 rs2 值
            1'b1: ex_alu_rs2_o = data_i.imm;   // 选择立即数
            default: ex_alu_rs2_o = 32'b0;
        endcase
    end

    // ==========================================
    // 2. 例化主 ALU
    //    (计算结果直接连到 data_o.alu_result)
    // ==========================================
    alu u_alu(
        .alu_op     (ctrl_i.alu_op),
        .alu_a      (ex_alu_rs1_o),
        .alu_b      (ex_alu_rs2_o),
        .alu_result (data_o.alu_result) // ALU 结果打包输出
    );

    // ==========================================
    // 3. 例化乘法单元（3级流水）
    // ==========================================
    logic mul_valid_in;
    logic mul_ready;
    logic mul_valid_out;
    
    assign mul_valid_in = valid_i && ctrl_i.mul;
    
    mul u_mul(
        .clk(clk),
        .rst(rst),
        .valid_i(mul_valid_in),
        .ready_i(ready_i),
        .rs1_val_i(ex_rs1_val_i),
        .rs2_val_i(ex_rs2_val_i),
        .rs1_signed_i(ctrl_i.mul_rs1_sign),
        .rs2_signed_i(ctrl_i.mul_rs2_sign),
        .sel_high_i(ctrl_i.mul_sel_hign),
        .valid_o(mul_valid_out),
        .ready_o(mul_ready),
        .result_o(data_o.mul_result)
    );
    
    assign data_o.mul_valid = mul_valid_out;
    assign mul_stall_o = mul_valid_in && !mul_ready;

    // ==========================================
    // 4. 例化除法单元（状态机，32周期）
    // ==========================================
    logic div_valid_in;
    logic div_ready;
    logic div_valid_out;
    
    assign div_valid_in = valid_i && ctrl_i.div;
    
    div u_div(
        .clk(clk),
        .rst(rst),
        .valid_i(div_valid_in),
        .ready_i(ready_i),
        .dividend_i(ex_rs1_val_i),
        .divisor_i(ex_rs2_val_i),
        .is_signed_i(ctrl_i.div_signed),
        .is_rem_i(ctrl_i.div_rem),
        .valid_o(div_valid_out),
        .ready_o(div_ready),
        .result_o(data_o.div_result)
    );
    
    assign data_o.div_valid = div_valid_out;
    assign div_stall_o = div_valid_in && !div_valid_out;

    jump_check u_jump_check(
        .valid_i    (valid_i),
        .data_i     (data_i),
        .ctrl_i     (ctrl_i),
        .rs1_val_i  (ex_alu_rs1_o),
        .rs2_val_i  (ex_alu_rs2_o),
        .mispredict (ex_mispredict_o),
        .recovery_pc (ex_recovery_pc_o),
        .actual_taken (data_o.actual_taken),
        .actual_target (data_o.actual_target)
    );
    
    // ==========================================
    // 5. 将透传数据打包到输出结构体
    // ==========================================
    // -- 数据包填充 --
    assign data_o.pc       = data_i.pc;
    assign data_o.instr    = data_i.instr;
    assign data_o.rd       = data_i.rd;
    assign data_o.imm      = data_i.imm;
    assign data_o.rs2_val  = ex_rs2_val_i; // 供 MEM 阶段的 Store 指令写内存使用
    assign data_o.rs1_val  = ex_rs1_val_i; // (如果后续需要的话)
    assign data_o.pc_plus4 = data_i.pc_plus4; // 透传 PC+4 (假设 ID 传过来了)
    
    // ----------------------------------------------- 
    // -- 控制包填充 (保持原样不变) --
    assign ctrl_o.exec           = ctrl_i.exec;
    assign ctrl_o.load           = ctrl_i.load;
    assign ctrl_o.store          = ctrl_i.store;
    assign ctrl_o.branch         = ctrl_i.branch;
    assign ctrl_o.rd_valid       = ctrl_i.rd_valid;
    assign ctrl_o.jump           = ctrl_i.jump;
    assign ctrl_o.jump_base_rs1  = ctrl_i.jump_base_rs1;
    assign ctrl_o.mem_unsigned   = ctrl_i.mem_unsigned;
    assign ctrl_o.mem_size       = ctrl_i.mem_size;
    assign ctrl_o.br_type        = ctrl_i.br_type;
    assign ctrl_o.alu_op         = ctrl_i.alu_op;
    assign ctrl_o.wb_sel         = ctrl_i.wb_sel;
    assign ctrl_o.mul            = ctrl_i.mul;
    assign ctrl_o.div            = ctrl_i.div;

endmodule