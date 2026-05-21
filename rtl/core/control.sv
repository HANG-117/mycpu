module control
    import cpu_ctrl_pkg::*;
    import cpu_ex_pkg::*;
(
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input  [4:0] ID_EX_rd, EX_MEM_rd, MEM_WB_rd,

    input  ex_mem_data_t ex_mem_data,
    input  ex_mem_ctrl_t ex_mem_ctrl,

    input  ID_EX_MemRead,
    input  EX_MEM_RegWrite,
    input  MEM_WB_RegWrite,

    input  redirect_mispredict_i,

    input  lsu_stall,
    input  mul_stall,
    input  div_stall,
    input  if_stall,
    input  trap_flush,

    input  IF_ID_Valid,
    input  ID_EX_Valid,
    input  EX_MEM_Valid,
    input  MEM_WB_Valid,

    input  [31:0] rs1_val,
    input  [31:0] rs2_val,
    input  [31:0] wb_wdata,

    output reg PC_hold,
    output reg IF_ID_hold,
    output reg ID_EX_hold,
    output reg EX_MEM_hold,
    output reg MEM_WB_hold,

    output reg IF_ID_flush,
    output reg ID_EX_flush,
    output reg EX_MEM_flush,
    output reg MEM_WB_flush,

    output reg [31:0] fwd_rs1_val,
    output reg [31:0] fwd_rs2_val
);

    fwd_ctrl_t   fwd_ctrl;
    stall_ctrl_t stall_ctrl;
    flush_ctrl_t base_flush;
    flush_ctrl_t jump_flush;

    logic jump_req;

    hazard_forward_unit u_hfu (
        .IF_ID_rs1        (IF_ID_rs1),
        .IF_ID_rs2        (IF_ID_rs2),

        .ID_EX_rs1        (ID_EX_rs1),
        .ID_EX_rs2        (ID_EX_rs2),
        .ID_EX_rd         (ID_EX_rd),

        .EX_MEM_rd        (EX_MEM_rd),
        .MEM_WB_rd        (MEM_WB_rd),

        .ID_EX_MemRead    (ID_EX_MemRead),
        .EX_MEM_RegWrite  (EX_MEM_RegWrite),
        .MEM_WB_RegWrite  (MEM_WB_RegWrite),

        .lsu_stall        (lsu_stall),

        // 关键修改：
        // ICache stall 不再进入 hazard_forward_unit，避免绕出复杂组合反馈。
        .if_stall         (1'b0),

        .IF_ID_Valid      (IF_ID_Valid),
        .ID_EX_Valid      (ID_EX_Valid),
        .EX_MEM_Valid     (EX_MEM_Valid),
        .MEM_WB_Valid     (MEM_WB_Valid),

        .fwd_ctrl_o       (fwd_ctrl),
        .stall_ctrl_o     (stall_ctrl),
        .flush_ctrl_o     (base_flush)
    );

    jump_unit u_ju (
        .EX_Mispredict_i  (redirect_mispredict_i),
        .jump_req_o       (jump_req),
        .jump_flush_o     (jump_flush)
    );

    always_comb begin
        fwd_rs1_val = rs1_val;
        fwd_rs2_val = rs2_val;

        case (fwd_ctrl.ForwardA)
            2'b10: begin
                case (ex_mem_ctrl.wb_sel)
                    3'b000:  fwd_rs1_val = ex_mem_data.alu_result;
                    3'b010:  fwd_rs1_val = ex_mem_data.pc_plus4;
                    3'b011:  fwd_rs1_val = ex_mem_data.mul_result;
                    3'b100:  fwd_rs1_val = ex_mem_data.div_result;
                    3'b101:  fwd_rs1_val = ex_mem_data.csr_rdata;
                    default: fwd_rs1_val = ex_mem_data.alu_result;
                endcase
            end

            2'b01: begin
                fwd_rs1_val = wb_wdata;
            end

            default: begin
                fwd_rs1_val = rs1_val;
            end
        endcase

        case (fwd_ctrl.ForwardB)
            2'b10: begin
                case (ex_mem_ctrl.wb_sel)
                    3'b000:  fwd_rs2_val = ex_mem_data.alu_result;
                    3'b010:  fwd_rs2_val = ex_mem_data.pc_plus4;
                    3'b011:  fwd_rs2_val = ex_mem_data.mul_result;
                    3'b100:  fwd_rs2_val = ex_mem_data.div_result;
                    3'b101:  fwd_rs2_val = ex_mem_data.csr_rdata;
                    default: fwd_rs2_val = ex_mem_data.alu_result;
                endcase
            end

            2'b01: begin
                fwd_rs2_val = wb_wdata;
            end

            default: begin
                fwd_rs2_val = rs2_val;
            end
        endcase
    end

    always_comb begin
        PC_hold     = 1'b0;
        IF_ID_hold  = 1'b0;
        ID_EX_hold  = 1'b0;
        EX_MEM_hold = 1'b0;
        MEM_WB_hold = 1'b0;

        IF_ID_flush  = 1'b0;
        ID_EX_flush  = 1'b0;
        EX_MEM_flush = 1'b0;
        MEM_WB_flush = 1'b0;

        // ========================================================
        // Hold 优先级
        //
        // trap_flush
        // > lsu/div/mul
        // > branch redirect
        // > load-use stall
        // > if_stall
        // ========================================================

        if (trap_flush) begin
            PC_hold     = 1'b0;
            IF_ID_hold  = 1'b0;
            ID_EX_hold  = 1'b0;
            EX_MEM_hold = 1'b0;
            MEM_WB_hold = 1'b0;
        end else if (lsu_stall || div_stall || mul_stall) begin
            PC_hold     = 1'b1;
            IF_ID_hold  = 1'b1;
            ID_EX_hold  = 1'b1;
            EX_MEM_hold = 1'b1;
            MEM_WB_hold = 1'b1;
        end else if (jump_req) begin
            PC_hold     = 1'b0;
            IF_ID_hold  = 1'b0;
            ID_EX_hold  = 1'b0;
            EX_MEM_hold = 1'b0;
            MEM_WB_hold = 1'b0;
        end else if (stall_ctrl.PC_hold) begin
            // load-use hazard 优先于 if_stall，不能误杀 IF/ID 里的 consumer
            PC_hold     = stall_ctrl.PC_hold;
            IF_ID_hold  = stall_ctrl.IF_ID_hold;
            ID_EX_hold  = stall_ctrl.ID_EX_hold;
            EX_MEM_hold = 1'b0;
            MEM_WB_hold = 1'b0;
        end else if (if_stall) begin
            // ICache miss：PC 停住，IF/ID 插 bubble，后级继续流动
            PC_hold     = 1'b1;
            IF_ID_hold  = 1'b0;
            ID_EX_hold  = 1'b0;
            EX_MEM_hold = 1'b0;
            MEM_WB_hold = 1'b0;
        end

        // ========================================================
        // Flush 优先级
        // ========================================================

        if (trap_flush) begin
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
            EX_MEM_flush = 1'b1;
            MEM_WB_flush = 1'b0;
        end else if (lsu_stall || div_stall || mul_stall) begin
            IF_ID_flush  = 1'b0;
            ID_EX_flush  = 1'b0;
            EX_MEM_flush = 1'b0;
            MEM_WB_flush = 1'b0;
        end else if (jump_req) begin
            // 如果 redirect 已经改到 EX/MEM 后触发，这里需要 flush EX_MEM。
            // 如果你还没做 MEM 阶段 redirect，而仍是 EX redirect，
            // 临时可以把 EX_MEM_flush 改回 1'b0。
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
            EX_MEM_flush = 1'b1;
            MEM_WB_flush = 1'b0;
        end else if (stall_ctrl.PC_hold) begin
            IF_ID_flush  = base_flush.IF_ID_flush;
            ID_EX_flush  = base_flush.ID_EX_flush;
            EX_MEM_flush = base_flush.EX_MEM_flush;
            MEM_WB_flush = 1'b0;
        end else if (if_stall) begin
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b0;
            EX_MEM_flush = 1'b0;
            MEM_WB_flush = 1'b0;
        end
    end

endmodule