module control import cpu_ctrl_pkg::*; (
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd, EX_MEM_rd, MEM_WB_rd,
    input  ID_EX_MemRead, EX_MEM_RegWrite, MEM_WB_RegWrite,
    input  EX_Mispredict, lsu_stall, if_stall,
    input  IF_ID_Valid, ID_EX_Valid, EX_MEM_Valid, MEM_WB_Valid,
    input [31:0] rs1_val, rs2_val,
    input [31:0] wb_wdata,
    input [31:0] ex_mem_alu_result,
    input [31:0] ex_mem_pc_plus4,
    input ex_mem_jump,
    output reg PC_hold, IF_ID_hold, ID_EX_hold, EX_MEM_hold,
    output reg IF_ID_flush, ID_EX_flush, MEM_WB_flush,
    output reg [31:0] fwd_rs1_val, fwd_rs2_val
);

    // ==========================================
    // 内部连线与子模块实例化
    // ==========================================
    fwd_ctrl_t fwd_ctrl;
    stall_ctrl_t stall_ctrl;
    flush_ctrl_t base_flush;
    flush_ctrl_t jump_flush;
    logic jump_req;

    hazard_forward_unit u_hfu (
        .IF_ID_rs1(IF_ID_rs1), .IF_ID_rs2(IF_ID_rs2),
        .ID_EX_rs1(ID_EX_rs1), .ID_EX_rs2(ID_EX_rs2),
        .ID_EX_rd(ID_EX_rd), .EX_MEM_rd(EX_MEM_rd), .MEM_WB_rd(MEM_WB_rd),
        .ID_EX_MemRead(ID_EX_MemRead), .EX_MEM_RegWrite(EX_MEM_RegWrite), .MEM_WB_RegWrite(MEM_WB_RegWrite),
        .lsu_stall(lsu_stall), .if_stall(if_stall),
        .IF_ID_Valid(IF_ID_Valid), .ID_EX_Valid(ID_EX_Valid), .EX_MEM_Valid(EX_MEM_Valid), .MEM_WB_Valid(MEM_WB_Valid),
        .fwd_ctrl_o(fwd_ctrl),
        .stall_ctrl_o(stall_ctrl),
        .flush_ctrl_o(base_flush)
    );

    jump_unit u_ju (
        .EX_Mispredict_i(EX_Mispredict),
        .jump_req_o(jump_req),
        .jump_flush_o(jump_flush)
    );

    wire ex_mem_jal_forward = EX_MEM_Valid && ex_mem_jump;

    // ==========================================
    // 数据前瞻/旁路逻辑 (Forwarding)
    // ==========================================
    always_comb begin
        case (fwd_ctrl.ForwardA)
            2'b10:   fwd_rs1_val = ex_mem_jal_forward ? ex_mem_pc_plus4 : ex_mem_alu_result; 
            2'b01:   fwd_rs1_val = wb_wdata;
            default: fwd_rs1_val = rs1_val;     
        endcase
        
        case (fwd_ctrl.ForwardB)
            2'b10:   fwd_rs2_val = ex_mem_jal_forward ? ex_mem_pc_plus4 : ex_mem_alu_result; 
            2'b01:   fwd_rs2_val = wb_wdata;
            default: fwd_rs2_val = rs2_val;      
        endcase
    end

    // ==========================================
    // 重构：独立流水线级联控制逻辑 (Hold & Flush)
    // ==========================================
    always_comb begin
        // ------------------------------------------
        // 1. 默认状态（全速运行，不暂停不冲刷）
        // ------------------------------------------
        PC_hold      = 1'b0;
        IF_ID_hold   = 1'b0;
        ID_EX_hold   = 1'b0;
        EX_MEM_hold  = 1'b0;

        IF_ID_flush  = 1'b0;
        ID_EX_flush  = 1'b0;
        MEM_WB_flush = 1'b0;

        // ------------------------------------------
        // 2. 叠加：基础数据冲突停顿 (如 Load-Use)
        // ------------------------------------------
        if (stall_ctrl.PC_hold) begin
            PC_hold     = stall_ctrl.PC_hold;
            IF_ID_hold  = stall_ctrl.IF_ID_hold;
            ID_EX_hold  = stall_ctrl.ID_EX_hold;
            
            IF_ID_flush = base_flush.IF_ID_flush;
            ID_EX_flush = base_flush.ID_EX_flush;
        end

        // ------------------------------------------
        // 3. 叠加：I-Cache Miss 停顿 (if_stall)
        // ------------------------------------------
        if (if_stall) begin
            PC_hold     = 1'b1; // I-Cache 没吐出指令，PC 绝对不能递增
            
            // 如果后端没有被 LSU 堵死，流水线应该在 IF/ID 注入气泡（冲刷）
            // 这样译码级就不会重复解析上一条旧指令
            if (!lsu_stall && !stall_ctrl.PC_hold) begin
                IF_ID_flush = 1'b1; 
            end
        end

        // ------------------------------------------
        // 4. 覆盖：LSU 阻塞 (lsu_stall)
        // ------------------------------------------
        // LSU 阻塞意味着访存没完成，前级所有阶段必须原地“冻结”，
        // 此时由于全体冻结，前级不得产生任何新的 Flush（保持状态不变）。
        if (lsu_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1;
            ID_EX_hold   = 1'b1;
            EX_MEM_hold  = 1'b1;

            IF_ID_flush  = 1'b0;
            ID_EX_flush  = 1'b0;
            MEM_WB_flush = 1'b1;
        end

        // ------------------------------------------
        // 5. 覆盖：分支预测失败跳转 (jump_req)
        // ------------------------------------------
        // 跳转的优先级极高。如果后端没有被 LSU 锁死，
        // 必须强行解除 PC 和 IF/ID 的锁定，允许新 PC 载入，同时冲刷前级错误指令。
        if (jump_req && !lsu_stall) begin
            PC_hold      = 1'b0;
            IF_ID_hold   = 1'b0;
            
            IF_ID_flush  = jump_flush.IF_ID_flush;
            ID_EX_flush  = jump_flush.ID_EX_flush;
        end
    end

endmodule