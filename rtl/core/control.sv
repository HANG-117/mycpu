module control
    import cpu_ctrl_pkg::*;
    import cpu_ex_pkg::*;
(
    input  [4:0] IF_ID_rs1, IF_ID_rs2,
    input        IF_ID_rs1_used, IF_ID_rs2_used,
    input        IF_ID_Csr,
    input        IF_ID_MemRead,
    input        IF_ID_Store,
    input        IF_ID_Branch,
    input        IF_ID_JumpBaseRs1,
    input        IF_ID_Mul,
    input        IF_ID_Div,
    input  [4:0] ID_EX_rs1, ID_EX_rs2,
    input        ID_EX_rs1_used, ID_EX_rs2_used,
    input  [4:0] ID_EX_rd, EX_MEM_rd, MEM_WB_rd,

    input  ID_EX_MemRead,
    input  ID_EX_Store,
    input  ID_EX_Branch,
    input  ID_EX_JumpBaseRs1,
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
    input [4:0] EX1_EX2_rd,

    input ID_EX_RegWrite,
    input EX1_EX2_RegWrite,
    input EX1_EX2_MemRead,
    input EX_MEM_MemRead,
    input EX_MEM_LoadForwardValid,
    input ID_EX_Mul,
    input ID_EX_Div,
    input ID_EX_Csr,
    input EX1_EX2_Mul,
    input EX1_EX2_Div,
    input EX1_EX2_Csr,

    input EX1_EX2_Valid,
    input EX1_EX2_LoadForwardable,
    input  EX_MEM_Valid,
    input  MEM_WB_Valid,

    output reg PC_hold,
    output reg IF_ID_hold,
    output reg ID_EX_hold,
    output reg EX1_EX2_hold,
    output reg EX_MEM_hold,
    output reg MEM_WB_hold,

    output reg IF_ID_flush,
    output reg ID_EX_flush,
    output reg EX1_EX2_flush,
    output reg EX_MEM_flush,
    output reg MEM_WB_flush,

    output fwd_ctrl_t fwd_ctrl_o,

    output logic raw_stall_id_ex_o,
    output logic raw_stall_id_ex_load_o,
    output logic raw_stall_id_ex_mul_o,
    output logic raw_stall_id_ex_div_o,
    output logic raw_stall_id_ex_csr_o,
    output logic raw_stall_id_ex_other_o,
    output logic raw_stall_ex1_ex2_load_o
);

    stall_ctrl_t stall_ctrl;
    flush_ctrl_t base_flush;
    flush_ctrl_t jump_flush;

    logic jump_req;

    hazard_forward_unit u_hfu (
        .IF_ID_rs1        (IF_ID_rs1),
        .IF_ID_rs2        (IF_ID_rs2),
        .IF_ID_rs1_used   (IF_ID_rs1_used),
        .IF_ID_rs2_used   (IF_ID_rs2_used),
        .IF_ID_Csr        (IF_ID_Csr),
        .IF_ID_MemRead    (IF_ID_MemRead),
        .IF_ID_Store      (IF_ID_Store),
        .IF_ID_Branch     (IF_ID_Branch),
        .IF_ID_JumpBaseRs1(IF_ID_JumpBaseRs1),
        .IF_ID_Mul        (IF_ID_Mul),
        .IF_ID_Div        (IF_ID_Div),

        .ID_EX_rs1        (ID_EX_rs1),
        .ID_EX_rs2        (ID_EX_rs2),
        .ID_EX_rd         (ID_EX_rd),
        .ID_EX_rs1_used   (ID_EX_rs1_used),
        .ID_EX_rs2_used   (ID_EX_rs2_used),

        .EX_MEM_rd        (EX_MEM_rd),
        .MEM_WB_rd        (MEM_WB_rd),

        .ID_EX_RegWrite       (ID_EX_RegWrite),
        .ID_EX_MemRead        (ID_EX_MemRead),
        .ID_EX_Store          (ID_EX_Store),
        .ID_EX_Branch         (ID_EX_Branch),
        .ID_EX_JumpBaseRs1    (ID_EX_JumpBaseRs1),
        .ID_EX_Mul            (ID_EX_Mul),
        .ID_EX_Div            (ID_EX_Div),
        .ID_EX_Csr            (ID_EX_Csr),

        .EX1_EX2_rd           (EX1_EX2_rd),
        .EX1_EX2_RegWrite     (EX1_EX2_RegWrite),
        .EX1_EX2_MemRead      (EX1_EX2_MemRead),
        .EX1_EX2_Mul          (EX1_EX2_Mul),
        .EX1_EX2_Div          (EX1_EX2_Div),
        .EX1_EX2_Csr          (EX1_EX2_Csr),
        .EX1_EX2_Valid        (EX1_EX2_Valid),
        .EX1_EX2_LoadForwardable (EX1_EX2_LoadForwardable),

        .EX_MEM_RegWrite      (EX_MEM_RegWrite),
        .EX_MEM_MemRead       (EX_MEM_MemRead),
        .EX_MEM_LoadForwardValid (EX_MEM_LoadForwardValid),

        .MEM_WB_RegWrite      (MEM_WB_RegWrite),

        .lsu_stall        (lsu_stall),

        // 关键修改：
        // ICache stall 不再进入 hazard_forward_unit，避免绕出复杂组合反馈。
        .if_stall         (1'b0),

        .IF_ID_Valid      (IF_ID_Valid),
        .ID_EX_Valid      (ID_EX_Valid),
        .EX_MEM_Valid     (EX_MEM_Valid),
        .MEM_WB_Valid     (MEM_WB_Valid),

        .fwd_ctrl_o       (fwd_ctrl_o),
        .stall_ctrl_o     (stall_ctrl),
        .flush_ctrl_o     (base_flush),

        .raw_stall_id_ex_o        (raw_stall_id_ex_o),
        .raw_stall_id_ex_load_o   (raw_stall_id_ex_load_o),
        .raw_stall_id_ex_mul_o    (raw_stall_id_ex_mul_o),
        .raw_stall_id_ex_div_o    (raw_stall_id_ex_div_o),
        .raw_stall_id_ex_csr_o    (raw_stall_id_ex_csr_o),
        .raw_stall_id_ex_other_o  (raw_stall_id_ex_other_o),
        .raw_stall_ex1_ex2_load_o (raw_stall_ex1_ex2_load_o)
    );

    jump_unit u_ju (
        .EX_Mispredict_i  (redirect_mispredict_i),
        .jump_req_o       (jump_req),
        .jump_flush_o     (jump_flush)
    );

    always_comb begin
        PC_hold      = 1'b0;
        IF_ID_hold   = 1'b0;
        ID_EX_hold   = 1'b0;
        EX1_EX2_hold = 1'b0;
        EX_MEM_hold  = 1'b0;
        MEM_WB_hold  = 1'b0;

        IF_ID_flush   = 1'b0;
        ID_EX_flush   = 1'b0;
        EX1_EX2_flush = 1'b0;
        EX_MEM_flush  = 1'b0;
        MEM_WB_flush  = 1'b0;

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
            EX1_EX2_hold = 1'b0;
            EX_MEM_hold = 1'b0;
            MEM_WB_hold = 1'b0;
        end else if (lsu_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1;
            ID_EX_hold   = 1'b1;
            EX1_EX2_hold = 1'b1;
            EX_MEM_hold  = 1'b1;
            // LSU miss/request wait keeps EX/MEM and younger stages stable,
            // but MEM/WB is allowed to drain.  This prevents the DCache
            // address-derived mem_stall path from driving the wide MEM/WB
            // register CE fanout.
            MEM_WB_hold  = 1'b0;
        end else if (div_stall || mul_stall) begin
            PC_hold      = 1'b1;
            IF_ID_hold   = 1'b1;
            ID_EX_hold   = 1'b1;
            EX1_EX2_hold = 1'b1;
            EX_MEM_hold  = 1'b1;
            MEM_WB_hold  = 1'b1;
        end else if (jump_req) begin
            PC_hold     = 1'b0;
            IF_ID_hold  = 1'b0;
            ID_EX_hold  = 1'b0;
            EX1_EX2_hold = 1'b0;
            EX_MEM_hold = 1'b0;
            MEM_WB_hold = 1'b0;
        end else if (stall_ctrl.PC_hold) begin
            // load-use hazard 优先于 if_stall，不能误杀 IF/ID 里的 consumer
            PC_hold      = stall_ctrl.PC_hold;
            IF_ID_hold   = stall_ctrl.IF_ID_hold;
            ID_EX_hold   = stall_ctrl.ID_EX_hold;
            EX1_EX2_hold = stall_ctrl.ID_EX_hold;
            EX_MEM_hold  = 1'b0;
            MEM_WB_hold  = 1'b0;
        end else if (if_stall) begin
            // ICache miss：PC 停住，IF/ID 插 bubble，后级继续流动
            PC_hold     = 1'b1;
            IF_ID_hold  = 1'b0;
            ID_EX_hold  = 1'b0;
            EX1_EX2_hold = 1'b0;
            EX_MEM_hold = 1'b0;
            MEM_WB_hold = 1'b0;
        end

        // ========================================================
        // Flush 优先级
        // ========================================================

        if (trap_flush) begin
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
            EX1_EX2_flush = 1'b1;
            EX_MEM_flush = 1'b1;
            MEM_WB_flush = 1'b1;
        end else if (lsu_stall || div_stall || mul_stall) begin
            IF_ID_flush  = 1'b0;
            ID_EX_flush  = 1'b0;
            EX1_EX2_flush = 1'b0;
            EX_MEM_flush = 1'b0;
            MEM_WB_flush = 1'b0;
        end else if (jump_req) begin
            // 如果 redirect 已经改到 EX/MEM 后触发，这里需要 flush EX_MEM。
            // 如果你还没做 MEM 阶段 redirect，而仍是 EX redirect，
            // 临时可以把 EX_MEM_flush 改回 1'b0。
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b1;
            EX1_EX2_flush = 1'b1;
            EX_MEM_flush = 1'b1;
            MEM_WB_flush = 1'b0;
        end else if (stall_ctrl.PC_hold) begin
            IF_ID_flush  = base_flush.IF_ID_flush;
            ID_EX_flush  = base_flush.ID_EX_flush;
            EX1_EX2_flush = 1'b0;
            EX_MEM_flush = base_flush.EX_MEM_flush;
            MEM_WB_flush = 1'b0;
        end else if (if_stall) begin
            IF_ID_flush  = 1'b1;
            ID_EX_flush  = 1'b0;
            EX1_EX2_flush = 1'b0;
            EX_MEM_flush = 1'b0;
            MEM_WB_flush = 1'b0;
        end
    end

endmodule
