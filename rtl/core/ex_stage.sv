import cpu_id_pkg::*; // 假设你的 id_ex_data_t 和 id_ex_ctrl_t 在这里定义
import cpu_ex_pkg::*;

module ex_stage(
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
    logic ex_actual_taken;
    logic [31:0] ex_actual_target;
    // ==========================================
    // 3. 【核心提速逻辑】：极速分支判定与目标计算
    // ==========================================
    logic condition_met;
    always_comb begin
        case(ctrl_i.br_type)
            3'b000: condition_met = (ex_rs1_val_i == ex_rs2_val_i);                         // BEQ
            3'b001: condition_met = (ex_rs1_val_i != ex_rs2_val_i);                         // BNE
            3'b100: condition_met = ($signed(ex_rs1_val_i) < $signed(ex_rs2_val_i));        // BLT
            3'b101: condition_met = ($signed(ex_rs1_val_i) >= $signed(ex_rs2_val_i));       // BGE
            3'b110: condition_met = (ex_rs1_val_i < ex_rs2_val_i);                          // BLTU
            3'b111: condition_met = (ex_rs1_val_i >= ex_rs2_val_i);                         // BGEU
            default: condition_met = 1'b0;
        endcase
    end
    //
    assign ex_actual_taken = valid_i && ((ctrl_i.branch & condition_met) | ctrl_i.jump);

    assign ex_actual_target = (ctrl_i.jump & ctrl_i.jump_base_rs1) ? 
                                ((ex_rs1_val_i + data_i.imm) & 32'hfffffffe) : 
                                data_i.branch_target;

    wire target_is_matched = (ex_actual_target == data_i.pred_target);

    assign ex_mispredict_o = valid_i && (ctrl_i.branch || ctrl_i.jump) && 
                       ( (ex_actual_taken != ctrl_i.pred_taken) || 
                         (ex_actual_taken && !target_is_matched) );

    wire [31:0] real_target_pc = (ctrl_i.jump && ctrl_i.jump_base_rs1) ? ex_actual_target : data_i.branch_target;
    assign ex_recovery_pc_o      = ex_actual_taken ? real_target_pc : data_i.pc_plus4;

    // ==========================================
    // 4. 将透传数据打包到输出结构体
    // ==========================================
    // -- 数据包填充 --
    assign data_o.pc       = data_i.pc;
    assign data_o.instr    = data_i.instr;
    assign data_o.rd       = data_i.rd;
    assign data_o.imm      = data_i.imm;
    assign data_o.rs2_val  = ex_rs2_val_i; // 供 MEM 阶段的 Store 指令写内存使用
    assign data_o.rs1_val  = ex_rs1_val_i; // (如果后续需要的话)
    assign data_o.pc_plus4 = data_i.pc_plus4; // 透传 PC+4 (假设 ID 传过来了)
    
    // --- 新增的两行，将信号无缝接入你改好的结构体中 --- 
    assign data_o.actual_taken  = ex_actual_taken;  
    assign data_o.actual_target = ex_actual_target; 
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

endmodule